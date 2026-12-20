# 🐝 EventHive – Event Management Database

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=databricks&logoColor=white)
![DrawSQL](https://img.shields.io/badge/ERD-DrawSQL-orange?style=for-the-badge)

EventHive is a PostgreSQL database for managing events. Organizers publish events, attendees book tickets, and the system keeps track of booking history, seat availability, and revenue.

## 📑 Table of Contents

- [Features](#-features)
- [Database Overview](#-database-overview)
- [Entity Relationship Diagram](#-entity-relationship-diagram)
- [Table Schemas](#-table-schemas)
- [Reference DDL](#-reference-ddl)
- [Getting Started](#-getting-started)
- [SQL Queries and Expected Results](#-sql-queries-and-expected-results)
- [Project Structure](#-project-structure)
- [Viva Video](#-viva-video)
- [Technologies Used](#-technologies-used)
- [Author](#-author)

## ✨ Features

- Two user roles: **attendee** and **organizer**
- Events with schedule, location, category, capacity, and ticket price
- Bookings with ticket count, total price, and `confirmed` / `cancelled` status
- Data integrity enforced through `CHECK`, `UNIQUE`, `NOT NULL`, and foreign key constraints
- Reporting queries for booking history, unbooked events, upcoming tech events, and revenue

## 🗄️ Database Overview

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

### Relationships

| Relationship | Cardinality | Description |
|---|---|---|
| Users → Events (organizer) | One-to-Many | One organizer can organize multiple events; each event has one organizer. |
| Users → Bookings | One-to-Many | One user can make multiple bookings; each booking belongs to one user. |
| Events → Bookings | One-to-Many | One event can have multiple bookings; each booking is for one event. |
| Users ↔ Events (via Bookings) | Many-to-Many | A user can book many events, and an event can be booked by many users. The `bookings` table is the junction table. |

## 🧩 Entity Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ EVENTS : organizes
    USERS ||--o{ BOOKINGS : makes
    EVENTS ||--o{ BOOKINGS : receives

    USERS {
        serial id PK
        varchar name
        varchar email UK
        varchar password
        varchar role
        timestamptz created_at
        timestamptz updated_at
    }
    EVENTS {
        serial id PK
        varchar title
        text description
        varchar category
        timestamptz date
        varchar location
        int total_seats
        int available_seats
        numeric price
        int organizer_id FK
        timestamptz created_at
        timestamptz updated_at
    }
    BOOKINGS {
        serial id PK
        int event_id FK
        int attendee_id FK
        int tickets_booked
        numeric total_price
        varchar status
        timestamptz created_at
        timestamptz updated_at
    }
```

🔗 **Interactive ERD:** [View the EventHive database ERD on DrawSQL](https://drawsql.app/teams/emon-hossain-hira/diagrams/eventhive-database-erd)

## 📋 Table Schemas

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

## 🛠️ Reference DDL

A schema reconstructed from the tables above, useful if you want to recreate the database from scratch.

```sql
CREATE TABLE users (
  id         SERIAL PRIMARY KEY,
  name       VARCHAR(200) NOT NULL,
  email      VARCHAR(100) UNIQUE NOT NULL,
  password   VARCHAR(200) NOT NULL,
  role       VARCHAR(20) NOT NULL DEFAULT 'attendee'
             CHECK (role = 'attendee' OR role = 'organizer'),
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE events (
  id              SERIAL PRIMARY KEY,
  title           VARCHAR(200) NOT NULL,
  description     TEXT NOT NULL,
  category        VARCHAR(150) NOT NULL,
  date            TIMESTAMPTZ NOT NULL,
  location        VARCHAR(100) NOT NULL,
  total_seats     INT NOT NULL CHECK (total_seats > 0),
  available_seats INT NOT NULL
                  CHECK (available_seats >= 0 AND available_seats <= total_seats),
  price           NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
  organizer_id    INT NOT NULL REFERENCES users(id),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE bookings (
  id             SERIAL PRIMARY KEY,
  event_id       INT NOT NULL REFERENCES events(id),
  attendee_id    INT NOT NULL REFERENCES users(id),
  tickets_booked INT NOT NULL CHECK (tickets_booked >= 1),
  total_price    NUMERIC(10, 2) NOT NULL CHECK (total_price >= 0),
  status         VARCHAR(50) NOT NULL DEFAULT 'confirmed'
                 CHECK (status = 'confirmed' OR status = 'cancelled'),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

> 🔒 **Note:** the `password` column should store a **hashed** password (for example bcrypt or argon2), never plain text.

## 🚀 Getting Started

### Prerequisites

- [PostgreSQL](https://www.postgresql.org/download/) 13 or newer
- `psql` command-line client (or a GUI such as pgAdmin / DBeaver)

### Run the project

```bash
# 1. Clone the repository
git clone https://github.com/EmonHira135923/Event-Hive-Project-Using-PostgreeSQL.git
cd Event-Hive-Project-Using-PostgreeSQL

# 2. Create the database
createdb event_hive

# 3. Create the tables (see "Reference DDL") and load your sample data

# 4. Run the queries
psql -d event_hive -f queries.sql
```

The expected results below assume the assignment's sample data has been loaded.

## 🔍 SQL Queries and Expected Results

| # | Query | SQL concepts |
|---|---|---|
| 1 | [Booking History](#query-1-booking-history) | `INNER JOIN`, `ORDER BY` |
| 2 | [Events with No Booking History](#query-2-events-with-no-booking-history) | `NOT EXISTS` |
| 3 | [Available Tech Events](#query-3-available-tech-events) | `WHERE`, `AND`, `ORDER BY` |
| 4 | [Ticket Sales and Revenue](#query-4-ticket-sales-and-revenue) | `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, `SUM` |

### Query 1: Booking History

Returns every booking with the attendee's name and event title, including cancelled bookings, sorted by booking ID.

```sql
SELECT
  bookings.id    AS "booking_id",
  users.name     AS "attendee_name",
  event_id,
  events.title   AS "event_title",
  tickets_booked,
  total_price,
  status
FROM bookings
  INNER JOIN users  ON bookings.attendee_id = users.id
  INNER JOIN events ON bookings.event_id    = events.id
ORDER BY bookings.id ASC;
```

<details>
<summary><b>Expected result</b> (15 rows)</summary>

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

</details>

### Query 2: Events with No Booking History

Returns events that have no booking records. Cancelled bookings still count as booking history.

```sql
SELECT
  events.id AS "event_id",
  title,
  category
FROM events
WHERE NOT EXISTS (
  SELECT 1
  FROM bookings
  WHERE events.id = bookings.event_id
)
ORDER BY events.id ASC;
```

**Expected result**

| event_id | title | category |
|---:|---|---|
| 103 | Git Workshop | tech |
| 105 | Design Lab | workshop |

### Query 3: Available Tech Events

Returns tech events with available seats that start on or after February 1, 2027 at 09:00 in Dhaka (UTC+06:00), sorted by start time and event ID.

```sql
SELECT
  id AS "event_id",
  title,
  available_seats,
  price
FROM events
WHERE category = 'tech'
  AND available_seats >= 1
  AND date >= '2027-02-01 09:00:00+06'
ORDER BY date, id ASC;
```

**Expected result**

| event_id | title | available_seats | price |
|---:|---|---:|---:|
| 103 | Git Workshop | 20 | 0.00 |
| 101 | SQL Bootcamp | 6 | 500.00 |

### Query 4: Ticket Sales and Revenue

Returns events with more than two confirmed bookings, including the number of confirmed bookings, tickets sold, and revenue. Results are ordered by revenue descending, then event ID ascending.

```sql
SELECT
  event_id,
  events.title,
  COUNT(*)            AS "confirmed_bookings",
  SUM(tickets_booked) AS "tickets_sold",
  SUM(total_price)    AS "revenue"
FROM bookings
  INNER JOIN events ON bookings.event_id = events.id
WHERE status = 'confirmed'
GROUP BY event_id, events.title
HAVING COUNT(*) > 2
ORDER BY SUM(total_price) DESC, event_id ASC;
```

**Expected result**

| event_id | title | confirmed_bookings | tickets_sold | revenue |
|---:|---|---:|---:|---:|
| 101 | SQL Bootcamp | 3 | 6 | 3000.00 |
| 107 | Photo Walk | 3 | 5 | 3000.00 |
| 104 | SQL Bootcamp | 4 | 6 | 1950.00 |

## 📁 Project Structure

```text
.
├── README.md      # Project documentation
└── queries.sql    # SQL queries for the four reports
```

## 🎥 Viva Video

▶️ [Watch the Viva Video](https://drive.google.com/drive/folders/1dtxGnfWA5hask02RN2tQ8FD3EIP8sSGy?usp=drive_link)

## 🧰 Technologies Used

- **PostgreSQL** – relational database
- **SQL** – schema design and reporting queries
- **DrawSQL** – ERD design

## 👤 Author

**Emon Hira** – [@EmonHira135923](https://github.com/EmonHira135923)