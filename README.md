# QA Take-Home Assessment – Algohire Technologies

Candidate: Sri Thanishq Manda · QA Engineer · Submitted 6 Dec 2026

## Contents

| # | Deliverable | Where |
| - | ----------- | ----- |
| 1 | Report: Parts 1, 2, 4, 6 and 7 in one file | [`report/report.pdf`](report/report.pdf) (sources: [Part 1](report/part1-product-brief.md), [Part 6](report/part6-bug-reports.md), [Part 7](report/part7-test-strategy.md)) |
| 2 | Part 2 exploratory sessions | [Session 1](evidence/session-1-booking-and-dates.md) (booking form and dates), [Session 2](evidence/session-2-admin.md) (admin), [Session 3](evidence/session-3-ui-vs-api.md) (website vs API with DevTools) |
| 3 | Part 3: 35 test cases, 8 marked to automate | [`test-cases/test-cases.xlsx`](test-cases/test-cases.xlsx) |
| 4 | Part 4: Postman collection (17 requests, tokens removed) and findings | [`api/collection.json`](api/collection.json), [`api/api-findings.md`](api/api-findings.md) |
| 5 | Part 5: SQL queries, data audit, API check | [`sql/queries.sql`](sql/queries.sql), data in [`sql/setup.sql`](sql/setup.sql), bug report in [`sql/bug-report.md`](sql/bug-report.md) |
| 6 | Evidence, named to match bug and test IDs | [`evidence/`](evidence/) |
| 7 | Automation (bonus) | [`automation/`](automation/) |

## Scope

**Tested:** the Shady Meadows B&B website (guest side and admin area), the Restful-booker API, and the sample booking database from the brief.

**Not tested:** load and stress, browsers other than Chrome, real phones (only Chrome's phone view), payment (the site has none), deep security testing.

**Found:** 11 detailed bug reports and about 11 smaller issues. Most important: the same room booked twice for the same nights (data), the API accepting checkout before checkin and a negative price, and the website hiding the 409 "dates taken" error.

## Environment

- Website: https://automationintesting.online
- API: https://restful-booker.herokuapp.com (docs at `/apidoc/index.html`)
- Browser: Chrome 157.0.8103.51 (64-bit), Windows 11, laptop
- Tools: Chrome DevTools, Postman, dbfiddle.uk (PostgreSQL 19)
- Dates: 5 and 6 December 2026
- The site and API are shared and reset regularly, so some of my test data disappeared and some results can differ if you repeat them later.

## Video

Walkthrough (3 minutes or less): https://drive.google.com/file/d/12kxBaa0OlxTwc6UgVM5dNFGigdztb-9x/view

## AI use

- I did the hands-on testing myself: the website and admin sessions, DevTools checks, Postman runs, dbfiddle queries, and every screenshot.
- I used Claude (an AI assistant) as a tutor, and as a writing helper: it explained Postman and SQL, and helped draft the wording of my documents, test cases and queries. I read, ran and edited what it gave me.
- I checked its output by running every query in dbfiddle and every request in Postman, and by re-testing on the site.
- I caught and corrected its mistakes, for example a price summary it said was missing, and a SQL result that gave 31 nights for empty rooms.
- No tokens or passwords are stored in this repository.
