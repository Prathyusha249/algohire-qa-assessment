# Comprehensive Test Cases — SauceDemo & Restful-Booker

**Author:** Tummala Prathyusha  
**Execution Summary:** 18 Test Cases | 15 Passed | 3 Failed (Logged in `docs/bug-reports.md`)

---

## Module A: SauceDemo Web Application (`https://www.saucedemo.com`)

| TC ID | Scenario / Title | Type | Preconditions | Test Steps | Expected Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-UI-01** | Valid login with `standard_user` | Positive | User is on login page | 1. Enter `standard_user` & `secret_sauce`<br>2. Click **Login** | Redirects to `/inventory.html` with 6 products displayed | **Pass** |
| **TC-UI-02** | Login blocked for `locked_out_user` | Negative | User is on login page | 1. Enter `locked_out_user` & `secret_sauce`<br>2. Click **Login** | Login fails; displays error: *"Epic sadface: Sorry, this user has been locked out."* | **Pass** |
| **TC-UI-03** | Login validation with empty password | Boundary | User is on login page | 1. Enter `standard_user`, leave password blank<br>2. Click **Login** | Displays validation message: *"Epic sadface: Password is required"* | **Pass** |
| **TC-UI-04** | Product catalog display for `problem_user` | Exploratory | Logged in as `problem_user` | 1. Inspect product thumbnails on `/inventory.html` | Each product displays its unique corresponding image | **Fail** (`BUG-01`) |
| **TC-UI-05** | Sort products by Price (Low to High) | Positive | Logged in as `standard_user` | 1. Select **Price (low to high)** from sort dropdown | Products reorder ascending from `$7.99` to `$49.99` | **Pass** |
| **TC-UI-06** | Sort products on `problem_user` account | Negative | Logged in as `problem_user` | 1. Select **Price (low to high)** from sort dropdown | Product order updates according to selected sort filter | **Fail** (`BUG-02`) |
| **TC-UI-07** | Add multiple items & verify cart badge count | Positive | Logged in as `standard_user` | 1. Add *Sauce Labs Backpack* (`$29.99`)<br>2. Add *Sauce Labs Bike Light* (`$9.99`) | Shopping cart badge updates to `2`; both items appear in `/cart.html` | **Pass** |
| **TC-UI-08** | Checkout subtotal & 8% tax calculation | Positive | 2 items (`$29.99` + `$9.99`) in cart | 1. Click **Checkout**<br>2. Enter First Name, Last Name, Zip (`522413`)<br>3. Click **Continue** | Item total = `$39.98`, Tax = `$3.20`, Grand Total = `$43.18` | **Pass** |
| **TC-UI-09** | Checkout with empty postal code | Boundary | Items in cart; Step One page | 1. Enter First & Last Name, leave Zip blank<br>2. Click **Continue** | Blocks navigation; displays *"Error: Postal Code is required"* | **Pass** |
| **TC-UI-10** | Complete order placement end-to-end | E2E | Valid checkout summary screen | 1. Click **Finish** | Navigates to `/checkout-complete.html` with *"Thank you for your order!"* | **Pass** |

---

## Module B: Restful-Booker REST API (`https://restful-booker.herokuapp.com`)

| TC ID | Scenario / Title | Endpoint | Request Details | Expected Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-API-01** | Generate valid authentication token | `POST /auth` | Body: `{"username":"admin","password":"password123"}` | `200 OK` with non-empty alphanumeric `token` string | **Pass** |
| **TC-API-02** | Reject invalid login credentials | `POST /auth` | Body: `{"username":"admin","password":"wrong"}` | `200 OK` with `{"reason": "Bad credentials"}` (No token issued) | **Pass** |
| **TC-API-03** | Create new booking record | `POST /booking` | Valid JSON guest payload (`Prathyusha Tummala`, `4500`) | `200 OK` returning generated `bookingid` & echoed booking object | **Pass** |
| **TC-API-04** | Retrieve booking details by ID | `GET /booking/:id` | Valid `bookingid` from `TC-API-03` | `200 OK` returning exact persisted booking JSON | **Pass** |
| **TC-API-05** | Full update booking with valid auth (`PUT`) | `PUT /booking/:id` | Valid full JSON payload + `Basic Auth` / `Cookie: token` | `200 OK` with all fields updated (`totalprice: 5200`) | **Pass** |
| **TC-API-06** | Partial update booking (`PATCH`) | `PATCH /booking/:id` | Partial JSON `{"totalprice":5500,"additionalneeds":"Late Checkout"}` | `200 OK` updating only specified fields while preserving others | **Pass** |
| **TC-API-07** | Block unauthorized `PUT` without auth header | `PUT /booking/:id` | Valid JSON body with **no** `Cookie` or `Authorization` header | `403 Forbidden` rejecting unauthenticated modification | **Pass** |
| **TC-API-08** | Delete booking & verify removal (`DELETE` + `GET`) | `DELETE /booking/:id` | Valid `bookingid` + `Basic Auth` / `Cookie: token` | `DELETE` returns `201 Created`; subsequent `GET` returns `404 Not Found` | **Pass** |
