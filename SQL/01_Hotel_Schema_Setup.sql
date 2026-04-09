create database hotel;
use hotel;
-- 1. Users Table
CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(15),
    mail_id VARCHAR(100),
    billing_address TEXT
);

-- 2. Bookings Table
CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date TIMESTAMP,
    room_no VARCHAR(50),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- 3. Items Table
CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10, 2)
);

-- 4. Booking Commercials Table
CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date TIMESTAMP,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10, 2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

-- 1. Users
INSERT INTO users (user_id, name, phone_number, mail_id, billing_address)
VALUES 
('u1', 'John Doe', '9700000000', 'john@example.com', '123 Alpha St'),
('u2', 'Jane Smith', '9800000000', 'jane@example.com', '456 Beta Ave'),
('u3', 'Alice Johnson', '9900000000', 'alice@example.com', '789 Gamma Rd');

-- 2. Items (Rates set to make math easy)
INSERT INTO items (item_id, item_name, item_rate)
VALUES 
('i1', 'Tawa Paratha', 20),
('i2', 'Mix Veg', 100),
('i3', 'Water Bottle', 50);

-- 3. Bookings (Covering Sept, Oct, and Nov 2021)
INSERT INTO bookings (booking_id, booking_date, room_no, user_id)
VALUES 
('b1', '2021-09-10 10:00:00', 'Room-A', 'u1'),
('b2', '2021-09-25 14:00:00', 'Room-B', 'u1'), -- u1's latest room
('b3', '2021-10-05 12:00:00', 'Room-C', 'u2'),
('b4', '2021-11-15 09:00:00', 'Room-D', 'u3');

-- 4. Commercials (The "Billing" Logic)
INSERT INTO booking_commercials (id, booking_id, bill_id, bill_date, item_id, item_quantity)
VALUES 
-- October Bill: User u2 spends 1200 (Total > 1000 for Query 3)
('tx1', 'b3', 'bill-oct-high', '2021-10-06 10:00:00', 'i2', 12), 

-- October Bill: User u1 spends 500 (Becomes 2nd highest for Query 5)
('tx2', 'b2', 'bill-oct-low', '2021-10-07 11:00:00', 'i3', 10),

-- November Bills: (For Query 2)
('tx3', 'b4', 'bill-nov-1', '2021-11-16 08:00:00', 'i1', 5),  -- Spend 100
('tx4', 'b4', 'bill-nov-1', '2021-11-16 08:00:00', 'i2', 2);  -- Spend 200 (Total 300)