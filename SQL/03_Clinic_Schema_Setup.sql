create database clinic;
use clinic;
-- 1. Create Tables
CREATE TABLE clinics (
    cid VARCHAR(20) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(50),
    state VARCHAR(50),
    country VARCHAR(50)
);

CREATE TABLE customer (
    uid VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(15)
);

CREATE TABLE clinic_sales (
    oid VARCHAR(20) PRIMARY KEY,
    uid VARCHAR(20) REFERENCES customer(uid),
    cid VARCHAR(20) REFERENCES clinics(cid),
    amount DECIMAL(10, 2),
    datetime TIMESTAMP,
    sales_channel VARCHAR(50)
);

CREATE TABLE expenses (
    eid VARCHAR(20) PRIMARY KEY,
    cid VARCHAR(20) REFERENCES clinics(cid),
    description TEXT,
    amount DECIMAL(10, 2),
    datetime TIMESTAMP
);

-- 2. Insert Sample Data
INSERT INTO clinics VALUES 
('cnc-01', 'XYZ Clinic', 'Bengaluru', 'Karnataka', 'India'),
('cnc-02', 'ABC Health', 'Bengaluru', 'Karnataka', 'India'),
('cnc-03', 'City Care', 'Mumbai', 'Maharashtra', 'India'),
('cnc-04', 'Metro Clinic', 'Mumbai', 'Maharashtra', 'India');

INSERT INTO customer VALUES 
('u1', 'Jon Doe', '9711111111'), ('u2', 'Jane Smith', '9722222222'),
('u3', 'Alice Co', '9733333333'), ('u4', 'Bob Brown', '9744444444'),
('u5', 'Charlie D', '9755555555'), ('u6', 'Eve White', '9766666666');

-- Sales for 2024
INSERT INTO clinic_sales VALUES 
('ord-01', 'u1', 'cnc-01', 5000, '2024-01-10 10:00:00', 'Direct'),
('ord-02', 'u2', 'cnc-01', 3000, '2024-01-15 11:00:00', 'Online'),
('ord-03', 'u3', 'cnc-02', 10000, '2024-01-20 12:00:00', 'Direct'),
('ord-04', 'u4', 'cnc-03', 2000, '2024-02-10 09:00:00', 'Partner'),
('ord-05', 'u5', 'cnc-04', 1500, '2024-02-12 08:00:00', 'Direct');

-- Expenses for 2024
INSERT INTO expenses VALUES 
('exp-01', 'cnc-01', 'Supplies', 2000, '2024-01-05 09:00:00'),
('exp-02', 'cnc-02', 'Rent', 5000, '2024-01-05 09:00:00'),
('exp-03', 'cnc-03', 'Utilities', 3000, '2024-02-05 09:00:00'),
('exp-04', 'cnc-04', 'Marketing', 500, '2024-02-05 09:00:00');