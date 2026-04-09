-- 1. For every user in the system, get the user_id and last booked room_no
SELECT user_id, room_no
FROM (
    SELECT 
        user_id, 
        room_no, 
        ROW_NUMBER() OVER(PARTITION BY user_id ORDER BY booking_date DESC) as latest
    FROM bookings
) t
WHERE latest = 1;

-- 2. Get booking_id and total billing amount of every booking created in November, 2021
SELECT 
    b.booking_id, 
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE b.booking_date >= '2021-11-01' AND b.booking_date <= '2021-11-30 23:59:59'
GROUP BY b.booking_id;

-- 3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount >1000
SELECT 
    bc.bill_id, 
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date BETWEEN '2021-10-01' AND '2021-10-31 23:59:59'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

-- 4. Determine the most ordered and least ordered item of each month of year 2021
WITH MonthlyStats AS (
    SELECT 
        EXTRACT(MONTH FROM bill_date) AS bill_month,
        item_id,
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE bill_date BETWEEN '2021-01-01' AND '2021-12-31'
    GROUP BY 1, 2
),
RankedStats AS (
    SELECT *,
        RANK() OVER(PARTITION BY bill_month ORDER BY total_qty DESC) as top_rank,
        RANK() OVER(PARTITION BY bill_month ORDER BY total_qty ASC) as bottom_rank
    FROM MonthlyStats
)
SELECT bill_month, item_id, total_qty,
       CASE WHEN top_rank = 1 THEN 'Most Ordered' ELSE 'Least Ordered' END as category
FROM RankedStats
WHERE top_rank = 1 OR bottom_rank = 1;

-- 5. Find the customers with the second highest bill value of each month of year 2021
WITH CustomerSpending AS (
    SELECT 
        EXTRACT(MONTH FROM bc.bill_date) AS bill_month,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS monthly_spend
    FROM bookings b
    JOIN booking_commercials bc ON b.booking_id = bc.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE bc.bill_date BETWEEN '2021-01-01' AND '2021-12-31'
    GROUP BY 1, 2
),
RankedSpending AS (
    SELECT *,
           DENSE_RANK() OVER(PARTITION BY bill_month ORDER BY monthly_spend DESC) as rnk
    FROM CustomerSpending
)
SELECT bill_month, user_id, monthly_spend
FROM RankedSpending
WHERE rnk = 2;