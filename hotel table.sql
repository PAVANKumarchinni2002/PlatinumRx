CREATE DATABASE hotel;
USE hotel;
CREATE TABLE users(
  user_id VARCHAR(50),
  name VARCHAR(100),
  phone_number VARCHAR(20),
  mail_id VARCHAR(100),
  billing_address TEXT
);
CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50)
);
CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10,2)
);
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

SHOW TABLES FROM hotel;
INSERT INTO users VALUES
('u-002', 'Pavan Kumar', '9871112223', 'pavan@example.com', 'Vizag'),
('u-003', 'Chinni Kumar', '9872223334', 'chinni@example.com', 'Mumbai'),
('u-004', 'Pavan', '9873334445', 'anitha@example.com', 'Chennai'),
('u-005', 'pavankalyan', '9874445556', 'ravi@example.com', 'Bangalore');

INSERT INTO bookings VALUES
('bk-001', '2021-09-05 09:15:00', 'rm-101', 'u-001'),
('bk-002', '2021-09-10 14:30:00', 'rm-102', 'u-002'),
('bk-003', '2021-09-23 07:36:48', 'rm-103', 'u-003'),
('bk-004', '2021-09-28 18:20:10', 'rm-104', 'u-004');
INSERT INTO items VALUES
('itm66', 'veg fried rice', 18),
('itm29', 'potato curry', 89);

INSERT INTO booking_commercials VALUES
('1234', 'bk-09f3e', 'bl-0a87y', '2021-08-21 12:03:22', 'itm-a9e', 3);




-- 1. For every user in the system, get the user_id and last booked room_no 
SELECT 
    u.user_id,
    b.room_no
FROM users u
LEFT JOIN bookings b 
    ON b.user_id = u.user_id
    AND b.booking_date = (
        SELECT MAX(b2.booking_date)
        FROM bookings b2
        WHERE b2.user_id = u.user_id
    );
    
    -- 2. Get booking_id and total billing amount of every booking created in November, 2021 
SELECT bc.booking_id,
       SUM(i.item_rate * bc.item_quantity) AS total_amount
FROM booking_commercials bc
JOIN items i 
    ON bc.item_id = i.item_id
JOIN bookings b 
    ON bc.booking_id = b.booking_id
WHERE DATE(b.booking_date) BETWEEN '2021-08-21' AND '2021-18-30'
GROUP BY bc.booking_id;

-- 3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount >1000

SELECT bc.bill_id,
       SUM(i.item_rate * bc.item_quantity) AS bill_amount
FROM booking_commercials bc
JOIN items i 
    ON bc.item_id = i.item_id
WHERE DATE(bc.bill_date) BETWEEN '2021-08-01' AND '2021-08-31'
GROUP BY bc.bill_id
HAVING SUM(i.item_rate * bc.item_quantity) > 1000;

-- 4. Determine the most ordered and least ordered item of each month of year 2021
WITH ranked_items AS (
    SELECT 
        DATE_FORMAT(bc.bill_date, '%Y-%m-01') AS month,
        bc.item_id,
        SUM(bc.item_quantity) AS total_qty,
        RANK() OVER (PARTITION BY DATE_FORMAT(bc.bill_date, '%Y-%m-01') 
                     ORDER BY SUM(bc.item_quantity) DESC) AS most_rank,
        RANK() OVER (PARTITION BY DATE_FORMAT(bc.bill_date, '%Y-%m-01') 
                     ORDER BY SUM(bc.item_quantity) ASC) AS least_rank
    FROM booking_commercials bc
    GROUP BY DATE_FORMAT(bc.bill_date, '%Y-%m-01'), bc.item_id
)
SELECT month, item_id AS most_ordered_item
FROM ranked_items WHERE most_rank = 1
UNION ALL
SELECT month, item_id AS least_ordered_item
FROM ranked_items WHERE least_rank = 1
ORDER BY month;

-- 5. Find the customers with the second highest bill value of each month of year 2021 
WITH bill_values AS (
    SELECT 
        DATE_FORMAT(bc.bill_date, '%Y-%m-01') AS month,
        b.user_id,
        SUM(i.item_rate * bc.item_quantity) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    GROUP BY DATE_FORMAT(bc.bill_date, '%Y-%m-01'), b.user_id
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_amount DESC) AS bill_rank
    FROM bill_values
)
SELECT month,
       user_id,
       bill_amount
FROM ranked
WHERE bill_rank = 2;





