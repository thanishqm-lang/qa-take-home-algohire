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
