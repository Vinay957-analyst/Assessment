CREATE DATABASE CLINIC;

use CLINIC;

-- Create Table clinics
CREATE TABLE clinics (
    cid VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100)
);

INSERT INTO clinics VALUES
('c1', 'ABC Clinic', 'Hyderabad', 'Telangana', 'India'),
('c2', 'XYZ Clinic', 'Chennai', 'Tamil Nadu', 'India'),
('c3', 'Care Clinic', 'Bangalore', 'Karnataka', 'India');

-- create table customers
CREATE TABLE customer (
    uid VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(15)
);

INSERT INTO customer VALUES
('u1', 'John', '9876543210'),
('u2', 'Alice', '9123456780'),
('u3', 'Bob', '9988776655');

-- create table clinic sales
CREATE TABLE clinic_sales (
    oid VARCHAR(50) PRIMARY KEY,
    uid VARCHAR(50),
    cid VARCHAR(50),
    amount DECIMAL(10,2),
    datetime DATETIME,
    sales_channel VARCHAR(50),
    FOREIGN KEY (uid) REFERENCES customer(uid),
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

INSERT INTO clinic_sales VALUES
('o1', 'u1', 'c1', 20000, '2021-09-10', 'online'),
('o2', 'u2', 'c2', 15000, '2021-09-15', 'offline'),
('o3', 'u3', 'c1', 18000, '2021-09-20', 'online'),
('o4', 'u1', 'c3', 22000, '2021-10-05', 'referral');

-- create expenses
CREATE TABLE expenses (
    eid VARCHAR(50) PRIMARY KEY,
    cid VARCHAR(50),
    description VARCHAR(255),
    amount DECIMAL(10,2),
    datetime DATETIME,
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

INSERT INTO expenses VALUES
('e1', 'c1', 'Supplies', 5000, '2021-09-10'),
('e2', 'c2', 'Maintenance', 3000, '2021-09-15'),
('e3', 'c3', 'Staff Salary', 10000, '2021-10-05');

-- Q) Revenue per sales channel
SELECT sales_channel,
       SUM(amount) AS revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;

-- Q) Top 10 customers
SELECT uid,
       SUM(amount) AS total_spent
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- Q) Monthly, Revenue, Expensive
WITH revenue AS (
    SELECT MONTH(datetime) AS mn, SUM(amount) AS revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY mn
),
expense AS (
    SELECT MONTH(datetime) AS mn, SUM(amount) AS expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY mn
)
SELECT r.mn,
       r.revenue,
       e.expense,
       (r.revenue - e.expense) AS profit,
       CASE 
           WHEN (r.revenue - e.expense) > 0 THEN 'Profitable'
           ELSE 'Not Profitable'
       END AS status
FROM revenue r
JOIN expense e ON r.mn = e.mn;

-- Q) Most profitable clinic per city
WITH profit_data AS (
    SELECT c.city, cs.cid,
           SUM(cs.amount) - COALESCE(SUM(e.amount),0) AS profit
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    LEFT JOIN expenses e ON cs.cid = e.cid
    WHERE MONTH(cs.datetime) = 9 AND YEAR(cs.datetime) = 2021
    GROUP BY c.city, cs.cid
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS rnk
    FROM profit_data
)
SELECT * FROM ranked WHERE rnk = 1; 

-- Q) second least profitable clinic per state
WITH profit_data AS (
    SELECT c.state, cs.cid,
           SUM(cs.amount) - COALESCE(SUM(e.amount),0) AS profit
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    LEFT JOIN expenses e ON cs.cid = e.cid
    WHERE MONTH(cs.datetime) = 9 AND YEAR(cs.datetime) = 2021
    GROUP BY c.state, cs.cid
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS rnk
    FROM profit_data
)
SELECT * FROM ranked WHERE rnk = 2;