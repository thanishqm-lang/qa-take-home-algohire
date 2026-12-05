# Exploratory Session 2 – Admin area

|                 |                                                                                                                         |
| --------------- | ----------------------------------------------------------------------------------------------------------------------- |
| **Charter**     | Explore the admin area with create / edit / delete actions and access checks to discover data-integrity and access bugs |
| **Heuristic**   | CRUD + state tour (create something, check it everywhere it should appear) and boundary values on admin inputs          |
| **Date / time** | 5 Dec 2026, ~16:45 – 17:10 IST                                                                                          |
| **Environment** | Chrome · Windows 11 · Laptop                                                                                            |
| **Area**        | https://automationintesting.online/admin – Rooms, Branding, login/logout                                                |

## What I tried and what happened

| #   | Test                                                  | Result                                                                                                                                                               | Verdict                                       |
| --- | ----------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------- |
| 1   | Create room 999 (Double, £200, WiFi + TV)             | Created and listed                                                                                                                                                   | ✅ Pass                                       |
| 2   | Does the new room appear on the guest home page?      | Yes – Double, £200, WiFi, TV                                                                                                                                         | ✅ Pass (integration)                         |
| 3   | New room card on the guest page                       | No image (broken image icon); image alt text says "Single Room" for a Double room; description shows admin placeholder "Please enter a description for this room"    | ❌ Bugs (UI / accessibility / UX)             |
| 4   | Create room 998 with price -50                        | Rejected: "must be greater than or equal to 1"                                                                                                                       | ✅ Pass – ⚠️ message does not say which field |
| 5   | Create a room with a number that already exists (101) | Accepted – two rooms numbered 101                                                                                                                                    | ❌ Bug (data integrity)                       |
| 6   | Branding: change only the B&B Name and Submit         | Rejected: "Url should be a correct url format" – the pre-filled Logo value `/images/rbp-logo.jpg` fails the form's own URL check, so no branding change can be saved | ❌ Bug (non-obvious)                          |
| 7   | Log out, then open /admin/rooms directly              | Redirected to the Login form                                                                                                                                         | ✅ Pass (access control)                      |

## Bugs found

Duplicate room numbers allowed · Branding cannot be saved (default logo URL fails validation) · New room card: missing image, wrong alt text, placeholder description shown to guests.

## Notes

- The site resets its data regularly; rooms created during the session disappeared after a reset.
- Screenshots: `screenshots/pass-room-999-created.png`, `bug-double-room-card.png`, `pass-negative-price-rejected.png`, `bug-duplicate-room-101-created-by-me.png`, `bug-branding-cannot-save-logo-url.png`, `bug-branding-url-error-message.png`, `pass-admin-rooms-requires-login.png`
