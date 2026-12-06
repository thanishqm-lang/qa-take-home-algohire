# Exploratory Session 1 – Booking form, dates and home page

|                 |                                                                                                            |
| --------------- | ---------------------------------------------------------------------------------------------------------- |
| **Charter**     | Explore the guest booking form and date selection with boundary values to discover validation bugs         |
| **Heuristic**   | Boundary values / equivalence partitioning (past, same-day, long stays; empty, invalid and extreme inputs) |
| **Date / time** | 5 Dec 2026, ~15:15 – 16:35 IST                                                                             |
| **Environment** | Chrome · Windows 11 · Laptop                                                                               |
| **Area**        | https://automationintesting.online (guest side) + admin login page                                         |

## What I tried and what happened

| #   | Test                                                        | Result                                                                                                                                                                                             | Verdict                                                                                                                            |
| --- | ----------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Book a date in the past                                     | Booking accepted                                                                                                                                                                                   | ❌ Bug                                                                                                                             |
| 2   | Same check-in and check-out date (0 nights)                 | Booking accepted                                                                                                                                                                                   | ❌ Bug                                                                                                                             |
| 3   | Book the same room on the same dates as an existing booking | First try looked accepted, but the site reset in between and wiped the first booking. Re-test: 2nd booking on the same dates → endless loading / "page not found", no "room not available" message | ⚠️ Double booking is blocked, but the UI shows no clear error → Bug (error handling). Confirm in DevTools: POST /api/booking → 409 |
| 4   | Long stay – is a total price shown? | After selecting dates a Price Summary appears: £225 x 3 nights = £675, + £25 cleaning + £15 service = £715 total. Maths is right. (First I missed it, it only shows after the dates are selected) | ✅ Pass |
| 5   | Submit booking with all fields empty                        | Validation errors shown                                                                                                                                                                            | ✅ Pass                                                                                                                            |
| 6   | Email `abc`, phone `abcd`                                   | Validation errors shown                                                                                                                                                                            | ✅ Pass                                                                                                                            |
| 7   | One-letter name / very long name                            | Validation errors shown                                                                                                                                                                            | ✅ Pass                                                                                                                            |
| 8   | Availability in the booking calendar                        | Hard to tell which dates are free or taken                                                                                                                                                         | ⚠️ UX issue                                                                                                                        |
| 9   | Room images                                                 | Some room images do not load                                                                                                                                                                       | ❌ Bug                                                                                                                             |
| 10  | "Amenities" link/button                                     | Nothing happens                                                                                                                                                                                    | ❌ Bug                                                                                                                             |
| 11  | Social media links in footer                                | Go back to the home page instead of the social site                                                                                                                                                | ❌ Bug                                                                                                                             |
| 12  | Location map                                                | Static image, not a link to a map                                                                                                                                                                  | ⚠️ UX suggestion                                                                                                                   |
| 13  | Admin login page                                            | "Logout" button shown before logging in                                                                                                                                                            | ❌ Bug                                                                                                                             |
| 14  | Booking flow                                                | Confirmed with no payment step                                                                                                                                                                     | ❓ Question for product owner                                                                                                      |

## Bugs found

Past dates bookable · 0-night booking accepted · no clear error when the dates are already taken (endless loading) · room images missing · Amenities does nothing · social links go home · Logout shown before login.

## Follow-ups

- Check the double booking in admin → Report (do both bookings appear?)
- Check via the API whether past-date / 0-night / overlapping bookings are rejected there (Part 4)
- Check via DevTools whether the price on screen matches the API (Session 3)

## Added later (6 Dec)

- Room card button says **"Book now"**, but the booking form button says **"Reserve Now"** – same action, two different words (minor UX).
- Price Summary says "£100 x **1 nights**" – should be "1 night" (small text bug). Screenshot: `screenshots/ui-price-summary-1-nights-plural.webp`
- Name `<b>Test</b>` + last name `O'Neil` -> after Reserve Now the page showed "This page couldn't load" and no booking was saved. Same booking with a normal name worked. Cause (the `<b>` or the apostrophe) not found yet. Screenshot: `screenshots/bug-special-chars-name-page-couldnt-load.png`
- 6 Dec re-test: past dates (1-3 Dec) still confirmed. 0 nights (same day in and out) now shows 'This page couldn't load' after Reserve Now and nothing is saved (in this session the booking was accepted). Screenshot: `screenshots/bug02-zero-night-page-couldnt-load.png`
