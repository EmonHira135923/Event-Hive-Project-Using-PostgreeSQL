# EventHive – Event Management Database

## Project Overview

EventHive is a PostgreSQL-based event management database where users can organize events, attendees can book tickets, and booking history and revenue can be managed.

## Database Information

| Item | Details |
|---|---|
| Database system | PostgreSQL |
| Database name | `event_hive` |
| Tables | `users`, `events`, `bookings` |

| Table | Purpose |
|---|---|
| `users` | Stores user details, including names, email addresses, passwords, and roles. |
| `events` | Stores event information, including its organizer, schedule, location, capacity, and ticket price. |
| `bookings` | Records which users booked which events, the number of tickets, booking total, and status. |

### `users`

| Column | Data type | Constraints |
|---|---|---|
| `id` | `serial` | Primary key |
| `name` | `varchar(200)` | Not null |
| `email` | `varchar(100)` | Unique, not null |
| `password` | `varchar(200)` | Not null |
| `role` | `varchar(20)` | Not null; check: `role = 'attendee' OR role = 'organizer'`; default: `'attendee'` |
| `created_at` | `timestamptz` | Not null; default: `current_timestamp` |
| `updated_at` | `timestamptz` | Not null; default: `current_timestamp` |

### `events`

| Column | Data type | Constraints |
|---|---|---|
| `id` | `serial` | Primary key |
| `title` | `varchar(200)` | Not null |
| `description` | `text` | Not null |
| `category` | `varchar(150)` | Not null |
| `date` | `timestamptz` | Not null |
| `location` | `varchar(100)` | Not null |
| `total_seats` | `int` | Check: `total_seats > 0`; not null |
| `available_seats` | `int` | Check: `available_seats >= 0 AND available_seats <= total_seats`; not null |
| `price` | `numeric(10, 2)` | Check: `price >= 0`; not null |
| `organizer_id` | `int` | Foreign key references `users(id)`; not null |
| `created_at` | `timestamptz` | Not null; default: `current_timestamp` |
| `updated_at` | `timestamptz` | Not null; default: `current_timestamp` |

### `bookings`

| Column | Data type | Constraints |
|---|---|---|
| `id` | `serial` | Primary key |
| `event_id` | `int` | Foreign key references `events(id)`; not null |
| `attendee_id` | `int` | Foreign key references `users(id)`; not null |
| `tickets_booked` | `int` | Check: `tickets_booked >= 1`; not null |
| `total_price` | `numeric(10, 2)` | Check: `total_price >= 0`; not null |
| `status` | `varchar(50)` | Check: `status = 'confirmed' OR status = 'cancelled'`; not null; default: `'confirmed'` |
| `created_at` | `timestamptz` | Not null; default: `current_timestamp` |
| `updated_at` | `timestamptz` | Not null; default: `current_timestamp` |

## Database Relationships

| Relationship | Cardinality | Description |
|---|---|---|
| Users → Events (organizer) | One-to-Many | One organizer can organize multiple events; each event has one organizer. |
| Users → Bookings | One-to-Many | One user can make multiple bookings; each booking belongs to one user. |
| Events → Bookings | One-to-Many | One event can have multiple bookings; each booking is for one event. |
| Users ↔ Events through Bookings | Many-to-Many | A user can book multiple events, and an event can be booked by multiple users. The `bookings` table connects them. |

**ERD:** [View the EventHive database ERD](https://drawsql.app/teams/emon-hossain-hira/diagrams/eventhive-database-erd)

## SQL Queries and Expected Results

The expected result tables below use the assignment's sample data.

### Query 1: Booking History

Returns every booking with the attendee's name and event title, including cancelled bookings, sorted by booking ID.

**Required SQL concepts:** `INNER JOIN`, `ORDER BY`

```sql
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
```

**Expected Result**

| booking_id | attendee_name | event_id | event_title | tickets_booked | total_price | status |
|---:|---|---:|---|---:|---:|---|
| 1 | Nadia Islam | 101 | SQL Bootcamp | 2 | 1000.00 | confirmed |
| 2 | Arif Rahman | 102 | Acoustic Night | 4 | 3200.00 | confirmed |
| 3 | Sami Khan | 101 | SQL Bootcamp | 1 | 500.00 | confirmed |
| 4 | Nadia Islam | 104 | SQL Bootcamp | 1 | 300.00 | confirmed |
| 5 | Nadia Islam | 102 | Acoustic Night | 1 | 800.00 | cancelled |
| 6 | Jui Roy | 101 | SQL Bootcamp | 3 | 1500.00 | confirmed |
| 7 | Arif Rahman | 104 | SQL Bootcamp | 2 | 600.00 | confirmed |
| 8 | Farah Ahmed | 102 | Acoustic Night | 1 | 800.00 | confirmed |
| 9 | Jui Roy | 104 | SQL Bootcamp | 1 | 350.00 | confirmed |
| 10 | Arif Rahman | 106 | Cloud Basics | 2 | 500.00 | cancelled |
| 11 | Nadia Islam | 104 | SQL Bootcamp | 2 | 700.00 | confirmed |
| 12 | Arif Rahman | 101 | SQL Bootcamp | 2 | 1000.00 | cancelled |
| 13 | Nadia Islam | 107 | Photo Walk | 2 | 1200.00 | confirmed |
| 14 | Jui Roy | 107 | Photo Walk | 2 | 1200.00 | confirmed |
| 15 | Farah Ahmed | 107 | Photo Walk | 1 | 600.00 | confirmed |

### Query 2: Events with No Booking History

Returns events that have no booking records. Cancelled bookings still count as booking history.

**Required SQL concepts:** `NOT EXISTS`

```sql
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
```

**Expected Result**

| event_id | title | category |
|---:|---|---|
| 103 | Git Workshop | tech |
| 105 | Design Lab | workshop |

### Query 3: Available Tech Events

Returns tech events with available seats that start on or after February 1, 2027 at 09:00 in Dhaka, sorted by start time and event ID.

**Required SQL concepts:** `WHERE`, `AND`, `ORDER BY`

```sql
select id as "event_id",title,available_seats,price from events
where category = 'tech' and available_seats>=1 and date >= '2027-02-01 09:00:00+06'
order by date,id asc;
```

**Expected Result**

| event_id | title | available_seats | price |
|---:|---|---:|---:|
| 103 | Git Workshop | 20 | 0.00 |
| 101 | SQL Bootcamp | 6 | 500.00 |

### Query 4: Ticket Sales and Revenue

Returns events with more than two confirmed bookings, including the number of confirmed bookings, tickets sold, and revenue. Results are ordered by revenue descending, then event ID ascending.

**Required SQL concepts:** `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, `SUM`

```sql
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
```

**Expected Result**

| event_id | title | confirmed_bookings | tickets_sold | revenue |
|---:|---|---:|---:|---:|
| 101 | SQL Bootcamp | 3 | 6 | 3000.00 |
| 107 | Photo Walk | 3 | 5 | 3000.00 |
| 104 | SQL Bootcamp | 4 | 6 | 1950.00 |

## Viva Video

[View the Viva Video](https://drive.google.com/drive/folders/1dtxGnfWA5hask02RN2tQ8FD3EIP8sSGy?usp=drive_link)

## Technologies Used

- PostgreSQL
- SQL
- DrawSQL

## Project Structure

```text
.
├── README.md
└── queries.sql
```

## Author

[Emon Hira](https://github.com/EmonHira135923)
