-- QA Take-Home Assessment – Part 5 (SQL)
-- Database: PostgreSQL on dbfiddle.uk, "today" = 2026-03-01
-- Each query has a comment above it saying what it answers.
-- Setup (tables + data): sql/setup.sql

-- =====================================================================
-- 1. REQUIRED QUERIES
-- =====================================================================

-- Q1: Every room with its number of confirmed bookings and total booked value, 0 for rooms with none.
--     LEFT JOIN keeps rooms without bookings; the status filter sits in ON (not WHERE) so they are not dropped;
--     LOWER() also counts booking 8, whose status is stored as 'Confirmed'.
SELECT r.id, r.room_number, r.room_type,
       COUNT(b.id) AS confirmed_bookings,
       COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
       ON b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;
-- Output:
--  id | room_number | room_type | confirmed_bookings | total_booked_value
--   1 | 101         | Single    | 2                  | 17500
--   2 | 102         | Double    | 3                  | 28000
--   3 | 103         | Twin      | 1                  | 3800
--   4 | 201         | Family    | 2                  | 40500
--   5 | 202         | Suite     | 0                  | 0
--   6 | 101         | Double    | 1                  | 4000
--   7 | 203         | Single    | 0                  | 0
-- Evidence: evidence/screenshots/sql-q1-rooms-confirmed-bookings.png

-- Q2: Guests with more than one booking (GROUP BY + HAVING).
--     Counts every booking row per guest id, whatever its status. Note: guests 1 and 4 are the same person
--     (Rahul Verma, same phone, email differs only by case) – see the audit – so this person really has 3 bookings.
SELECT g.id, g.firstname, g.lastname,
       COUNT(b.id) AS bookings
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;
-- Output:
--  id | firstname | lastname | bookings
--   1 | Rahul     | Verma    | 2
--   2 | Meera     | Nair     | 2
--   6 | Daniel    | Joseph   | 2
-- Evidence: evidence/screenshots/sql-q2-guests-multiple-bookings.png
