# Bug report – Room 101 is booked twice for the same nights

| | |
|---|---|
| **Type** | Data problem |
| **Environment** | Part 5 sample database · PostgreSQL 19 on dbfiddle.uk · "now" = 2026-03-01 |
| **Severity** | **Critical** – two guests will arrive for one room |
| **Priority** | **High** – the stays start on 10 and 12 March, only 9–11 days away |
| **Found by** | Data audit check A8 (`sql/queries.sql`) |

## Steps to reproduce

1. Run `sql/setup.sql` on dbfiddle (PostgreSQL)
2. Run this query (finds 2 bookings for the same room whose dates overlap, ignoring cancelled ones):

```sql
SELECT a.id AS booking_a, b.id AS booking_b, a.room_id,
       a.checkin AS a_checkin, a.checkout AS a_checkout,
       b.checkin AS b_checkin, b.checkout AS b_checkout
FROM bookings a
JOIN bookings b
  ON a.room_id = b.room_id
 AND a.id < b.id
 AND a.checkin < b.checkout
 AND a.checkout > b.checkin
WHERE LOWER(a.status) <> 'cancelled'
  AND LOWER(b.status) <> 'cancelled';
```

## Actual result

```
booking_a | booking_b | room_id | a_checkin  | a_checkout | b_checkin  | b_checkout
1         | 2         | 1       | 2026-03-10 | 2026-03-14 | 2026-03-12 | 2026-03-15
```

- Booking 1 – Rahul Verma, room 101, 10–14 Mar, confirmed, paid 10000
- Booking 2 – Meera Nair, room 101, 12–15 Mar, confirmed, paid 7500 (and charged **twice**, payments 2 and 3)
- The nights of **12 and 13 March are sold to both guests.**

## Expected result

One room can have only one booking per night. The second booking should have been refused with "these dates are not available".

Where this comes from: it is the basic rule of a booking system, and the website itself follows it – when I tried to book taken dates, the API returned **409 Conflict** (Session 3). It is also risk #1 in my product brief.

## Impact

On 12 March two guests arrive for one room. One has to be turned away or moved, refunded, and will likely leave a bad review. Booking 2 was also charged twice, so that guest is owed money already.

## Possible cause

The availability check is missing on some path (admin, import or a direct API call), or two bookings were saved at the same time and both passed the check (race condition).

## Suggested fix

- Re-check availability inside the same transaction that saves the booking
- Add a database rule so it can never happen again:

```sql
CREATE EXTENSION IF NOT EXISTS btree_gist;
ALTER TABLE bookings ADD CONSTRAINT no_double_booking
  EXCLUDE USING gist (room_id WITH =, daterange(checkin, checkout) WITH &&)
  WHERE (status <> 'cancelled');
```

  (fix bookings 1 and 2 first – the ALTER fails while overlapping rows exist)

- Contact both guests now, and refund the duplicate payment on booking 2.

## Evidence

Query output: `evidence/screenshots/sql-audit-all-18-results.png` (check A8) · full query in `sql/queries.sql`
