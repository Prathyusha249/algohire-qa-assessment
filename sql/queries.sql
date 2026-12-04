-- ============================================================================
-- ALGOHIRE QA ENGINEER ASSESSMENT - PART 5: SQL DATA VERIFICATION
-- Database: PostgreSQL | Reference "Now": 2026-03-01 00:00
-- ============================================================================

-- ----------------------------------------------------------------------------
-- PART 5.1: REQUIRED QUERIES
-- ----------------------------------------------------------------------------

-- Q1: Counts confirmed bookings (case-insensitive) and total booked value per room, showing 0 for rooms with none.
SELECT 
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COUNT(b.id) AS confirmed_bookings_count,
    COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b 
    ON r.id = b.room_id AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Q2: Lists guests who have more than one booking using GROUP BY and HAVING.
SELECT 
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    g.email,
    COUNT(b.id) AS total_bookings
FROM guests g
JOIN bookings b ON g.id = b.guest_id
GROUP BY g.id, g.firstname, g.lastname, g.email
HAVING COUNT(b.id) > 1
ORDER BY total_bookings DESC;

-- Q3: Finds rooms free for every night from 2026-03-12 to the morning of 2026-03-14 (checkout frees the room that day).
SELECT r.*
FROM rooms r
WHERE r.id NOT IN (
    SELECT DISTINCT b.room_id
    FROM bookings b
    WHERE LOWER(b.status) != 'cancelled'
      AND b.checkin < '2026-03-14'
      AND b.checkout > '2026-03-12'
)
ORDER BY r.id;

-- Q4: Calculates total valid nights booked per room during March 2026 for non-cancelled bookings.
SELECT 
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COALESCE(SUM(
        GREATEST(0, LEAST(COALESCE(b.checkout, DATE '2026-03-01'), DATE '2026-04-01') - GREATEST(COALESCE(b.checkin, DATE '2026-03-01'), DATE '2026-03-01'))
    ), 0) AS march_2026_nights
FROM rooms r
LEFT JOIN bookings b 
    ON r.id = b.room_id 
    AND LOWER(b.status) != 'cancelled'
    AND b.checkout > b.checkin
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- ----------------------------------------------------------------------------
-- PART 5.2: DATA AUDIT QUERIES & PREVENTIVE CONSTRAINTS
-- ----------------------------------------------------------------------------

-- Audit 1: Double-booked rooms with overlapping active date ranges (Booking ID 1 & ID 2 on Room ID 1).
-- Cause: Missing concurrency lock/availability check before insert. Prevention: PostgreSQL EXCLUDE USING gist constraint.
SELECT b1.id AS booking_1, b2.id AS booking_2, b1.room_id, b1.checkin AS b1_in, b1.checkout AS b1_out, b2.checkin AS b2_in, b2.checkout AS b2_out
FROM bookings b1
JOIN bookings b2 ON b1.room_id = b2.room_id AND b1.id < b2.id
WHERE LOWER(b1.status) != 'cancelled' AND LOWER(b2.status) != 'cancelled'
  AND b1.checkin < b2.checkout AND b1.checkout > b2.checkin;

-- Audit 2: Invalid stay dates where checkout <= checkin (Booking ID 3: Mar 05 to Mar 03; Booking ID 4: Mar 20 to Mar 20).
-- Cause: Missing date validation in backend API. Prevention: CHECK (checkout > checkin).
SELECT id, room_id, guest_id, checkin, checkout, totalprice, status
FROM bookings
WHERE checkout <= checkin;

-- Audit 3: Orphan bookings referencing non-existent room_id (ID 9) or guest_id (ID 42).
-- Cause: Missing foreign keys. Prevention: REFERENCES rooms(id) and REFERENCES guests(id).
SELECT b.id AS booking_id, b.room_id, b.guest_id,
       CASE WHEN r.id IS NULL THEN 'Missing Room' ELSE 'OK' END AS room_check,
       CASE WHEN g.id IS NULL THEN 'Missing Guest' ELSE 'OK' END AS guest_check
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
LEFT JOIN guests g ON b.guest_id = g.id
WHERE r.id IS NULL OR g.id IS NULL;

-- Audit 4: Duplicate room numbers ('101' in Room ID 1 & 6) and duplicate guest records (Rahul Verma in ID 1 & 4).
-- Cause: Missing unique constraints and case-insensitive email normalization. Prevention: UNIQUE (room_number) and UNIQUE INDEX ON guests (LOWER(email)).
SELECT room_number, COUNT(*) AS count FROM rooms GROUP BY room_number HAVING COUNT(*) > 1;
SELECT LOWER(email) AS normalized_email, phone, COUNT(*) AS count FROM guests GROUP BY LOWER(email), phone HAVING COUNT(*) > 1;

-- Audit 5: Invalid room prices (Room 5 is NULL, Room 7 is 0) and malformed guest email (Guest 5 missing '@').
-- Cause: Missing NOT NULL / CHECK constraints. Prevention: CHECK (price_per_night > 0) and CHECK (email ~* '^[^@]+@[^@]+\.[^@]+$').
SELECT * FROM rooms WHERE price_per_night IS NULL OR price_per_night <= 0;
SELECT * FROM guests WHERE email NOT LIKE '%_@_%._%';

-- Audit 6: Payment anomalies (duplicate charge on Booking 2, overcharge on Booking 8, orphan Payment 7, confirmed Booking 11 with failed Payment 8).
-- Cause: Missing idempotency keys, FK on booking_id, and transactional status sync. Prevention: FOREIGN KEY (booking_id) REFERENCES bookings(id).
SELECT p.id AS payment_id, p.booking_id, p.amount AS paid_amount, b.totalprice AS booking_total, p.status AS payment_status, b.status AS booking_status
FROM payments p
LEFT JOIN bookings b ON p.booking_id = b.id
WHERE b.id IS NULL OR p.amount != b.totalprice OR (p.status = 'failed' AND LOWER(b.status) = 'confirmed');

-- Audit 7: Inconsistent status casing ('Confirmed' in Booking 8 vs 'confirmed') and backdated creation (Booking 5 created after checkout).
-- Cause: Unvalidated status strings and client-supplied timestamps. Prevention: CHECK (status IN ('confirmed', 'cancelled', 'pending')) and DEFAULT NOW().
SELECT id, status, checkin, checkout, created_at
FROM bookings
WHERE status != LOWER(status) OR created_at::date > checkin;

-- Audit 8: Orphan message referencing non-existent guest_id 99 (Message ID 3).
-- Cause: Missing foreign key constraint on messages.guest_id. Prevention: FOREIGN KEY (guest_id) REFERENCES guests(id).
SELECT m.* FROM messages m LEFT JOIN guests g ON m.guest_id = g.id WHERE g.id IS NULL;
