-- Part 5 - SQL data verification
-- Ran on dbfiddle.uk, PostgreSQL 19. "Today" = 2026-03-01.
-- Tables and data are in setup.sql
-- 1 = required queries, 2 = data audit

------------------------------------------------------------
-- 1. Required queries
------------------------------------------------------------

-- Q1: each room with no. of confirmed bookings and total value (0 if no bookings)
-- used LEFT JOIN so rooms with no bookings still show up
-- status check is in ON, not WHERE, otherwise those rooms get removed again
-- used LOWER() because booking 8 has 'Confirmed' with capital C
SELECT r.id, r.room_number, r.room_type,
       COUNT(b.id) AS confirmed_bookings,
       COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
       ON b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- result:
-- id | room_number | room_type | confirmed_bookings | total_booked_value
-- 1  | 101         | Single    | 2                  | 17500
-- 2  | 102         | Double    | 3                  | 28000
-- 3  | 103         | Twin      | 1                  | 3800
-- 4  | 201         | Family    | 2                  | 40500
-- 5  | 202         | Suite     | 0                  | 0
-- 6  | 101         | Double    | 1                  | 4000
-- 7  | 203         | Single    | 0                  | 0
-- screenshot: evidence/screenshots/sql-q1-rooms-confirmed-bookings.png
-- note: room number 101 is there 2 times (id 1 and id 6) - added to audit


-- Q2: guests who have more than one booking
-- HAVING is used because the filter is on the count, after grouping
SELECT g.id, g.firstname, g.lastname,
       COUNT(b.id) AS bookings
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;

-- result:
-- id | firstname | lastname | bookings
-- 1  | Rahul     | Verma    | 2
-- 2  | Meera     | Nair     | 2
-- 6  | Daniel    | Joseph   | 2
-- screenshot: evidence/screenshots/sql-q2-guests-multiple-bookings.png
-- note: guest 1 and guest 4 look like the same person (Rahul Verma, same phone,
-- email only differs in capital R). So he actually has 3 bookings - added to audit


-- Q3: rooms free for all nights from 12 Mar to 14 Mar morning
-- checkout day is free (guest leaves in the morning), so checkout on 12th is ok
-- cancelled bookings dont block the room
-- overlap rule: booking starts before 14th AND ends after 12th
SELECT r.id, r.room_number, r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) <> 'cancelled'
      AND b.checkin  < '2026-03-14'
      AND b.checkout > '2026-03-12'
)
ORDER BY r.id;

-- result:
-- id | room_number | room_type
-- 2  | 102         | Double
-- 3  | 103         | Twin     (its booking 9 for these dates is cancelled)
-- 4  | 201         | Family
-- 5  | 202         | Suite
-- 7  | 203         | Single
-- screenshot: evidence/screenshots/sql-q3-free-rooms-12-14-mar.png
-- not free: both rooms "101" (id 1 has bookings 1 and 2, id 6 has booking 11)
-- note: 202 has no price (NULL) and 203 has price 0, so they show as free but cant be sold right - added to audit


-- Q4: nights booked per room in March 2026
-- only confirmed bookings (LOWER for the 'Confirmed' one)
-- bookings are cut to March: start at 1 Mar at the earliest, end at 1 Apr at the latest
-- date minus date = number of nights
-- GREATEST(0, ...) so the broken booking (checkout before checkin) doesnt give minus nights
-- CASE WHEN b.id IS NOT NULL: rooms with no booking must give 0.
-- (first try gave 31 for them, because LEAST/GREATEST in postgres skip NULL)
SELECT r.id, r.room_number, r.room_type,
       COALESCE(SUM(
           CASE WHEN b.id IS NOT NULL THEN
               GREATEST(0, LEAST(b.checkout, DATE '2026-04-01')
                         - GREATEST(b.checkin, DATE '2026-03-01'))
           END
       ), 0) AS nights_in_march
FROM rooms r
LEFT JOIN bookings b
       ON b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkin  < DATE '2026-04-01'
      AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- result:
-- id | room_number | room_type | nights_in_march
-- 1  | 101         | Single    | 7   (booking 1: 10-14 = 4, booking 2: 12-15 = 3 -> these 2 overlap!)
-- 2  | 102         | Double    | 3   (booking 7: 18-21. booking 3 has checkout before checkin -> 0)
-- 3  | 103         | Twin      | 0   (booking 4 is 0 nights, booking 9 cancelled)
-- 4  | 201         | Family    | 3   (booking 8: 25-28)
-- 5  | 202         | Suite     | 0
-- 6  | 101         | Double    | 1   (booking 11: 12-13)
-- 7  | 203         | Single    | 0
-- screenshot: evidence/screenshots/sql-q4-nights-in-march.png
-- first wrong try (31 nights for empty rooms): evidence/screenshots/sql-q4-first-try-wrong-31.png


------------------------------------------------------------
-- 2. Data audit
-- each check: query, result, what app bug could cause it, what db rule would stop it
-- all 18 run in one go: evidence/screenshots/sql-audit-all-18-results.png
------------------------------------------------------------

-- A1: same room number used for 2 rooms
SELECT room_number, COUNT(*) AS rooms, STRING_AGG(id::text, ', ') AS room_ids
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;
-- result:
-- room_number | rooms | room_ids
-- 101         | 2     | 1, 6
-- possible cause: admin lets you save a room number that already exists (same bug I saw on the site in session 2)
-- would be stopped by: UNIQUE (room_number)


-- A2: rooms with no price or price 0
SELECT id, room_number, room_type, price_per_night
FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0;
-- result:
-- id | room_number | room_type | price_per_night
-- 5  | 202         | Suite     | NULL
-- 7  | 203         | Single    | 0
-- possible cause: price field not required / no minimum check when creating a room
-- would be stopped by: price_per_night INT NOT NULL CHECK (price_per_night > 0)


-- A3: same guest saved twice (email same if we ignore capital letters)
SELECT LOWER(email) AS email, COUNT(*) AS guests, STRING_AGG(id::text, ', ') AS guest_ids
FROM guests
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;
-- result:
-- email                   | guests | guest_ids
-- rahul.verma@example.com | 2      | 1, 4
-- possible cause: email compared case-sensitive, so 'Rahul.Verma@' is treated as a new guest
-- would be stopped by: CREATE UNIQUE INDEX ON guests (LOWER(email))


-- A4: wrong email format or no phone
SELECT id, firstname, lastname, email, phone
FROM guests
WHERE email NOT LIKE '%_@_%._%' OR phone IS NULL;
-- result:
-- id | firstname | lastname | email                  | phone
-- 3  | Arjun     | Mehta    | arjun.mehta@example.com | NULL
-- 5  | Fatima    | Khan     | fatima.khanexample.com  | 9800000005
-- possible cause: email format not checked on the server, phone not required
-- would be stopped by: CHECK (email ~ '^[^@ ]+@[^@ ]+\.[^@ ]+$') and phone TEXT NOT NULL


-- A5: checkout before or same as checkin
SELECT id, room_id, checkin, checkout, checkout - checkin AS nights
FROM bookings
WHERE checkout <= checkin;
-- result:
-- id | room_id | checkin    | checkout   | nights
-- 3  | 2       | 2026-03-05 | 2026-03-03 | -2
-- 4  | 3       | 2026-03-20 | 2026-03-20 | 0
-- possible cause: no date check - checkout before checkin and 0 nights accepted (same as past/0-night bug on the site)
-- would be stopped by: CHECK (checkout > checkin)


-- A6: booking for a room or guest that doesnt exist
SELECT b.id, b.room_id, b.guest_id,
       CASE WHEN r.id IS NULL THEN 'room not found' ELSE 'guest not found' END AS problem
FROM bookings b
LEFT JOIN rooms r  ON r.id = b.room_id
LEFT JOIN guests g ON g.id = b.guest_id
WHERE r.id IS NULL OR g.id IS NULL;
-- result:
-- id | room_id | guest_id | problem
-- 6  | 9       | 7        | room not found
-- 7  | 2       | 42       | guest not found
-- possible cause: ids from the request saved without checking they exist (or room deleted without its bookings)
-- would be stopped by: FOREIGN KEY (room_id) REFERENCES rooms(id), FOREIGN KEY (guest_id) REFERENCES guests(id)


-- A7: status values (should be only lowercase confirmed / cancelled)
SELECT status, COUNT(*) AS bookings
FROM bookings
GROUP BY status
ORDER BY status;
-- result:
-- status    | bookings
-- Confirmed | 1
-- cancelled | 1
-- confirmed | 9
-- possible cause: status is free text, some code path writes 'Confirmed' - any report using status = 'confirmed' misses booking 8
-- would be stopped by: CHECK (status IN ('confirmed', 'cancelled'))


-- A8: double booking - same room, dates overlap, both not cancelled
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
-- result:
-- booking_a | booking_b | room_id | a_checkin  | a_checkout | b_checkin  | b_checkout
-- 1         | 2         | 1       | 2026-03-10 | 2026-03-14 | 2026-03-12 | 2026-03-15
-- possible cause: availability check missing or not safe when 2 bookings come at the same time (race condition)
-- would be stopped by: EXCLUDE USING gist (room_id WITH =, daterange(checkin, checkout) WITH &&) WHERE (status <> 'cancelled')  -- needs btree_gist


-- A9: totalprice not equal to price per night x nights
SELECT b.id, b.room_id, r.price_per_night, b.checkout - b.checkin AS nights,
       r.price_per_night * (b.checkout - b.checkin) AS expected_total, b.totalprice
FROM bookings b
JOIN rooms r ON r.id = b.room_id
WHERE b.checkout > b.checkin
  AND b.totalprice <> r.price_per_night * (b.checkout - b.checkin);
-- result:
-- id | room_id | price_per_night | nights | expected_total | totalprice
-- 8  | 4       | 6500            | 3      | 19500          | 21000
-- possible cause: total sent by the client and saved as it is, not calculated on the server
-- would be stopped by: calculate total on the server (or trigger); a plain CHECK cant read the rooms table


-- A10: booking made after the checkin date already passed
SELECT id, checkin, created_at
FROM bookings
WHERE checkin < CAST(created_at AS DATE);
-- result:
-- id | checkin    | created_at
-- 5  | 2026-02-10 | 2026-02-20 12:00
-- possible cause: no check that checkin is not in the past when booking
-- would be stopped by: CHECK (checkin >= CAST(created_at AS DATE))


-- A11: same payment taken twice
SELECT booking_id, amount, paid_at, COUNT(*) AS payments, STRING_AGG(id::text, ', ') AS payment_ids
FROM payments
WHERE status = 'captured'
GROUP BY booking_id, amount, paid_at
HAVING COUNT(*) > 1;
-- result:
-- booking_id | amount | paid_at          | payments | payment_ids
-- 2          | 7500   | 2026-02-03 11:31 | 2        | 2, 3
-- possible cause: payment request sent twice (double click / retry) and charged twice - no idempotency
-- would be stopped by: CREATE UNIQUE INDEX ON payments (booking_id) WHERE kind = 'charge' AND status = 'captured'


-- A12: payment amount different from booking total
SELECT p.id AS payment_id, p.booking_id, p.amount, b.totalprice
FROM payments p
JOIN bookings b ON b.id = p.booking_id
WHERE p.status = 'captured'
  AND p.amount <> b.totalprice;
-- result:
-- payment_id | booking_id | amount | totalprice
-- 5          | 8          | 25000  | 21000
-- possible cause: amount to charge not taken from the booking - guest overcharged by 4000
-- would be stopped by: trigger that compares amount with bookings.totalprice


-- A13: payment for a booking that doesnt exist
SELECT p.id AS payment_id, p.booking_id, p.amount
FROM payments p
LEFT JOIN bookings b ON b.id = p.booking_id
WHERE b.id IS NULL;
-- result:
-- payment_id | booking_id | amount
-- 7          | 15         | 4000
-- possible cause: payment saved for a booking id that doesnt exist (or booking deleted after payment)
-- would be stopped by: FOREIGN KEY (booking_id) REFERENCES bookings(id)


-- A14: paid before the booking was made
SELECT p.id AS payment_id, p.booking_id, p.paid_at, b.created_at AS booking_created
FROM payments p
JOIN bookings b ON b.id = p.booking_id
WHERE p.paid_at < b.created_at;
-- result:
-- payment_id | booking_id | paid_at          | booking_created
-- 9          | 6          | 2026-02-15 08:40 | 2026-02-15 08:45
-- possible cause: clocks not in sync, or booking created_at overwritten later
-- would be stopped by: use DEFAULT now() from one db clock + trigger paid_at >= booking created_at


-- A15: depositpaid = true but no successful payment
SELECT b.id, b.depositpaid, b.status
FROM bookings b
WHERE b.depositpaid = TRUE
  AND NOT EXISTS (SELECT 1 FROM payments p
                  WHERE p.booking_id = b.id AND p.status = 'captured');
-- result:
-- id | depositpaid | status
-- 7  | true        | confirmed
-- 11 | true        | confirmed   (its payment 8 failed)
-- possible cause: depositpaid set to true before the payment result comes back
-- would be stopped by: dont store depositpaid, work it out from payments (or set it only from the payment callback)


-- A16: cancelled booking but money still taken (no refund)
SELECT b.id AS booking_id, b.status, p.id AS payment_id, p.amount
FROM bookings b
JOIN payments p ON p.booking_id = b.id
WHERE LOWER(b.status) = 'cancelled'
  AND p.status = 'captured';
-- result:
-- booking_id | status    | payment_id | amount
-- 9          | cancelled | 6          | 7600
-- possible cause: cancelling a booking doesnt trigger a refund
-- would be stopped by: trigger on cancel that needs a refund row (kind = 'refund'), or app does refund + cancel together


-- A17: booking made before the guest account existed
SELECT b.id AS booking_id, b.guest_id, g.created_at AS guest_created, b.created_at AS booking_created
FROM bookings b
JOIN guests g ON g.id = b.guest_id
WHERE CAST(b.created_at AS DATE) < g.created_at;
-- result:
-- booking_id | guest_id | guest_created | booking_created
-- 9          | 8        | 2026-02-25    | 2026-02-22 07:40
-- possible cause: guest row created again / created_at overwritten later, so history looks wrong
-- would be stopped by: trigger: booking created_at >= guest created_at; created_at should never be updated


-- A18: messages from unknown guest or sent before the guest existed
SELECT m.id AS message_id, m.guest_id, m.subject, m.created_at, g.created_at AS guest_created
FROM messages m
LEFT JOIN guests g ON g.id = m.guest_id
WHERE g.id IS NULL OR CAST(m.created_at AS DATE) < g.created_at;
-- result:
-- message_id | guest_id | subject        | created_at       | guest_created
-- 3          | 99       | Refund request | 2026-02-23 18:30 | NULL
-- 4          | 8        | Cancellation   | 2026-02-22 07:45 | 2026-02-25
-- possible cause: guest id not checked when saving a message, same created_at issue as A17
-- would be stopped by: FOREIGN KEY (guest_id) REFERENCES guests(id) + same trigger as A17


------------------------------------------------------------
-- 3. From data to API
-- can I create the same bad data through restful-booker? (Postman, 5 Dec 2026)
------------------------------------------------------------

-- 1) checkout before checkin (audit A5, booking 3)
-- POST https://restful-booker.herokuapp.com/booking
-- body: {"firstname":"Date","lastname":"Test","totalprice":8000,"depositpaid":false,
--        "bookingdates":{"checkin":"2026-03-05","checkout":"2026-03-03"},"additionalneeds":"none"}
-- response: 200 OK, bookingid 4028, dates saved as sent (-2 nights)
-- -> yes, the API lets it in. no date check. expected 400.
-- screenshot: evidence/screenshots/api-sql-checkout-before-checkin-accepted.png

-- 2) wrong / negative total price (audit A9, booking 8)
-- POST https://restful-booker.herokuapp.com/booking
-- body: {"firstname":"Price","lastname":"Test","totalprice":-500,"depositpaid":true,
--        "bookingdates":{"checkin":"2026-03-25","checkout":"2026-03-28"},"additionalneeds":"none"}
-- response: 200 OK, bookingid 242, totalprice -500 saved
-- -> yes. the API saves whatever total the client sends, even negative. it has no rooms or
--    price per night, so it cant check the total. expected 400 / total worked out on server.
-- screenshot: evidence/screenshots/api-sql-negative-price-accepted.png
