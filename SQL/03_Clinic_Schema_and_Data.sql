-- Clinic schema and sample data (Postgres syntax)
DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS clinic_sales;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS clinics;

CREATE TABLE clinics (
  cid VARCHAR(64) PRIMARY KEY,
  clinic_name VARCHAR(200),
  city VARCHAR(100),
  state VARCHAR(100),
  country VARCHAR(100)
);

CREATE TABLE customer (
  uid VARCHAR(64) PRIMARY KEY,
  name VARCHAR(200),
  mobile VARCHAR(50)
);

CREATE TABLE clinic_sales (
  oid VARCHAR(64) PRIMARY KEY,
  uid VARCHAR(64) REFERENCES customer(uid),
  cid VARCHAR(64) REFERENCES clinics(cid),
  amount NUMERIC(12,2),
  datetime TIMESTAMP,
  sales_channel VARCHAR(100)
);

CREATE TABLE expenses (
  eid VARCHAR(64) PRIMARY KEY,
  cid VARCHAR(64) REFERENCES clinics(cid),
  description TEXT,
  amount NUMERIC(12,2),
  datetime TIMESTAMP
);

-- sample clinics
INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001','XYZ clinic','lorem','ipsum','dolor'),
('cnc-0200002','Alpha Clinic','lorem','ipsum','dolor'),
('cnc-0300003','Beta Clinic','amet','ipsum','dolor');

-- sample customers
INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj','Jon Doe','97XXXXXXXX'),
('cust-0002','Priya Patel','98YYYYYYYY'),
('cust-0003','Suresh','99ZZZZZZZZ');

-- sample clinic_sales
INSERT INTO clinic_sales (oid, uid, cid, amount, datetime, sales_channel) VALUES
('ord-00100-00100','bk-09f3e-95hj','cnc-0100001',24999.00,'2021-09-23 12:03:22','sodat'),
('ord-00100-00101','cust-0002','cnc-0100001',1200.00,'2021-09-05 11:00:00','online'),
('ord-00100-00102','cust-0003','cnc-0200002',5000.00,'2021-09-10 15:35:00','walk-in'),
('ord-00100-00103','bk-09f3e-95hj','cnc-0300003',300.00,'2021-10-01 09:00:00','sodat'),
('ord-00100-00104','cust-0002','cnc-0200002',750.00,'2021-11-12 10:30:00','online'),
('ord-00100-00105','cust-0003','cnc-0200002',1500.00,'2021-11-15 14:00:00','online');

-- sample expenses
INSERT INTO expenses (eid, cid, description, amount, datetime) VALUES
('exp-0100-00100','cnc-0100001','first-aid supplies',557.00,'2021-09-23 07:36:48'),
('exp-0100-00101','cnc-0200002','cleaning',200.00,'2021-09-05 08:00:00'),
('exp-0100-00102','cnc-0200002','utilities',500.00,'2021-11-10 10:00:00'),
('exp-0100-00103','cnc-0300003','rent',1000.00,'2021-11-01 09:00:00');
