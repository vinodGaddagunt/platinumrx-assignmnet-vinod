-- Hotel schema and sample data (Postgres syntax)
-- Tables: users, bookings, booking_commercials, items

DROP TABLE IF EXISTS booking_commercials;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  user_id VARCHAR(64) PRIMARY KEY,
  name VARCHAR(200),
  phone_number VARCHAR(50),
  mail_id VARCHAR(200),
  billing_address TEXT
);

CREATE TABLE bookings (
  booking_id VARCHAR(64) PRIMARY KEY,
  booking_date TIMESTAMP,
  room_no VARCHAR(50),
  user_id VARCHAR(64) REFERENCES users(user_id)
);

CREATE TABLE items (
  item_id VARCHAR(64) PRIMARY KEY,
  item_name VARCHAR(200),
  item_rate NUMERIC(12,2)
);

CREATE TABLE booking_commercials (
  id VARCHAR(64) PRIMARY KEY,
  booking_id VARCHAR(64) REFERENCES bookings(booking_id),
  bill_id VARCHAR(64),
  bill_date TIMESTAMP,
  item_id VARCHAR(64) REFERENCES items(item_id),
  item_quantity NUMERIC(12,3)  -- quantity can be fractional (e.g., 0.5)
);

-- Sample users
INSERT INTO users (user_id, name, phone_number, mail_id, billing_address) VALUES
('21wrcxuy-67erfn','John Doe','97XXXXXXXX','john.doe@example.com','XX, Street Y, ABC City'),
('user-0002','Alice Smith','98YYYYYYYY','alice.smith@example.com','12, Road Z, City B'),
('user-0003','Bob Kumar','99ZZZZZZZZ','bob.kumar@example.com','Apt 3, Some Place');

-- Sample bookings
INSERT INTO bookings (booking_id, booking_date, room_no, user_id) VALUES
('bk-09f3e-95hj','2021-09-23 07:36:48','rm-bhf9-aerjn','21wrcxuy-67erfn'),
('bk-11n0v-22ab','2021-11-05 18:20:00','rm-aaa-111','user-0002'),
('bk-11n0v-22ac','2021-11-12 09:15:10','rm-bbb-222','user-0002'),
('bk-10o1p-55xy','2021-10-10 20:00:00','rm-ccc-333','user-0003'),
('bk-11n0v-22ad','2021-11-30 23:50:00','rm-ddd-444','user-0003');

-- Sample items
INSERT INTO items (item_id, item_name, item_rate) VALUES
('itm-a9e8-q8fu','Tawa Paratha',18.00),
('itm-a07vh-aer8','Mix Veg',89.00),
('itm-w978-23u4','Gulab Jamun',25.00),
('itm-cafe-001','Tea',10.00),
('itm-cafe-002','Coffee',20.00);

-- Sample booking_commercials (bills)
INSERT INTO booking_commercials (id, booking_id, bill_id, bill_date, item_id, item_quantity) VALUES
('q34r-3q4o8-q34u','bk-09f3e-95hj','bl-0a87y-q340','2021-09-23 12:03:22','itm-a9e8-q8fu',3),
('q3o4-ahf32-o2u4','bk-09f3e-95hj','bl-0a87y-q340','2021-09-23 12:03:22','itm-a07vh-aer8',1),
('134lr-oyfo8-3qk4','bk-q034-q4o','bl-34qhd-r7h8','2021-09-23 12:05:37','itm-w978-23u4',0.5),
-- Some november bills
('nov-001','bk-11n0v-22ab','bl-nov-1001','2021-11-05 18:30:00','itm-a9e8-q8fu',2),
('nov-002','bk-11n0v-22ab','bl-nov-1001','2021-11-05 18:30:00','itm-a07vh-aer8',1),
('nov-003','bk-11n0v-22ac','bl-nov-1002','2021-11-12 09:20:00','itm-cafe-001',3),
('nov-004','bk-11n0v-22ad','bl-nov-1003','2021-11-30 23:55:00','itm-cafe-002',2),
-- october bills including one > 1000
('oct-001','bk-10o1p-55xy','bl-oct-2001','2021-10-10 20:15:00','itm-a07vh-aer8',12), -- 12 * 89 = 1068
('oct-002','bk-10o1p-55xy','bl-oct-2002','2021-10-11 10:00:00','itm-cafe-002',5);
