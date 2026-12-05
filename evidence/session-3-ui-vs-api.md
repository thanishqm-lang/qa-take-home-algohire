# Exploratory Session 3 – Website vs API (DevTools)

|                 |                                                                                                                    |
| --------------- | ------------------------------------------------------------------------------------------------------------------ |
| **Charter**     | Compare what the guest website shows with what the API returns, using Chrome DevTools, to discover data mismatches |
| **Heuristic**   | SFDIPOT – **D**ata and **I**nterfaces (is every field the API sends shown correctly on screen?)                    |
| **Date / time** | 5 Dec 2026, ~17:15 – 17:40 IST                                                                                     |
| **Environment** | Chrome DevTools (Network → Fetch/XHR, Console, Issues) · Windows 11 · Laptop                                       |
| **Area**        | Home page room cards ↔ `GET /api/room`                                                                             |

## Website vs API comparison (`GET /api/room`)

| Field       | API returns                                          | Website shows                | Match? |
| ----------- | ---------------------------------------------------- | ---------------------------- | ------ |
| type        | Single / Double / Suite                              | Single / Double / Suite      | ✅     |
| roomPrice   | 100 / 150 / 225                                      | £100 / £150 / £225 per night | ✅     |
| features    | TV, WiFi, Safe · TV, Radio, Safe · Radio, WiFi, Safe | Same icons                   | ✅     |
| description | Lorem-ipsum texts                                    | Same texts                   | ✅     |
| image       | /images/room1.jpg, room2.jpg, room3.jpg              | Pictures load                | ✅     |
| roomName    | "101", "102", "103"                                  | **Not shown** on the card    | ⚠️     |
| accessible  | true for all 3                                       | **Not shown** on the card    | ⚠️     |

**Result:** core data (price, type, features, description) matches. The room number and accessibility flag are returned by the API but not shown to guests on the home page – a guest who needs an accessible room cannot tell from the listing.

## Other observations

- Earlier, a room created by another user had `image: "https://www.mwtestconsultancy.co.uk/img/room1.jpg"`, which returns 404 → explains the missing room image on the website (rooms created in admin get a default image URL that does not exist).
- Booking the same room on dates that are already taken: the website showed endless loading / "page not found" instead of an error. Sending the same booking to `POST /api/booking` returns **409 Conflict** → the API blocks the double booking, but the website does not show the error. (Re-check in Postman in Part 4.)
- Console: no JavaScript errors. Chrome "Issues" counter showed 8 (3 errors, 5 warnings), but the Issues panel listed nothing to inspect.

## Findings

- UX/accessibility: room number and accessibility not shown on room cards although the API provides them.
- Bug (non-obvious): double-booking conflict (409) is not shown to the guest – endless loading instead of "dates not available".
- Bug: default image URL for admin-created rooms is broken (404).

## Evidence

`screenshots/s3-devtools-room-api.webp`, `s3-api-room-details.png`, `s3-ui-vs-api-rooms.webp`, `s3-console-no-errors.webp`
