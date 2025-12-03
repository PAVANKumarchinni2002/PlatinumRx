CREATE DATABASE clinic;
USE clinic;

CREATE TABLE clinics (
    cid VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100)
);

CREATE TABLE customer (
    uid VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(20)
);

CREATE TABLE clinic_sales (
    oid VARCHAR(50) PRIMARY KEY,
    uid VARCHAR(50),
    cid VARCHAR(50),
    amount DECIMAL(10,2),
    datetime DATETIME,
    sales_channel VARCHAR(50)
);

CREATE TABLE expenses (
    eid VARCHAR(50) PRIMARY KEY,
    cid VARCHAR(50),
    description VARCHAR(200),
    amount DECIMAL(10,2),
    datetime DATETIME
);

INSERT INTO clinics VALUES
('1', 'pavan', 'Hyderabad', 'Telangana', 'India'),
('2', 'kumar', 'Vizianagaram', 'AP', 'India'),
('3', 'chinni', 'Visakhapatnam', 'AP', 'India');

INSERT INTO customer VALUES
('uid-001', 'John Doe', '9876543210'),
('uid-02', 'pawan', '1234567893');

INSERT INTO clinic_sales VALUES
('ord-001', 'uid-001', 'cnc-001', 2999, '2021-09-22 12:03:22', 'offline'),
('ord-002', 'uid-002', 'cnc-002', 1800, '2021-08-21 11:00:00', 'offline'),
('ord-003', 'uid-001', 'cnc-003', 1600, '2021-09-05 15:30:00', 'offline'),
('ord-004', 'uid-002', 'cnc-004', 900, '2021-05-06 10:20:00', 'offline');

INSERT INTO expenses VALUES
('exp-001', 'cnc-001', 'First-aid', 557, '2021-09-23 07:36:48'),
('exp-002', 'cnc-002', 'Medical Supplies', 900, '2021-09-20 09:30:29'),
('exp-003', 'cnc-003', 'Dressing', 3000, '2021-09-25 12:45:05');

-- 1. Find the revenue we got from each sales channel in a given year 
SELECT sales_channel,
       SUM(amount) AS revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;

-- 2. Find top 10 the most valuable customers for a given year 
SELECT uid,
       SUM(amount) AS total_spent
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- 3. Find month wise revenue, expense, profit , status (profitable / not-profitable) for a given year
WITH rev AS (
    SELECT DATE_FORMAT(datetime, '%Y-%m-01') AS month,
           SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY month
),
exp AS (
    SELECT DATE_FORMAT(datetime, '%Y-%m-01') AS month,
           SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY month
)
SELECT r.month,
       r.revenue,
       e.expense,
       (r.revenue - e.expense) AS profit,
       CASE 
           WHEN (r.revenue - e.expense) > 0 THEN 'Profitable'
           ELSE 'Not Profitable'
       END AS status
FROM rev r
JOIN exp e ON r.month = e.month
ORDER BY r.month;

-- 5. For each state find the second least profitable clinic for a given month
WITH profit AS (
    SELECT 
        c.state,
        cs.cid,
        DATE_FORMAT(cs.datetime, '%Y-%m-01') AS month,
        SUM(cs.amount)
        - COALESCE((SELECT SUM(e.amount)
                    FROM expenses e
                    WHERE e.cid = cs.cid
                      AND DATE_FORMAT(e.datetime, '%Y-%m-01') = DATE_FORMAT(cs.datetime, '%Y-%m-01')), 0)
        AS profit
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    GROUP BY c.state, cs.cid, month
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY state, month ORDER BY profit ASC) AS rnk
    FROM profit
)
SELECT state, cid, month, profit
FROM ranked
WHERE rnk = 2;

    
     
          



