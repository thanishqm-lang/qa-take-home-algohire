# Part 6 – Bug reports

Tested on 5–6 Dec 2026. Website: https://automationintesting.online · API: https://restful-booker.herokuapp.com · Chrome, Windows 11, laptop, Postman.

**Severity** = how bad the damage is. **Priority** = how soon it should be fixed.

## Summary

| ID | Title | Kind | Severity | Priority |
| -- | ----- | ---- | -------- | -------- |
| BUG-01 | Dates already taken: page loads forever, no message (API says 409) | Bug – website and API disagree | High | High |
| BUG-02 | Booking in the past is accepted | Bug – validation | High | High |
| BUG-03 | Admin cannot save any branding change | Bug – admin state | Medium | Medium |
| BUG-04 | Room made in admin shows broken image, wrong alt text and placeholder text to guests | Bug + accessibility – admin to public site | Medium | Medium |
| BUG-05 | Admin can create two rooms with the same number | Data integrity bug | Medium | Medium |
| BUG-06 | API: wrong password returns 200 OK | API bug | Medium | Medium |
| BUG-07 | API: booking with missing fields returns 500 | API bug | Medium | High |
| BUG-08 | API: checkout before checkin and a negative price are accepted | API bug + data | High | High |
| BUG-09 | Room 101 is booked twice for the same nights (sample database) | Data problem | Critical | High |
| BUG-10 | API docs do not match the API (3 places) | Documentation mismatch | Low | Low |
| BUG-11 | 0-night stay: page "couldn't load" instead of a message | Bug – error handling | Medium | Medium |

Minor issues I also saw are listed at the end.

---

## BUG-01 – Dates already taken: page loads forever, no message

**Kind:** Bug (website and API disagree). **Environment:** website, Chrome DevTools open.

**Steps**
1. Book the Single room for 5–6 Dec as a guest (works).
2. Open the same room again and pick the same dates with other guest details.
3. Click **Reserve Now**.

**Actual:** the panel keeps loading (after a reload: "page not found"). No message. In DevTools the request `POST /api/booking` returns **409 Conflict**, so the server did refuse the booking, but the guest is never told.

**Expected:** a clear message such as "these dates are not available", and the guest can pick other dates. *Source:* the API already refuses the booking (409), so the page only needs to show it. Also my product brief, risk #1 (double booking).

**Severity: High** – the guest cannot tell whether the booking worked, may retry or leave. **Priority: High** – it is the main flow of the site.

**Evidence:** `evidence/screenshots/bug-endless-loading-booking-panel.webp`. The 409 I saw when I repeated the request through the API (can be repeated in Postman).

---

## BUG-02 – Booking in the past is accepted

**Kind:** Bug (validation). **Environment:** website, Chrome, 6 Dec 2026.

**Steps**
1. Open room 1 and book dates in the past (I used 1–3 Dec 2026; today was 6 Dec).
2. Fill in valid guest details and click **Reserve Now**.

**Actual:** "Booking Confirmed" for 2026-12-01 – 2026-12-03.

**Expected:** refused with a message. A stay must start today or later. *Source:* basic booking rule, risk #4 in my product brief. The same kind of row is in the sample database (booking 5, booked after its check-in date, audit check A10).

**Severity: High** – wrong bills, rooms blocked for nothing. **Priority: High** – one date check fixes it.

**Evidence:** `evidence/screenshots/bug02-past-dates-booking-confirmed.webp` (also Session 1 notes, check 1).

---

## BUG-03 – Admin cannot save any branding change

**Kind:** Bug (admin state, not obvious). **Environment:** admin area, logged in.

**Steps**
1. Log in at `/admin` and open **Branding**.
2. Change only the B&B name and click **Submit**.

**Actual:** error "Url should be a correct url format". The logo field is pre-filled with `/images/rbp-logo.jpg`, and the form's own check rejects that value. Nothing is saved.

**Expected:** the change is saved. A value the form fills in by itself should pass the form's own validation. *Source:* the form contradicts itself.

**Severity: Medium** – the owner cannot change the branding (workaround: type a full URL). **Priority: Medium.**

**Evidence:** `evidence/screenshots/bug-branding-cannot-save-logo-url.png`, `bug-branding-url-error-message.png`.

---

## BUG-04 – Room made in admin shows a broken image, wrong alt text and placeholder text

**Kind:** Bug + accessibility (admin change reaches the public site). **Environment:** admin and home page.

**Steps**
1. In admin create room 999 (Double, £200, WiFi, TV) without choosing an image.
2. Open the home page and look at the new room card.

**Actual:** broken image icon. The alt text says "Single Room" for a Double room. The description shows "Please enter a description for this room". The default image address `https://www.mwtestconsultancy.co.uk/img/room1.jpg` returns 404. The same missing image and placeholder text show on the room page on a phone screen.

**Expected:** a working default picture, an alt text that matches the room type, and no admin placeholder text shown to guests. *Source:* alt text must describe the picture (WCAG 1.1.1), and guests should never see admin placeholders.

**Severity: Medium** – the public site looks broken, and a screen reader tells a blind guest the wrong room type. **Priority: Medium.**

**Evidence:** `evidence/screenshots/bug-double-room-card.png`, `ui03-mobile-room-page-missing-image.png`.

---

## BUG-05 – Admin can create two rooms with the same number

**Kind:** Data integrity bug. **Environment:** admin, Rooms page.

**Steps**
1. Log in to admin → **Rooms**.
2. Create a new room with number **101** (it already exists).

**Actual:** the second room 101 is created. The list shows two rooms numbered 101.

**Expected:** refused with "room number already exists". *Source:* a room number identifies one room. The same problem is in the sample database (room ids 1 and 6, audit check A1).

**Severity: Medium** – two bookings for "room 101" can mean different rooms. **Priority: Medium.**

**Evidence:** `evidence/screenshots/bug-duplicate-room-101.png`, `bug-duplicate-room-101-created-by-me.png`.

---

## BUG-06 – API: wrong password returns 200 OK

**Kind:** API bug.

**Steps:** `POST /auth` with body `{"username": "admin", "password": "wrongpass123"}`

**Actual:** `200 OK` with `{"reason": "Bad credentials"}`.

**Expected:** `401 Unauthorized`. *Source:* HTTP rules (RFC 9110): a failed login is 401, not a success.

**Severity: Medium** – any client that only reads the status code treats a failed login as a success. **Priority: Medium** – failed logins cannot be counted, so password guessing is not noticed.

**Evidence:** `evidence/screenshots/api-bug-wrong-login-returns-200.png` (Postman request "Login wrong password").

---

## BUG-07 – API: booking with missing fields returns 500

**Kind:** API bug.

**Steps:** `POST /booking` with body `{"firstname": "OnlyName"}`

**Actual:** `500 Internal Server Error`, body "Internal Server Error".

**Expected:** `400 Bad Request` saying which fields are missing. *Source:* a client mistake must not look like a server crash.

**Severity: Medium** – the server crashes on incomplete input and gives the caller no hint. **Priority: High** – anyone can trigger it, and it hides what the API really requires.

**Evidence:** `evidence/screenshots/api-bug-missing-fields-returns-500.png` (Postman test "Rejected as bad request (400)" fails on purpose).

---

## BUG-08 – API: checkout before checkin and a negative price are accepted

**Kind:** API bug + data. **Environment:** Postman.

**Steps**
1. `POST /booking` with `checkin` 2026-03-05 and `checkout` 2026-03-03.
2. `POST /booking` with `"totalprice": -500`.

**Actual:** both return `200 OK` and the booking is saved (ids 4028 and 242), with −2 nights and a price of −500.

**Expected:** `400 Bad Request` for both. *Source:* checkout must be after checkin and a price cannot be negative. My SQL audit found exactly this kind of row in the sample database (bookings 3 and 8, checks A5 and A9), and these requests show the API lets it in.

**Severity: High** – bad dates and prices go straight into billing and availability. **Priority: High.**

**Evidence:** `evidence/screenshots/api-sql-checkout-before-checkin-accepted.png`, `api-sql-negative-price-accepted.png`.

---

## BUG-09 – Room 101 is booked twice for the same nights (sample database)

**Kind:** Data problem. Full report with query, output, cause and fix: [`sql/bug-report.md`](../sql/bug-report.md).

**In short:** bookings 1 (Rahul Verma, 10–14 Mar) and 2 (Meera Nair, 12–15 Mar) are both confirmed for room 101, so the nights of 12 and 13 March are sold twice. Booking 2 was also charged twice.

**Severity: Critical** – two guests arrive for one room. **Priority: High** – the stays start in about 10 days.

**Evidence:** `evidence/screenshots/sql-audit-all-18-results.png` (check A8) and `sql/queries.sql`.

---

## BUG-10 – API docs do not match the API

**Kind:** Documentation mismatch. Docs: `/apidoc/index.html`.

| # | Docs say | API does |
|---|----------|----------|
| 1 | `DELETE /booking/:id` is listed as "Success 200" but its example shows `201 Created` | Returns **201**. A missing booking returns **405**, not 404 |
| 2 | `PATCH /booking/:id` example uses `curl -X PUT` with 2 fields | A PUT with 2 fields returns **400**. Only PATCH does a partial update |
| 3 | Only success answers are shown. No required fields, no error codes | Wrong login is **200**, missing fields give **500** (BUG-06, BUG-07) |

**Expected:** docs that show the real status codes, the right method, and the errors. *Source:* the docs themselves contradict each other.

**Severity: Low** – nothing breaks, people just lose time. **Priority: Low.**

**Evidence:** `api/api-findings.md` (section "API vs documentation") and the Postman runs in `evidence/screenshots/api-runner-15-requests-26-of-27.png`.

---

## BUG-11 – 0-night stay: page "couldn't load" instead of a message

**Kind:** Bug (error handling). **Environment:** website, Chrome.

**Steps**
1. Open room 1, select the same day as check-in and check-out in the calendar (6 Dec).
2. Click **Reserve Now**.

**Actual:** the page changes to `/reservation/1?checkin=2026-12-06&checkout=2026-12-06` and shows **"This page couldn't load"** (Reload / Back). No message about the dates, and no booking was saved (checked in the booking list for room 1). Opening a link with the same check-in and check-out also gives the same error. In Session 1 a 0-night booking was accepted, so the behaviour is not stable either way.

**Expected:** a clear message such as "check-out must be after check-in", and no crash. *Source:* a stay needs at least 1 night (same rule as BUG-02), and a guest should never see a blank error page. The sample database has the same bad row (booking 4, audit check A5).

**Severity: Medium** – the guest is stuck and gets no help, but nothing wrong is saved. **Priority: Medium.**

**Evidence:** `evidence/screenshots/bug02-zero-night-page-couldnt-load.png`, `bug-reservation-url-same-day-page-couldnt-load.png`.

---

## Other issues I saw (not written up in full)

| What | Kind |
| ---- | ---- |
| Footer social media links go back to the home page | Bug (UI) |
| "Amenities" link does nothing | Bug (UI) |
| A Logout button is shown on the admin login page before logging in | Bug (UI) |
| Price summary says "1 nights" | Text bug |
| Room card button says "Book now", the booking form says "Reserve Now" | UX (wording) |
| Name `<b>Test</b>` with last name `O'Neil` gives "This page couldn't load", nothing saved (normal name works, cause not isolated) | Bug (to investigate) |
| Room number and accessibility are returned by `/api/room` but not shown on the cards | UX / accessibility |
| Hard to see which dates are free in the calendar | UX |
| Booking is confirmed with no payment step | Question for the product owner |
| `GET /ping` answers 201 Created and took about 1.7 s | API oddity |
| No token and wrong token both give 403 (no token should be 401) | API oddity |
