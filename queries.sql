-- 1st Query ==> Query 1 · Booking history — 5 marks
-- Return the booking ID, attendee’s name, event ID, event title, ticket quantity, original booking total, and status for every booking. 
-- Include cancelled bookings and order by booking ID from lowest to highest.

SELECT
  bookings.id as "booking_id",
  users.name AS "attendee_name",
  event_id,
  events.title AS "event_title",
  tickets_booked,
  total_price,
  status
FROM
  bookings
  INNER JOIN users ON (bookings.attendee_id = users.id)
  INNER JOIN events ON (bookings.event_id = events.id)
  order by bookings.id asc;

-- Query 2 · Events with no booking history — 4 marks
-- Find events that have never received a booking. An event with only cancelled bookings still has booking history. 
-- Return the event ID, title, and category in ascending event ID order.
SELECT
  events.id AS "event_id",
  title,
  category
FROM
  events
WHERE not exists(
  select 1
  from bookings
  where events.id = bookings.event_id)
ORDER BY
  events.id ASC;