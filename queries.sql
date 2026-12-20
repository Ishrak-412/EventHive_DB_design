--EventHive Database Design 
--Database: PostgreSQL
--Table used : users, events, bookings



---- Query 1 ----
--Booking history 
--INNER JOIN in all three tables, oldest booking first.

SELECT 
  b.id AS booking_id,
  u.name AS attendee_name,
  e.id AS event_id,
  e.title AS event_title,
  b.tickets_booked AS tickets_booked,
  b.total_price AS total_price,
  b.status AS status


FROM bookings AS b
INNER JOIN users AS u ON u.id = b.attendee_id
INNER JOIN events AS e ON e.id = b.event_id
ORDER BY b.id ASC;


---- Query 2 ----
--Events those are never booked. Sort by event ID
--NOT EXISTS keeps a event out whether it confirmed booked or booked but cancelled.

SELECT 
  e.id AS event_id,
  e.title AS title,
  e.category AS category

FROM events AS e 
WHERE NOT EXISTS(
  SELECT 1 
  FROM bookings AS b 
  WHERE b.event_id = e.id
)
ORDER BY e.id ASC;


---- Query 3 ----
-- Tech events which is started on or after 1 February 2027 at 09:00 in Dhaka.
--  Sort by start time, then event ID, both AScending.
 
SELECT 
  e.id AS event_id,
  e.title AS title,
  e.available_seats AS available_seats,
  e.price AS price

FROM events AS e
WHERE e.category = 'tech'
  AND e.available_seats > 0
  AND e.date >= '2027-02-01 09:00:00+06'
ORDER BY e.date ASC, e.id ASC;



---- Query 4 ----
-- Events those are booked more than twice, with confirmed booking, tickets sold AND total revenue.
-- WHERE removed the cancelled booking before grouping
-- HAVING keeps only those booking which are booked more than twice


SELECT
  e.id AS event_id,
  e.title AS title,
  COUNT(e.id) AS confirmed_bookings,
  SUM(b.tickets_booked) AS tickets_sold,
  SUM(b.total_price) AS revenue

FROM events AS e
INNER JOIN bookings AS b ON e.id = b.event_id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(e.id) > 2
ORDER BY revenue DESC, e.id ASC;