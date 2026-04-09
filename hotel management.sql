create database hotel;

use hotel;

-- create users table

CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(15),
    mail_id VARCHAR(100),
    billing_address VARCHAR(255)
);

INSERT INTO users VALUES
('u1', 'John Doe', '9876543210', 'john@example.com', 'Hyderabad'),
('u2', 'Alice', '9123456780', 'alice@example.com', 'Chennai'),
('u3', 'Bob', '9988776655', 'bob@example.com', 'Bangalore'); 

-- create bookings table

CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO bookings VALUES
('b1', '2021-11-10 10:00:00', 'r101', 'u1'),
('b2', '2021-11-15 12:00:00', 'r102', 'u2'),
('b3', '2021-10-05 09:00:00', 'r103', 'u1'),
('b4', '2021-09-20 08:30:00', 'r104', 'u3');

-- create items table
CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10,2)
);

INSERT INTO items VALUES
('i1', 'Tawa Paratha', 20),
('i2', 'Mix Veg', 100),
('i3', 'Rice', 50),
('i4', 'Paneer', 150);

-- create booking_commericals
CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date DATETIME,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10,2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

INSERT INTO booking_commercials VALUES
('c1', 'b1', 'bill1', '2021-11-10', 'i1', 2),
('c2', 'b1', 'bill1', '2021-11-10', 'i2', 1),
('c3', 'b2', 'bill2', '2021-11-15', 'i3', 3),
('c4', 'b3', 'bill3', '2021-10-05', 'i4', 2),
('c5', 'b4', 'bill4', '2021-09-20', 'i1', 5);

-- Q) Last booked room for each other
SELECT b.user_id, b.room_no
FROM bookings b
JOIN (
    SELECT user_id, MAX(booking_date) AS last_date
    FROM bookings
    GROUP BY user_id
) t
ON b.user_id = t.user_id AND b.booking_date = t.last_date;

-- Q) Total billing per booking
SELECT booking_id,
       SUM(item_quantity * i.item_rate) AS total_bill
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bill_date) = 11 AND YEAR(bill_date) = 2021
GROUP BY booking_id;

-- Q) Bills >1000 in Oct 2021
SELECT bill_id,
       SUM(item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bill_date) = 10 AND YEAR(bill_date) = 2021
GROUP BY bill_id
HAVING bill_amount > 1000;

-- Q) Most & least ordered item each month
WITH item_counts AS (
    SELECT 
        YEAR(bill_date) AS yr,
        MONTH(bill_date) AS mn,
        item_id,
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE YEAR(bill_date) = 2021
    GROUP BY yr, mn, item_id
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY yr, mn ORDER BY total_qty DESC) AS rnk_desc,
           RANK() OVER (PARTITION BY yr, mn ORDER BY total_qty ASC) AS rnk_asc
    FROM item_counts
)
SELECT *
FROM ranked
WHERE rnk_desc = 1 OR rnk_asc = 1;

-- Q) Second highest bill per month
WITH bill_data AS (
    SELECT 
        YEAR(bill_date) AS yr,
        MONTH(bill_date) AS mn,
        bill_id,
        booking_id,
        SUM(item_quantity * i.item_rate) AS total_bill
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    GROUP BY yr, mn, bill_id, booking_id
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY yr, mn ORDER BY total_bill DESC) AS rnk
    FROM bill_data
)
SELECT *
FROM ranked
WHERE rnk = 2;




