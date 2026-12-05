-- Part 5 - SQL data verification
-- Ran on dbfiddle.uk, PostgreSQL 19. "Today" = 2026-03-01.
-- Tables and data are in setup.sql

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
