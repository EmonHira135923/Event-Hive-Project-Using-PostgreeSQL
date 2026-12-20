-- Create Database
create database event_hive;

-- Users Table Create
CREATE TABLE IF NOT EXISTS users (
  id serial PRIMARY KEY,
  name varchar(200) NOT NULL,
  email varchar(100) UNIQUE NOT NULL,
  password varchar(200) NOT NULL,
  role varchar(20) NOT NULL CHECK (
    role = 'attendee'
    OR role = 'organizer'
  ) DEFAULT 'attendee',
  created_at timestamptz NOT NULL DEFAULT current_timestamp,
  updated_at timestamptz NOT NULL DEFAULT current_timestamp
);

-- Event Table Create
CREATE TABLE IF NOT EXISTS events (
  id serial PRIMARY KEY,
  title varchar(200) NOT NULL,
  description text NOT NULL,
  category varchar(150) NOT NULL,
  date timestamptz NOT NULL,
  location varchar(100) NOT NULL,
  total_seats int CHECK (total_seats > 0) NOT NULL,
  available_seats int CHECK (
    available_seats >= 0
    AND available_seats <= total_seats
  ) NOT NULL,
  price numeric(10, 2) CHECK (price >= 0) NOT NULL,
  organizer_id int REFERENCES users (id) NOT NULL,
  created_at timestamptz NOT NULL DEFAULT current_timestamp,
  updated_at timestamptz NOT NULL DEFAULT current_timestamp
);

-- Bookings Table Create
create table if not exists bookings(
  id serial primary key,
  event_id int references events(id) not null,
  attendee_id int references users(id) not null,
  tickets_booked int check(tickets_booked>=1) not null,
  total_price numeric(10,2) check(total_price>=0) not null,
  status varchar(50) not null check(status='confirmed' or status='cancelled') default 'confirmed',
  created_at timestamptz NOT NULL DEFAULT current_timestamp,
  updated_at timestamptz NOT NULL DEFAULT current_timestamp
);

-- insert users
INSERT INTO
  users (id, name, email, password, role)
VALUES
  (
    1,
    'Farah Ahmed',
    'farah@example.com',
    'hashed_password_1',
    'organizer'
  ),
  (
    2,
    'Sami Khan',
    'sami@example.com',
    'hashed_password_2',
    'organizer'
  ),
  (
    3,
    'Nadia Islam',
    'nadia@example.com',
    'hashed_password_3',
    'attendee'
  ),
  (
    4,
    'Arif Rahman',
    'arif@example.com',
    'hashed_password_4',
    'attendee'
  ),
  (
    5,
    'Jui Roy',
    'jui@example.com',
    'hashed_password_5',
    'attendee'
  );


SELECT
  *
FROM
  users;



-- insert data into events
INSERT INTO
  events (
    id,
    title,
    description,
    category,
    date,
    location,
    total_seats,
    available_seats,
    price,
    organizer_id
  )
VALUES
  (
    101,
    'SQL Bootcamp',
    'A practical bootcamp designed to teach SQL fundamentals,
    database design,
    queries,
    and data management using PostgreSQL.',
    'tech',
    '2027-02-12 10:00:00+06',
    'Dhaka',
    12,
    6,
    500.00,
    1
  ),
  (
    102,
    'Acoustic Night',
    'An evening of live acoustic music featuring talented local artists, relaxing performances, and an enjoyable musical atmosphere.',
    'music',
    '2027-02-08 18:00:00+06',
    'Dhaka',
    10,
    5,
    800.00,
    2
  ),
  (
    103,
    'Git Workshop',
    'A hands-on workshop covering Git fundamentals, version control, branching, merging, and collaborative software development.',
    'tech',
    '2027-02-01 09:00:00+06',
    'Online',
    20,
    20,
    0.00,
    1
  ),
  (
    104,
    'SQL Bootcamp',
    'An advanced PostgreSQL training session focused on database querying, joins, aggregation, optimization, and practical SQL skills.',
    'tech',
    '2027-02-20 10:00:00+06',
    'Chattogram',
    6,
    0,
    350.00,
    2
  ),
  (
    105,
    'Design Lab',
    'A creative design workshop where participants explore UI design principles, color theory, typography, and modern user experience techniques.',
    'workshop',
    '2027-02-18 15:00:00+06',
    'Khulna',
    25,
    25,
    350.00,
    1
  ),
  (
    106,
    'Cloud Basics',
    'An introductory session explaining cloud computing concepts, cloud services, deployment models, and the fundamentals of cloud infrastructure.',
    'tech',
    '2027-01-31 14:00:00+06',
    'Online',
    15,
    15,
    250.00,
    2
  ),
  (
    107,
    'Photo Walk',
    'A guided photography walk where participants practice composition, lighting, framing, and creative storytelling through photography.',
    'workshop',
    '2027-02-14 08:00:00+06',
    'Sylhet',
    10,
    5,
    600.00,
    2
  );


-- Retrieved all data
SELECT
  *
FROM
  events;



-- insert into bookings table
INSERT INTO
  bookings (
    id,
    event_id,
    attendee_id,
    tickets_booked,
    total_price,
    status
  )
VALUES
  (1, 101, 3, 2, 1000.00, 'confirmed'),
  (2, 102, 4, 4, 3200.00, 'confirmed'),
  (3, 101, 2, 1, 500.00, 'confirmed'),
  (4, 104, 3, 1, 300.00, 'confirmed'),
  (5, 102, 3, 1, 800.00, 'cancelled'),
  (6, 101, 5, 3, 1500.00, 'confirmed'),
  (7, 104, 4, 2, 600.00, 'confirmed'),
  (8, 102, 1, 1, 800.00, 'confirmed'),
  (9, 104, 5, 1, 350.00, 'confirmed'),
  (10, 106, 4, 2, 500.00, 'cancelled'),
  (11, 104, 3, 2, 700.00, 'confirmed'),
  (12, 101, 4, 2, 1000.00, 'cancelled'),
  (13, 107, 3, 2, 1200.00, 'confirmed'),
  (14, 107, 5, 2, 1200.00, 'confirmed'),
  (15, 107, 1, 1, 600.00, 'confirmed');

-- Retrieved all data
select * from bookings;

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