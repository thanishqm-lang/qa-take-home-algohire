# Automation (bonus)

Three of the test cases from `test-cases/test-cases.xlsx`, automated with Playwright (JavaScript).
I picked the ones marked "Automate first? YES" that are quick and stable.

| Test | ID in spreadsheet | What it checks |
|------|-------------------|----------------|
| `tests/booking.spec.js` | F-01 | A free room can be booked. The confirmation shows the dates I asked for. |
| `tests/booking.spec.js` | N-01 | Empty form: the validation errors appear and no booking is confirmed. |
| `tests/admin-access.spec.js` | NF-03 | `/admin/rooms` without login goes to the login form, no admin data shown. |

## Run it

Needs Node.js 18 or newer.

```
cd automation
npm install
npx playwright install chromium
npm test
```

On failure a screenshot and trace are saved in `test-results/`. The HTML report is in `playwright-report/`.

## Notes

- No logins or passwords are used or stored. The tests only use the public pages. If one is added later it should be read from an environment variable (`process.env`), never written in a file.
- The site is shared, so other people's bookings can be there. F-01 picks a random night 200 to 500 days ahead, so it does not depend on a fixed date being free.
- F-01 creates one real booking on the demo site each time it runs. I cannot clean it up because deleting needs the admin login.
- Locators use field names, ids and button names (`input[name="firstname"]`, `#doReservation`, `getByRole`), not positions on the page.
- `BASE_URL` can be set to point at another copy of the site.
- Config has `retries: 1` because the demo site is sometimes slow. A test that passes only on retry still shows as "flaky" in the report.
