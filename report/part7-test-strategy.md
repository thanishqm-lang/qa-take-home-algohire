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

**What went wrong for me this weekend:**
- The site reset and my rooms and bookings disappeared
- Other testers' bookings (names I did not create) were using the dates I wanted
- The API token stopped working after a reset, and my chain failed
- Postman kept an old token in its cookie jar, and one request had a token typed in by hand

**How I would handle it:**
- Every test **creates its own data** with a unique name (for example `test-guest-<time>`) and **deletes it at the end**
- Use dates far in the future, chosen at random per run, so other people rarely clash
- Never depend on data that "should already be there" (like booking 1)
- **Log in at the start of each run** and keep the token in a variable. Never type a token in
- Check the starting state first ("is this room free?") and pick another room if not
- Never edit or delete data I did not create (for example rooms 101 to 103)
- Best fix: our own test environment and database that resets on our schedule

**A flaky test** is a test that sometimes passes and sometimes fails without any code change. What I do:
1. Run it 3 times to confirm it is flaky
2. Find the cause (data clash, reset, timing)
3. Fix the cause: wait for the response or the element, not a fixed sleep. Do not hide it with blind retries
4. If it cannot be fixed now, move it to a "quarantine" group that does not block the release, with an owner and a date
5. Track how many runs are flaky

## 4. The first 3 quality measures I would track

| # | Measure | Why |
| - | ------- | --- |
| 1 | **Bugs found after release**, per release | Shows whether testing catches problems before customers do. Target: going down, and Critical = 0 |
| 2 | **Time to fix Critical and High bugs** (found to fixed) | A double booking costs money every day it stays. Target: Critical within 1 day |
| 3 | **Flaky rate** (share of automated runs that need a re-run to pass) | If people stop trusting the tests, they ignore failures. Target: under 2% |

I would not start with "number of tests" or "code coverage": both are easy to push up without making the product better.

## 5. What I would improve first (from my findings)

1. **Check input on the server**: dates, price and required fields (BUG-02, 07, 08, 11)
2. **Add database rules**: UNIQUE room number, CHECK checkout > checkin, FOREIGN KEYs, and an exclusion rule against overlapping bookings (BUG-05, 09)
3. **Show the API's errors on the website**, for example the 409 "dates not available" (BUG-01)
4. **Return the right status codes**: 401 for a failed login, 400 for bad input (BUG-06, 07)
5. **Keep docs and API in sync**, and add the docs examples to the automated tests (BUG-10)
