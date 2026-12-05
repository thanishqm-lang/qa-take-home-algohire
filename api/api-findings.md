# API findings – restful-booker

Base URL: `https://restful-booker.herokuapp.com` · Tool: Postman · Date: 5 Dec 2026

| #   | Request                               | Expected                                     | Actual                                                  | Verdict                  | Evidence                                            |
| --- | ------------------------------------- | -------------------------------------------- | ------------------------------------------------------- | ------------------------ | --------------------------------------------------- |
| 1   | `POST /auth` with a wrong password    | **401 Unauthorized** + "Bad credentials"     | **200 OK** + `{"reason": "Bad credentials"}`            | ❌ Bug – wrong status    | `evidence/screenshots/api-bug-wrong-login-returns-200.png` |
| 2   | `GET /ping` (health check)            | 200 OK                                       | 201 Created (as documented), 1.72 s                     | ⚠️ Odd – nothing created | –                                                   |
| 3   | `POST /booking` with only `firstname` | **400 Bad Request** + which fields are missing | **500 Internal Server Error**, body `Internal Server Error` | ❌ Bug – input not validated | `evidence/screenshots/api-bug-missing-fields-returns-500.png` |
| 4   | `PUT /booking/1` with no token        | 401 Unauthorized (not logged in)             | 403 Forbidden                                           | ⚠️ Minor – 403 used for both "not logged in" and "not allowed" | – |
| 5   | `POST /booking` checkout 3 Mar, checkin 5 Mar | 400 Bad Request | **200 OK**, booking saved with -2 nights | ❌ Bug – no date check (same as SQL audit A5) | `evidence/screenshots/api-sql-checkout-before-checkin-accepted.png` |
| 6   | `POST /booking` with `totalprice: -500` | 400 Bad Request | **200 OK**, -500 saved | ❌ Bug – price not checked (same as SQL audit A9) | `evidence/screenshots/api-sql-negative-price-accepted.png` |

## Why #1 matters

A client that checks only the status code treats a failed login as a success. Monitoring and alerting cannot count failed logins (no 401s), so brute-force attempts on the admin account go unnoticed.

## Why #3 matters

A 500 means the server crashed on bad input instead of checking it. The client gets no hint about what to fix, and it suggests the input reaches the code unvalidated – a common source of bigger bugs (bad data saved, injection).

## API vs documentation – 3 differences

Docs: https://restful-booker.herokuapp.com/apidoc/index.html (checked 5 Dec 2026)

| #   | Endpoint                  | Docs say                                                                                     | API actually does                                                                                 | Impact                                                                                     |
| --- | ------------------------- | -------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| D1  | `DELETE /booking/:id`     | Section header **"Success 200"**, but the example response is `HTTP/1.1 201 Created`        | Returns **201 Created** (deleting a missing booking returns **405 Method Not Allowed**, not 404)   | Docs contradict themselves; 201 means "created", not "deleted" (expected 200 or 204). Same pattern on `GET /ping` |
| D2  | `PATCH /booking/:id`      | Endpoint is PATCH, but the example curl uses **`-X PUT`** with a partial body               | Sending the docs example (**PUT** with only 2 fields) returns **400 Bad Request** – PUT needs the full booking; only PATCH does a partial update          | Anyone who copies the docs example sends the wrong method and does not get a partial update |
| D3  | `POST /auth`, `POST /booking` | Only success responses are documented; no field is marked required; no error codes listed | Wrong password → **200 OK** + `{"reason":"Bad credentials"}`; missing fields → **500 Internal Server Error** | Clients cannot know which fields are required or how errors look; the API's real error behaviour (see bugs #1 and #3) is invisible in the docs |

## Website vs API

See `evidence/session-3-ui-vs-api.md`: `GET /api/room` on automationintesting.online matches the home page for type, price, features and description; `roomName` and `accessible` are returned by the API but not shown to guests.

## How authentication works

1. `POST /auth` with `{"username": "admin", "password": "password123"}` returns a **token**.
2. Requests that change data (**PUT, PATCH, DELETE**) must send it as the header `Cookie: token=<token>`.
   Alternative: `Authorization: Basic YWRtaW46cGFzc3dvcmQxMjM=` (base64 of `admin:password123`).
3. Reading (`GET`) and creating (`POST /booking`) need **no auth**.
4. No token or a wrong token → **403 Forbidden** (checked by "Update without token" and "Update with wrong token").
5. Tokens stop working when the demo API resets its data, so the collection logs in first and saves the token into `{{token}}`; every later request uses the variable – never a pasted value.

**Security note:** anyone can create bookings without logging in, and every user shares one admin account – any token can change or delete any booking.

**Credentials in this repo:** the environment file (with username, password and token) is git-ignored; the exported collection uses `{{username}}`, `{{password}}` and `{{token}}` only.
