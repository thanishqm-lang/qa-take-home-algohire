# API findings – restful-booker

Base URL: `https://restful-booker.herokuapp.com` · Tool: Postman · Date: 5 Dec 2026

| #   | Request                               | Expected                                     | Actual                                                  | Verdict                  | Evidence                                            |
| --- | ------------------------------------- | -------------------------------------------- | ------------------------------------------------------- | ------------------------ | --------------------------------------------------- |
| 1   | `POST /auth` with a wrong password    | **401 Unauthorized** + "Bad credentials"     | **200 OK** + `{"reason": "Bad credentials"}`            | ❌ Bug – wrong status    | `evidence/screenshots/api-bug-wrong-login-returns-200.png` |
| 2   | `GET /ping` (health check)            | 200 OK                                       | 201 Created (as documented), 1.72 s                     | ⚠️ Odd – nothing created | –                                                   |
| 3   | `POST /booking` with only `firstname` | **400 Bad Request** + which fields are missing | **500 Internal Server Error**, body `Internal Server Error` | ❌ Bug – input not validated | `evidence/screenshots/api-bug-missing-fields-returns-500.png` |
| 4   | `PUT /booking/1` with no token        | 401 Unauthorized (not logged in)             | 403 Forbidden                                           | ⚠️ Minor – 403 used for both "not logged in" and "not allowed" | – |

## Why #1 matters

A client that checks only the status code treats a failed login as a success. Monitoring and alerting cannot count failed logins (no 401s), so brute-force attempts on the admin account go unnoticed.

## Why #3 matters

A 500 means the server crashed on bad input instead of checking it. The client gets no hint about what to fix, and it suggests the input reaches the code unvalidated – a common source of bigger bugs (bad data saved, injection).
