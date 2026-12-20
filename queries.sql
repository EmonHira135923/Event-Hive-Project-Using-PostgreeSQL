-- Event Hive Management · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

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

-- Query 3 · Available tech events — 3 marks
-- Find events in the tech category that have at least one available seat and start on or 
-- after 1 February 2027 at 09:00 in Dhaka (2027-02-01 09:00:00+06). 
-- Use this fixed cutoff even if you run the query on another day. 
-- Return the event ID, title, available seats, and price. Sort by start time, then event ID, both ascending.

select id as "event_id",title,available_seats,price from events
where category = 'tech' and available_seats>=1 and date >= '2027-02-01 09:00:00+06'
order by date,id asc;

-- Query 4 · Ticket sales and revenue — 6 marks
-- Report only events with more than two confirmed bookings. For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold, and revenue from confirmed bookings. Keep events with the same title separate. Show the highest revenue first. If two events have the same revenue, show the smaller event ID first.
SELECT
  event_id,
  events.title,
  COUNT(*) AS "confirmed_bookings",
  sum(tickets_booked) AS "tickets_sold",
  sum(total_price) AS "revenue"
FROM
  bookings
  inner join events on (bookings.event_id=events.id)
WHERE
  status = 'confirmed'
GROUP BY
  event_id,events.title 
  having(COUNT(*)>2)
order by sum(total_price) desc,event_id asc;