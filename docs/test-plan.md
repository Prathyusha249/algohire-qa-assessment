# Test Plan & Risk Assessment — AlgoHire QA Assessment

**Author:** Tummala Prathyusha  
**Target Applications:**
1. **UI / E2E Web Application:** SauceDemo (`https://www.saucedemo.com`)
2. **REST API Service:** Restful-Booker (`https://restful-booker.herokuapp.com`)
3. **Database Layer:** Relational Booking & User Schema (SQL Data Integrity Verification)

---

## 1. Objective & Scope
This test plan defines the quality assurance strategy across Web UI, REST API, and SQL database layers to validate functional accuracy, authentication security, boundary handling, and end-to-end data consistency.

### In-Scope
- **Web UI (SauceDemo):** User authentication (`standard_user`, `locked_out_user`, `problem_user`), product sorting, cart operations, checkout calculation (item total, tax, grand total), and order completion.
- **API Testing (Restful-Booker):** Token generation (`POST /auth`), CRUD lifecycle (`POST /booking`, `GET /booking/:id`, `PUT /booking/:id`, `PATCH /booking/:id`, `DELETE /booking/:id`), and negative authorization/404 checks.
- **SQL Verification:** Schema constraints, orphan record detection, duplicate booking checks, financial total reconciliation, and post-delete audit consistency.

### Out-of-Scope
- Load/stress performance testing beyond single-user functional execution.
- Third-party payment gateway settlement processing.

---

## 2. Test Strategy & Levels
| Test Layer | Technique / Approach | Tools Used |
| :--- | :--- | :--- |
| **Manual Functional & Exploratory** | Equivalence Partitioning, Boundary Value Analysis, Negative Testing | Chrome Browser, DevTools |
| **UI Automation** | Page Object Model (POM) + Explicit Waits | Python, Playwright / Pytest |
| **API Verification** | Chained CRUD workflow + Status & Schema Assertions | ReqBin, Postman Collection v2.1 |
| **Database Testing** | Referential integrity, aggregation & anomaly queries | SQLite / MySQL |

---

## 3. Entry & Exit Criteria
- **Entry Criteria:** Target test environments (`saucedemo.com`, `restful-booker.herokuapp.com`, and SQL schema) are reachable and seeded with baseline test data.
- **Exit Criteria:**
  - 100% of P0/P1 critical path test cases executed.
  - Zero unresolved P0 blocker defects in core checkout or booking persistence.
  - All defects documented with reproducible steps, expected vs. actual behavior, and evidence.

---

## 4. Risk Assessment Matrix
| Risk ID | Risk Description | Likelihood | Impact | Severity | Mitigation Strategy |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **RSK-01** | Unauthorized `PUT`/`PATCH`/`DELETE` requests modifying or deleting booking records without valid auth token/credentials | Medium | High | **Critical** | Execute negative API tests without `Cookie`/`Authorization` headers and assert `403 Forbidden`. |
| **RSK-02** | Checkout price or 8% tax calculation rounding mismatch on multi-item carts | Low | High | **High** | Verify item subtotal, tax, and total math via automated assertions and SQL reconciliation queries. |
| **RSK-03** | Broken product images or UI state corruption for edge-case user personas (`problem_user`) | High | Medium | **High** | Execute cross-persona exploratory runs and log visual/functional defects with screenshots. |
| **RSK-04** | Shared public sandbox data resets (`restful-booker` periodic cleanup) causing stale ID failures | High | Low | **Medium** | Chain dynamic `bookingid` and `auth_token` variables per test run rather than hardcoding IDs. |
| **RSK-05** | Orphaned child records or negative `totalprice` values persisted in database tables | Low | High | **High** | Run SQL constraint and integrity audit queries (`LEFT JOIN ... IS NULL`, `CHECK` validations). |
