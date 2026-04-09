-- 1. Find the revenue we got from each sales channel in a given year (e.g., 2024)
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = 2024
GROUP BY sales_channel;

-- 2. Find top 10 the most valuable customers for a given year (e.g., 2024)
SELECT c.uid, c.name, SUM(s.amount) AS total_spent
FROM customer c
JOIN clinic_sales s ON c.uid = s.uid
WHERE EXTRACT(YEAR FROM s.datetime) = 2024
GROUP BY c.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;

-- 3. Find month wise revenue, expense, profit, status (profitable / not-profitable) for a given year (2024)
-- 3. Find month wise revenue, expense, profit, status (MySQL Version)
WITH monthly_rev AS (
    SELECT MONTH(datetime) as mnt, SUM(amount) as rev 
    FROM clinic_sales 
    WHERE YEAR(datetime) = 2024 
    GROUP BY 1
),
monthly_exp AS (
    SELECT MONTH(datetime) as mnt, SUM(amount) as exp 
    FROM expenses 
    WHERE YEAR(datetime) = 2024 
    GROUP BY 1
)
SELECT 
    t.mnt AS month,
    COALESCE(r.rev, 0) AS revenue,
    COALESCE(e.exp, 0) AS expense,
    (COALESCE(r.rev, 0) - COALESCE(e.exp, 0)) AS profit,
    CASE 
        WHEN (COALESCE(r.rev, 0) - COALESCE(e.exp, 0)) > 0 THEN 'profitable' 
        ELSE 'not-profitable' 
    END AS status
FROM (
    -- Emulating FULL JOIN by getting all possible months from both tables
    SELECT mnt FROM monthly_rev
    UNION
    SELECT mnt FROM monthly_exp
) t
LEFT JOIN monthly_rev r ON t.mnt = r.mnt
LEFT JOIN monthly_exp e ON t.mnt = e.mnt
ORDER BY month;

-- 4. For each city find the most profitable clinic for a given month (e.g., Month 1, 2024)
WITH clinic_perf AS (
    SELECT c.city, c.clinic_name,
           (SUM(COALESCE(s.amount, 0)) - (SELECT SUM(amount) FROM expenses e WHERE e.cid = c.cid AND EXTRACT(MONTH FROM e.datetime) = 1 AND EXTRACT(YEAR FROM e.datetime) = 2024)) as net_profit
    FROM clinics c
    LEFT JOIN clinic_sales s ON c.cid = s.cid AND EXTRACT(MONTH FROM s.datetime) = 1 AND EXTRACT(YEAR FROM s.datetime) = 2024
    GROUP BY c.city, c.cid, c.clinic_name
),
ranked_clinics AS (
    SELECT city, clinic_name, net_profit,
           RANK() OVER(PARTITION BY city ORDER BY net_profit DESC) as rnk
    FROM clinic_perf
)
SELECT city, clinic_name, net_profit FROM ranked_clinics WHERE rnk = 1;

-- 5. For each state find the second least profitable clinic for a given month (e.g., Month 1, 2024)
WITH state_perf AS (
    SELECT c.state, c.clinic_name,
           (SUM(COALESCE(s.amount, 0)) - (SELECT SUM(COALESCE(amount, 0)) FROM expenses e WHERE e.cid = c.cid AND EXTRACT(MONTH FROM e.datetime) = 1 AND EXTRACT(YEAR FROM e.datetime) = 2024)) as net_profit
    FROM clinics c
    LEFT JOIN clinic_sales s ON c.cid = s.cid AND EXTRACT(MONTH FROM s.datetime) = 1 AND EXTRACT(YEAR FROM s.datetime) = 2024
    GROUP BY c.state, c.cid, c.clinic_name
),
ranked_state_clinics AS (
    SELECT state, clinic_name, net_profit,
           DENSE_RANK() OVER(PARTITION BY state ORDER BY net_profit ASC) as rnk
    FROM state_perf
)
SELECT state, clinic_name, net_profit FROM ranked_state_clinics WHERE rnk = 2;