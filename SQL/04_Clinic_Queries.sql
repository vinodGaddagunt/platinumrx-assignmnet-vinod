-- CLINIC QUERIES (Questions B.1 - B.5)
-- Assumes tables and data loaded from 03_Clinic_Schema_and_Data.sql

-- ============================
-- B.1 Find the revenue we got from each sales channel in a given year
-- Replace :year with the year (e.g., '2021'); here we use 2021 directly
SELECT cs.sales_channel,
       SUM(cs.amount) AS revenue
FROM clinic_sales cs
WHERE cs.datetime >= '2021-01-01'::date
  AND cs.datetime <  '2022-01-01'::date
GROUP BY cs.sales_channel
ORDER BY revenue DESC;

-- ============================
-- B.2 Find top 10 most valuable customers for a given year
SELECT cs.uid AS user_id,
       c.name,
       SUM(cs.amount) AS total_spent
FROM clinic_sales cs
LEFT JOIN customer c ON c.uid = cs.uid
WHERE cs.datetime >= '2021-01-01'::date
  AND cs.datetime <  '2022-01-01'::date
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;

-- ============================
-- B.3 Find month wise revenue, expense, profit, status (profitable / not-profitable) for a given year
WITH revenue_per_month AS (
  SELECT DATE_TRUNC('month', datetime) AS month_start,
         SUM(amount) AS revenue
  FROM clinic_sales
  WHERE datetime >= '2021-01-01'::date AND datetime < '2022-01-01'::date
  GROUP BY DATE_TRUNC('month', datetime)
),
expense_per_month AS (
  SELECT DATE_TRUNC('month', datetime) AS month_start,
         SUM(amount) AS expense
  FROM expenses
  WHERE datetime >= '2021-01-01'::date AND datetime < '2022-01-01'::date
  GROUP BY DATE_TRUNC('month', datetime)
)
SELECT COALESCE(r.month_start, e.month_start) AS month_start,
       COALESCE(r.revenue, 0) AS revenue,
       COALESCE(e.expense, 0) AS expense,
       COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit,
       CASE WHEN COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) > 0 THEN 'PROFITABLE' ELSE 'NOT-PROFITABLE' END AS status
FROM revenue_per_month r
FULL OUTER JOIN expense_per_month e USING (month_start)
ORDER BY month_start;

-- ============================
-- B.4 For each city find the most profitable clinic for a given month
-- Replace :year and :month with desired values (example: 2021 and 11)
-- We'll use parameters here: year = 2021, month = 11

WITH clinic_profit AS (
  SELECT c.cid,
         c.clinic_name,
         c.city,
         COALESCE(SUM(cs.amount),0) AS revenue,
         COALESCE(SUM(e.amount),0)  AS expense,
         COALESCE(SUM(cs.amount),0) - COALESCE(SUM(e.amount),0) AS profit
  FROM clinics c
  LEFT JOIN clinic_sales cs
    ON cs.cid = c.cid
    AND cs.datetime >= '2021-11-01'::date
    AND cs.datetime <  '2021-12-01'::date
  LEFT JOIN expenses e
    ON e.cid = c.cid
    AND e.datetime >= '2021-11-01'::date
    AND e.datetime <  '2021-12-01'::date
  GROUP BY c.cid, c.clinic_name, c.city
),
ranked AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY city ORDER BY profit DESC) AS rn
  FROM clinic_profit
)
SELECT city, cid, clinic_name, revenue, expense, profit
FROM ranked
WHERE rn = 1
ORDER BY city;

-- ============================
-- B.5 For each state find the second least profitable clinic for a given month
-- Replace month window same as above (example: November 2021)
WITH clinic_profit AS (
  SELECT c.cid, c.clinic_name, c.state,
         COALESCE(SUM(cs.amount),0) AS revenue,
         COALESCE(SUM(e.amount),0)  AS expense,
         COALESCE(SUM(cs.amount),0) - COALESCE(SUM(e.amount),0) AS profit
  FROM clinics c
  LEFT JOIN clinic_sales cs
    ON cs.cid = c.cid
    AND cs.datetime >= '2021-11-01'::date
    AND cs.datetime <  '2021-12-01'::date
  LEFT JOIN expenses e
    ON e.cid = c.cid
    AND e.datetime >= '2021-11-01'::date
    AND e.datetime <  '2021-12-01'::date
  GROUP BY c.cid, c.clinic_name, c.state
),
ranked AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY state ORDER BY profit ASC) AS rn_asc
  FROM clinic_profit
)
SELECT state, cid, clinic_name, revenue, expense, profit
FROM ranked
WHERE rn_asc = 2
ORDER BY state;
