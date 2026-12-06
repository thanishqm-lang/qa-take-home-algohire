# Part 7 – Test strategy and improvements

This is how I would test the Shady Meadows B&B product over time. The examples come from what I found in Parts 2 to 6.

## 1. How I would split the testing (test pyramid)

```
          /\          Manual exploratory   (few hours per release)
         /  \         UI end-to-end        (about 10 tests)
        /----\        API tests            (about 50 requests)
       /------\       Unit tests           (hundreds, run on every commit)
```

| Layer | Share (rough) | What it covers here | Why this layer |
| ----- | ------------- | ------------------- | -------------- |
| **Unit** | most | price = nights x rate + fees, date rules (checkout after checkin, not in the past), overlap rule, email and phone checks | Runs in seconds, finds the exact line, cheap to keep. Bugs like BUG-02 and BUG-08 are one `if` each |
| **API** | many | booking rules, 409 on double booking, 400 on bad or missing input, 401/403 on auth, right status codes | Most of my bugs were here (wrong status codes, no validation). No browser needed, so fast and stable. My Postman collection can already run in a pipeline |
| **UI end-to-end** | few | only the main journeys: book a room, admin login, admin creates a room and it shows on the home page | Slow and breaks easily, so only the journeys that must never fail |
| **Manual exploratory** | a few hours | new features, look and feel, accessibility, odd behaviour | A script only checks what we thought of. I found BUG-01, BUG-03 and BUG-04 by exploring and comparing the website with the API |

**Rule I follow:** test a thing at the lowest layer that can catch it. If a date check can be tested in a unit test, I do not test it through the browser.

## 2. Smoke suite, regression suite, release checklist

**Smoke suite** (about 10 minutes, runs on every deployment). It answers "is the site basically working?"
1. Home page loads and shows the rooms
2. Book a free room (F-01)
3. Empty booking form is refused (N-01)
4. Admin login works (F-08)
5. Admin page without login is blocked (NF-03)
6. Room created in admin appears on the home page (I-02)
7. `GET /ping` and `GET /booking` answer

**Regression suite** (runs nightly and before every release). It answers "did the new change break something that worked?"
- all 35 test cases in `test-cases.xlsx` (the 8 marked "automate first" are automated first)
- the 17 Postman requests
- the data check queries from `sql/queries.sql` (they must return no rows on a copy of the real data)
- **one new test for every bug that gets fixed** (BUG-01 to BUG-11), so it can never come back

**Release checklist**
- [ ] Smoke suite is green on the release build
- [ ] Regression suite has no new failures; known failures are listed
- [ ] No open Critical or High bug (today: BUG-01, 02, 08 and 09)
- [ ] Data check queries return no rows
- [ ] API docs match what the API really does
- [ ] Demo or default admin passwords are changed
- [ ] Quick accessibility check (keyboard only, alt text)
- [ ] Checked on Chrome and one phone-size screen
- [ ] Rollback plan ready and someone is on call

## 3. Test data and flaky tests in a shared environment that resets

**What went wrong for me this weekend:** the site reset and my rooms and bookings disappeared; other testers' bookings used my dates; the API token died after a reset; Postman kept an old token in its cookie jar and one request had a token typed in by hand.

**How I would handle it**
- Every test **creates its own data** with a unique name (`test-guest-<time>`) and **deletes it at the end**
- Use far-future dates chosen at random per run, and never depend on data that "should already be there" (like booking 1)
- **Log in at the start of each run** and keep the token in a variable, never typed in
- Check the starting state first ("is this room free?") and never edit data I did not create (rooms 101 to 103)
- Best fix: our own test environment and database that resets on our schedule

**Flaky test** = sometimes passes, sometimes fails, with no code change. I run it 3 times to confirm, find the cause (data clash, reset, timing), and fix the cause: wait for the response or element, not a fixed sleep, and no blind retries. If it cannot be fixed now it goes to a "quarantine" group that does not block the release, with an owner and a date. I also track the flaky rate.

## 4. The first 3 quality measures I would track

| # | Measure | Why |
| - | ------- | --- |
| 1 | **Bugs found after release**, per release | Shows whether testing catches problems before customers do. Target: going down, and Critical = 0 |
| 2 | **Time to fix Critical and High bugs** (found to fixed) | A double booking costs money every day it stays. Target: Critical within 1 day |
| 3 | **Flaky rate** (share of automated runs that need a re-run to pass) | If people stop trusting the tests, they ignore failures. Target: under 2% |

I would not start with "number of tests" or "code coverage": both are easy to push up without making the product better.

## 5. Five improvements, in priority order

| # | Problem | Change | Effort | Value |
| - | ------- | ------ | ------ | ----- |
| 1 | The same room can be booked twice for the same nights, and a double click or a second path can slip past the check (BUG-09; the website did refuse it with a 409, so the rule exists only in one place) | Re-check availability inside the same transaction that saves the booking, and add a database rule that refuses overlapping bookings. Clean the existing overlaps first | Medium | **Very high** – two guests, one room, refunds |
| 2 | The API and website accept bad input: past dates, checkout before checkin, negative price, missing fields (500) (BUG-02, 07, 08, 11) | Validate on the server and return `400` with a clear message. Add `UNIQUE`, `CHECK` and `FOREIGN KEY` rules for the same cases (BUG-05) | Low | **High** – stops bad data at the door |
| 3 | The website hides errors: endless loading on a taken date, blank "page couldn't load" (BUG-01, 11) | Show the API message ("these dates are not available") and a friendly error page with a way back | Low | **High** – the guest knows what to do |
| 4 | Wrong status codes and docs that disagree with the API (BUG-06, 10) | `401` for failed login, `400` for bad input, `404` for a missing booking. Fix the docs examples and run them as automated tests | Low | Medium – fewer wrong assumptions by clients |
| 5 | Testing on a shared site that resets makes tests flaky | A test environment of our own that resets on our schedule, plus the smoke suite running automatically on every change | Medium | **High** – tests the team can trust |
