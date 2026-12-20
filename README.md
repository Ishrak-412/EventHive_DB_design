# EventHive Events Booking System

## Projects Overview
EventHive is a PostgreSQL database project for an event handling company. It handles users, events and bookings, and answer practical question  which events have never received a booking and how much each popular event has earned, booking history.

The project shows relatinal design( primary keys, foreign keys, constraints) together with the core sql query types:joins, filtering , groping and checks.

---

## Design Considerations

- The database has three tables: users, events and bookings.
- One user can organize many events, and each event has exactly one organizer.
- An organizer cannot book tickets for their own event, but can book events run by someone else.
- One user can book the same event more than once, so there is no unique rule on user and event together.
- Roles and booking statuses use ENUM types, so only the allowed values can be stored.
- The number of available seats always stays between zero and the total number of seats.
- A new event starts with all seats available. A confirmed booking reduces them, and a booking is rejected if there are too few seats.
- Cancelling a booking restores its seats and keeps the record in the booking history.
- Cancelled bookings are left out of ticket sales and revenue.
- Money is stored as DECIMAL with two decimal places, never as FLOAT.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically, and `updated_at` refreshes whenever a row changes.
- The reports use LEFT JOIN so events with no bookings still appear, and they count tickets with SUM instead of COUNT because one booking can cover several tickets.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

---

## Database Tables

### Users Table
Stores the people who use EventHive.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events that organizers create.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique, so different events can share a title)
- description (required)
- category (required)
- date (required, date and time)
- location (required)
- total_seats (required, must be greater than zero)
- available_seats (required, starts equal to total_seats, stays between zero and total_seats)
- price (required, two decimal places, zero or more)
- organizer_id (Foreign Key to users.id, required)
- created_at, updated_at

---

### Bookings Table
Stores each ticket booking made by a user for an event. It links users and events, so it also models attendance.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key to events.id, required)
- attendee_id (Foreign Key to users.id, required)
- tickets_booked (required, at least 1)
- total_price (required, tickets_booked multiplied by the event price at the time of booking)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at


----

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can receive zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table sits in the middle and holds the extra data such as tickets booked, total price and status. |

---

## ERD
[EventHive Booking System ERD](https://drawsql.app/teams/farhan-ishrak/diagrams/eventhive-database-design#)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN

Requirement:  
Show every booking with the attendee's name and the event's title, ordered by booking ID from lowest to highest. Cancelled bookings are included.

Explanation:  
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.  
Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.  
There is no filter on status, so confirmed and cancelled bookings both appear, and total_price shows the amount saved at the time of booking.  
ORDER BY booking ID gives the required order.

### Query 2: NOT EXISTS

Requirement:  
Show the events that have never received a booking, ordered by event ID from lowest to highest. An event with only cancelled bookings still counts as having booking history, so it is not shown.

Explanation:  
The events table is checked with a NOT EXISTS subquery that looks for any row in bookings with the same event_id.  
An event is returned only when the subquery finds no booking at all, so events that have even one booking are left out.  
There is no filter on status inside the subquery, so a cancelled booking is enough to remove the event from the result.  
ORDER BY event ID gives the required order.

---

### Query 3: WHERE, AND and ORDER BY

Requirement:  
Show the events in the tech category that still have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka, ordered by start time and then by event ID.

Explanation:  
The events table is filtered with WHERE and AND, so an event appears only when all three conditions are true.  
The category must equal tech, available_seats must be greater than zero, and the date must be on or after the fixed cutoff 2027-02-01 09:00:00+06.    
ORDER BY date first and event ID second gives the required order, and the event ID breaks ties between events that start at the same time.

---

### Query 4: GROUP BY, HAVING, COUNT and SUM

Requirement:  
Show the events that have more than two confirmed bookings, with the number of confirmed bookings, the total tickets sold and the revenue. The highest revenue comes first, and a smaller event ID comes first when the revenue is the same.

Explanation:  
The bookings table is joined to events through event_id, and WHERE keeps only the confirmed bookings, so cancelled bookings are left out of every number.  
GROUP BY uses the event ID together with the title, so events that share a title stay separate.  
COUNT gives the number of confirmed bookings, and SUM of tickets_booked gives the tickets sold, because one booking can cover several tickets.  
SUM of total_price gives the revenue, and it uses the price saved at the time of booking, so later price changes do not affect it.  
HAVING keeps only the groups with a count above two, because WHERE cannot filter on a count.  
ORDER BY revenue descending and then event ID ascending gives the required order.

---

## Viva Video
[Viva Video](https://drive.google.com/drive/folders/1BEHZNHoPyXDldp_8WuFvTY4TrbD8dHsW?usp=sharing)

## Conclusion

The EventHive database models users, events and bookings with clear relationships. Each event has one organizer, and each booking belongs to one user and one event.

Overall, the design handles multi-ticket bookings and cancellations correctly, and the queries return results that match the business rules. 
