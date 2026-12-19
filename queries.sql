--EventHive Database Design 
--Database: PostgreSQL
--Table used : users, events, bookings



---- Query 1 ----
--Booking history 
--INNER JOIN in all three tables, oldest booking first.

select 
  b.id as booking_id,
  u.name as attendee_name,
  e.id as event_id,
  e.title as event_title,
  b.tickets_booked as tickets_booked,
  b.total_price as total_price,
  b.status as status


from bookings as b
inner join users as u on u.id = b.attendee_id
inner join events as e on e.id = b.event_id
order by b.id asc;


---- Query 2 ----
--Events thoese are never booked. Sort by event ID
--NOT EXISTS keeps a event out whether it confirmed booked or booked but cancelled.

select 
  e.id as event_id,
  e.title as title,
  e.category as category

from events as e 
where not exists(
  select 1 
  from bookings as b 
  where b.event_id = e.id
)
order by e.id asc;


---- Query 3 ----
-- Tech events which is started on or after 1 February 2027 at 09:00 in Dhaka.
--  Sort by start time, then event ID, both ascending.
 
select 
  e.id as event_id,
  e.title as title,
  e.available_seats as available_seats,
  e.price as price

from events as e
where e.category = 'tech'
  and e.available_seats > 0
  and e.date >= '2027-02-01 09:00:00+6'
order by e.date asc, e.id asc



---- Query 4 ----
-- Events thoese are booked more than twice, with confirmed booking, tickets sold and total revenue.
-- WHERE removed the cancelled booking before grouping
-- HAVING keeps only thoese booking which are booked more than twice



select
  e.id as event_id,
  e.title as title,
  count(e.id) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue

from events as e
inner join bookings as b on e.id = b.event_id
where b.status = 'confirmed'
group by e.id, e.title
having count(e.id) > 2
order by revenue desc, e.id asc