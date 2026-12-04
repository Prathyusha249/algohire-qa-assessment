# Defect & Bug Reports — AlgoHire QA Assessment

**Author:** Tummala Prathyusha  
**Applications Tested:** SauceDemo Web UI (`https://www.saucedemo.com`) & Restful-Booker REST API (`https://restful-booker.herokuapp.com`)

---

## BUG-01: Product Catalog Displays Identical Broken Dog Thumbnail for All Items (`problem_user`)
- **Severity:** High
- **Priority:** P2
- **Environment:** Chrome Mobile / Desktop Web — `https://www.saucedemo.com/inventory.html`
- **Account:** `problem_user` / `secret_sauce`
- **Linked Test Case:** `TC-UI-04`
- **Steps to Reproduce:**
  1. Navigate to `https://www.saucedemo.com`.
  2. Enter `problem_user` in Username and `secret_sauce` in Password.
  3. Click **Login** and observe the product listing thumbnails on `/inventory.html`.
- **Expected Result:** Each of the 6 catalog items should display its own accurate product image (Backpack, Bike Light, Bolt T-Shirt, etc.).
- **Actual Result:** All 6 catalog cards render the exact same dog placeholder image (`/static/media/sl-404.168b1cce.jpg`), preventing customers from visually verifying items before purchase.

---

## BUG-02: Product Sort Dropdown Fails to Reorder Inventory Items (`problem_user`)
- **Severity:** Medium
- **Priority:** P2
- **Environment:** Chrome Mobile / Desktop Web — `https://www.saucedemo.com/inventory.html`
- **Account:** `problem_user` / `secret_sauce`
- **Linked Test Case:** `TC-UI-06`
- **Steps to Reproduce:**
  1. Log in as `problem_user` / `secret_sauce`.
  2. Click the product sort dropdown in the top-right header (`Name (A to Z)`).
  3. Select **Price (low to high)** or **Name (Z to A)**.
- **Expected Result:** Product grid dynamically re-sorts according to the selected filter option (`$7.99` first for low-to-high).
- **Actual Result:** The UI remains locked in the default `Name (A to Z)` order (`$29.99` Sauce Labs Backpack remains first) and ignores user sort selections.

---

## BUG-03: Inconsistent HTTP Status Codes Returned by Restful-Booker API (`200` on Auth Failure & `201` on Delete)
- **Severity:** Low (API Contract / REST Compliance)
- **Priority:** P3
- **Environment:** REST API — `https://restful-booker.herokuapp.com`
- **Linked Test Cases:** `TC-API-02`, `TC-API-08`
- **Steps to Reproduce:**
  1. Send `POST https://restful-booker.herokuapp.com/auth` with invalid credentials (`{"username":"admin","password":"wrong"}`).
  2. Send `DELETE https://restful-booker.herokuapp.com/booking/{valid_id}` with valid Basic Auth / Cookie token.
- **Expected Result:**
  - Invalid authentication (`POST /auth`) should return **`401 Unauthorized`**.
  - Successful resource deletion (`DELETE /booking/:id`) should return **`200 OK`** or **`204 No Content`**.
- **Actual Result:**
  - `POST /auth` returns **`200 OK`** with body `{"reason": "Bad credentials"}` instead of `401`.
  - `DELETE /booking/:id` returns **`201 Created`** (`Created`) instead of `200`/`204`, which can break strict automated status assertions expecting standard HTTP semantics.
