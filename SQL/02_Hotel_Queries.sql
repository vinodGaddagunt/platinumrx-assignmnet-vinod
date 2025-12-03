-- HOTEL QUERIES (Questions A.1 - A.5)
-- Assumes tables and data loaded from 01_Hotel_Schema_and_Data.sql

-- ============================
-- A.1 For every user, get user_id and last booked room_no
-- If you want only users who have bookings:
SELECT user_id, room_no AS last_room_no, last_booking_date
FROM (
  SELECT b.user_id,
         b.room_no,
         b.booking_date AS last_booking_date,
         ROW_NUMBER() OVER (PARTITION BY b.user_id ORDER BY b.booking_date DESC) AS rn
  FROM bookings b
) t
WHERE rn = 1
ORDER BY user_id;

-- If you want ALL users including those without bookings (NULL last_room_no):
SELECT u.user_id, t.room_no AS last_room_no, t.last_booking_date
FROM users u
LEFT JOIN (
  SELECT user_id, room_no, booking_date AS last_booking_date
  FROM (
    SELECT b.user_id, b.room_no, b.booking_date,
           ROW_NUMBER() OVER (PARTITION BY b.user_id ORDER BY b.booking_date DESC) AS rn
    FROM bookings b
  ) x
  WHERE rn = 1
) t ON t.user_id = u.user_id
ORDER BY u.user_id;

-- ============================
-- A.2 Get booking_id and total billing amount of every booking created in November, 2021
-- Interpretation: For bookings whose booking_date is in Nov 2021, sum the item_quantity * item_rate
SELECT b.booking_id,
       COALESCE(SUM(bc.item_quantity * i.item_rate),0) AS total_amount
FROM bookings b
LEFT JOIN booking_commercials bc ON bc.booking_id = b.booking_id
LEFT JOIN items i ON i.item_id = bc.item_id
WHERE b.booking_date >= '2021-11-01'::date
  AND b.booking_date <  '2021-12-01'::date
GROUP BY b.booking_id
ORDER BY b.booking_id;

-- ============================
-- A.3 Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount > 1000
SELECT bc.bill_id,
       SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
LEFT JOIN items i ON i.item_id = bc.item_id
WHERE bc.bill_date >= '2021-10-01'::date
  AND bc.bill_date <  '2021-11-01'::date
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000
ORDER BY bill_amount DESC;

-- ============================
-- A.4 Determine the most ordered and least ordered item of each month of year 2021
-- Using bill_date from booking_commercials. We'll include ties (RANK).

WITH monthly_item_qty AS (
  SELECT
    DATE_TRUNC('month', bc.bill_date) AS month_start,
    bc.item_id,
    i.item_name,
    SUM(bc.item_quantity) AS total_qty
  FROM booking_commercials bc
  LEFT JOIN items i ON i.item_id = bc.item_id
  WHERE bc.bill_date >= '2021-01-01'::date
    AND bc.bill_date <  '2022-01-01'::date
  GROUP BY DATE_TRUNC('month', bc.bill_date), bc.item_id, i.item_name
),
ranked AS (
  SELECT *,
         RANK() OVER (PARTITION BY month_start ORDER BY total_qty DESC) AS rk_desc,
         RANK() OVER (PARTITION BY month_start ORDER BY total_qty ASC) AS rk_asc
  FROM monthly_item_qty
)
SELECT month_start::date AS month, 'MOST_ORDERED' AS which, item_id, item_name, total_qty
FROM ranked
WHERE rk_desc = 1
UNION ALL
SELECT month_start::date AS month, 'LEAST_ORDERED' AS which, item_id, item_name, total_qty
FROM ranked
WHERE rk_asc = 1
ORDER BY month;

-- Notes:
-- - This returns rows for each month where items were ordered. If no orders in a month, no rows for that month.
-- - If you want a single-row pivot per month showing most/least side-by-side, we can pivot results.

-- ============================
-- A.5 Find the customers with the second highest bill value of each month of year 2021
-- Interpretation 1: second highest single bill (by bill_id) per month
WITH bill_totals AS (
  SELECT
    bc.bill_id,
    b.user_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_total,
    DATE_TRUNC('month', bc.bill_date) AS month_start
  FROM booking_commercials bc
  LEFT JOIN items i ON i.item_id = bc.item_id
  LEFT JOIN bookings b ON b.booking_id = bc.booking_id
  WHERE bc.bill_date >= '2021-01-01'::date
    AND bc.bill_date <  '2022-01-01'::date
  GROUP BY bc.bill_id, b.user_id, DATE_TRUNC('month', bc.bill_date)
),
ranked_bill AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY month_start ORDER BY bill_total DESC) AS rn
  FROM bill_totals
)
SELECT month_start::date AS month, bill_id, user_id, bill_total
FROM ranked_bill
WHERE rn = 2
ORDER BY month_start;

-- Interpretation 2: second highest customer by monthly total spend (aggregated per user)
WITH customer_month_totals AS (
  SELECT b.user_id,
         DATE_TRUNC('month', bc.bill_date) AS month_start,
         SUM(bc.item_quantity * i.item_rate) AS total_spent
  FROM booking_commercials bc
  JOIN bookings b ON b.booking_id = bc.booking_id
  JOIN items i ON i.item_id = bc.item_id
  WHERE bc.bill_date >= '2021-01-01'::date
    AND bc.bill_date <  '2022-01-01'::date
  GROUP BY b.user_id, DATE_TRUNC('month', bc.bill_date)
),
ranked_customer AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY month_start ORDER BY total_spent DESC) AS rn
  FROM customer_month_totals
)
SELECT month_start::date AS month, user_id, total_spent
FROM ranked_customer
WHERE rn = 2
ORDER BY month_start;
