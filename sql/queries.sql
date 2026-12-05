-- ============================================================================
-- Algohire Technologies QA Take-Home Assessment - Part 5: SQL Data Verification
-- Dialect: PostgreSQL (runnable on https://dbfiddle.uk/)
-- Simulated "now": 2026-03-01 00:00
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 0: SCHEMA & SAMPLE DATA (From Assessment Specification)
-- ----------------------------------------------------------------------------
CREATE TABLE rooms (id INT PRIMARY KEY, room_number TEXT, room_type TEXT, beds INT, price_per_night INT, accessible BOOLEAN);
CREATE TABLE guests (id INT PRIMARY KEY, firstname TEXT, lastname TEXT, email TEXT, phone TEXT, created_at DATE);
CREATE TABLE bookings (id INT PRIMARY KEY, room_id INT, guest_id INT, checkin DATE, checkout DATE, totalprice INT, depositpaid BOOLEAN, status TEXT, created_at TIMESTAMP);
CREATE TABLE payments (id INT PRIMARY KEY, booking_id INT, amount INT, kind TEXT, status TEXT, paid_at TIMESTAMP);
CREATE TABLE messages (id INT PRIMARY KEY, guest_id INT, subject TEXT, created_at TIMESTAMP, is_read BOOLEAN);

INSERT INTO rooms VALUES
(1,'101','Single',1,2500,FALSE),
(2,'102','Double',2,4000,TRUE),
(3,'103','Twin',2,3800,FALSE),
(4,'201','Family',4,6500,TRUE),
(5,'202','Suite',2,NULL,FALSE),
(6,'101','Double',2,4000,FALSE),
(7,'203','Single',1,0,FALSE);

INSERT INTO guests VALUES
(1,'Rahul','Verma','rahul.verma@example.com','9800000001','2026-01-04'),
(2,'Meera','Nair','meera.nair@example.com','9800000002','2026-01-09'),
(3,'Arjun','Mehta','arjun.mehta@example.com',NULL,'2026-01-15'),
(4,'Rahul','Verma','Rahul.Verma@example.com','9800000001','2026-01-20'),
(5,'Fatima','Khan','fatima.khanexample.com','9800000005','2026-02-01'),
(6,'Daniel','Joseph','daniel.joseph@example.com','9800000006','2026-02-11'),
(7,'Priya','Iyer','priya.iyer@example.com','9800000007','2026-02-14'),
(8,'Sameer','Ali','sameer.ali@example.com','9800000008','2026-02-25');

INSERT INTO bookings VALUES
(1,1,1,'2026-03-10','2026-03-14',10000,TRUE,'confirmed','2026-02-01 10:00'),
(2,1,2,'2026-03-12','2026-03-15',7500,TRUE,'confirmed','2026-02-03 11:30'),
(3,2,3,'2026-03-05','2026-03-03',8000,FALSE,'confirmed','2026-02-04 09:15'),
(4,3,4,'2026-03-20','2026-03-20',3800,FALSE,'confirmed','2026-02-06 16:00'),
(5,4,6,'2026-02-10','2026-02-13',19500,TRUE,'confirmed','2026-02-20 12:00'),
(6,9,7,'2026-03-08','2026-03-09',2500,TRUE,'confirmed','2026-02-15 08:45'),
(7,2,42,'2026-03-18','2026-03-21',12000,TRUE,'confirmed','2026-02-16 14:20'),
(8,4,2,'2026-03-25','2026-03-28',21000,TRUE,'Confirmed','2026-02-18 19:05'),
(9,3,8,'2026-03-12','2026-03-14',7600,TRUE,'cancelled','2026-02-22 07:40'),
(10,2,1,'2026-04-02','2026-04-04',8000,FALSE,'confirmed','2026-02-26 21:10'),
(11,6,6,'2026-03-12','2026-03-13',4000,TRUE,'confirmed','2026-02-27 10:00');

INSERT INTO payments VALUES
(1,1,10000,'charge','captured','2026-02-01 10:02'),
(2,2,7500,'charge','captured','2026-02-03 11:31'),
(3,2,7500,'charge','captured','2026-02-03 11:31'),
(4,5,19500,'charge','captured','2026-02-20 12:01'),
(5,8,25000,'charge','captured','2026-02-18 19:06'),
(6,9,7600,'charge','captured','2026-02-22 07:41'),
(7,15,4000,'charge','captured','2026-02-24 13:00'),
(8,11,4000,'charge','failed','2026-02-27 10:01'),
(9,6,2500,'charge','captured','2026-02-15 08:40');

INSERT INTO messages VALUES
(1,2,'Late check-in','2026-02-03 12:00',TRUE),
(2,1,'Parking','2026-02-02 09:00',FALSE),
(3,99,'Refund request','2026-02-23 18:30',FALSE),
(4,8,'Cancellation','2026-02-22 07:45',TRUE);

-- ----------------------------------------------------------------------------
-- SECTION 1: REQUIRED QUERIES
-- ----------------------------------------------------------------------------

-- Q1: Return every room with its confirmed booking count and total booked value, defaulting empty rooms to 0 (case-insensitive status handles 'Confirmed').
SELECT r.id,
       r.room_number,
       r.room_type,
       COUNT(b.id) AS confirmed_bookings,
       COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b
  ON r.id = b.room_id
 AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;
-- Verified Output:
-- (1,'101','Single',2,17500), (2,'102','Double',3,28000), (3,'103','Twin',1,3800),
-- (4,'201','Family',2,40500), (5,'202','Suite',0,0), (6,'101','Double',1,4000), (7,'203','Single',0,0)

-- Q2: Identify guests with more than one booking using GROUP BY and HAVING.
SELECT g.id,
       g.firstname,
       g.lastname,
       g.email,
       COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON g.id = b.guest_id
GROUP BY g.id, g.firstname, g.lastname, g.email
HAVING COUNT(b.id) > 1
ORDER BY booking_count DESC, g.id;
-- Verified Output:
-- (1,'Rahul','Verma','rahul.verma@example.com',2)
-- (2,'Meera','Nair','meera.nair@example.com',2)
-- (6,'Daniel','Joseph','daniel.joseph@example.com',2)
-- Note: Guest id=4 is a duplicate account for Rahul Verma; grouping by LOWER(email) would yield 3 bookings for Rahul Verma.

-- Q3: Find rooms free for every night from 2026-03-12 to the morning of 2026-03-14 (checkout on 2026-03-12 does not block 2026-03-12 night).
SELECT r.id,
       r.room_number,
       r.room_type
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;
-- Verified Output:
-- (2,'102','Double'), (3,'103','Twin'), (4,'201','Family'), (5,'202','Suite'), (7,'203','Single')
-- Excluded: Room 1 (bookings 1 & 2) and Room 6 (booking 11). Room 3's booking 9 is cancelled so Room 3 is free.

-- Q4: Calculate confirmed nights booked per room in March 2026, clamping spans to [2026-03-01, 2026-04-01) and ignoring invalid checkout <= checkin rows.
SELECT r.id,
       r.room_number,
       r.room_type,
       COALESCE(SUM(
           CASE
               WHEN b.id IS NULL OR b.checkout <= b.checkin THEN 0
               ELSE GREATEST(0, (LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01')))
           END
       ), 0) AS march_2026_nights
FROM rooms r
LEFT JOIN bookings b
  ON r.id = b.room_id
 AND LOWER(b.status) = 'confirmed'
 AND b.checkin < DATE '2026-04-01'
 AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;
-- Verified Output:
-- (1,'101','Single',7), (2,'102','Double',3), (3,'103','Twin',0),
-- (4,'201','Family',3), (5,'202','Suite',0), (6,'101','Double',1), (7,'203','Single',0)
-- Note: Room 1 counts raw overlapping bookings (10-14 = 4 nights + 12-15 = 3 nights = 7 room-nights booked, though only 5 unique calendar nights exist).

-- ----------------------------------------------------------------------------
-- SECTION 2: DATA AUDIT (12 Anomalies)
-- ----------------------------------------------------------------------------

-- A1: Duplicate room_number ('101' appears on id=1 Single and id=6 Double).
-- App bug: Admin room creation lacks uniqueness check. Constraint: ALTER TABLE rooms ADD CONSTRAINT uq_room_number UNIQUE (room_number);
SELECT room_number, COUNT(*) AS occurrences
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;
-- Output: ('101', 2)

-- A2: Missing or zero room prices (id=5 Suite has NULL, id=7 Single has 0).
-- App bug: Missing required/positive price validation. Constraint: ALTER TABLE rooms ALTER COLUMN price_per_night SET NOT NULL, ADD CONSTRAINT chk_price_positive CHECK (price_per_night > 0);
SELECT id, room_number, room_type, price_per_night
FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0;
-- Output: (5,'202','Suite',NULL), (7,'203','Single',0)

-- A3: Case-sensitive duplicate guest profiles (id=1 and id=4 share rahul.verma@example.com in different case and phone 9800000001).
-- App bug: Email uniqueness checked case-sensitively or not at all. Constraint: CREATE UNIQUE INDEX uq_guests_lower_email ON guests (LOWER(email));
SELECT LOWER(email) AS normalized_email, COUNT(*) AS profile_count
FROM guests
GROUP BY LOWER(email)
HAVING COUNT(*) > 1;
-- Output: ('rahul.verma@example.com', 2)

-- A4: Invalid guest email syntax (id=5 missing '@') and NULL phone number (id=3).
-- App bug: Missing email regex and required phone check. Constraint: ALTER TABLE guests ALTER COLUMN phone SET NOT NULL, ADD CONSTRAINT chk_email_format CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$');
SELECT id, firstname, lastname, email, phone
FROM guests
WHERE email !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' OR phone IS NULL;
-- Output: (3,'Arjun','Mehta','arjun.mehta@example.com',NULL), (5,'Fatima','Khan','fatima.khanexample.com','9800000005')

-- A5: Double-booking / overlapping confirmed reservations on Room 1 (bookings 1 and 2 overlap 2026-03-12 to 2026-03-14).
-- App bug: Missing concurrency/availability lock at booking insert. Constraint: EXCLUDE USING gist (room_id WITH =, daterange(checkin, checkout, '[)') WITH &&) WHERE (LOWER(status) = 'confirmed');
SELECT b1.id AS booking_1, b2.id AS booking_2, b1.room_id, b1.checkin AS b1_in, b1.checkout AS b1_out, b2.checkin AS b2_in, b2.checkout AS b2_out
FROM bookings b1
JOIN bookings b2 ON b1.room_id = b2.room_id AND b1.id < b2.id
WHERE LOWER(b1.status) = 'confirmed'
  AND LOWER(b2.status) = 'confirmed'
  AND b1.checkin < b2.checkout
  AND b2.checkin < b1.checkout;
-- Output: (1, 2, 1, '2026-03-10', '2026-03-14', '2026-03-12', '2026-03-15')

-- A6: Inverted or zero-night booking dates (booking 3 checkout < checkin; booking 4 checkout = checkin).
-- App bug: Missing date order validation. Constraint: ALTER TABLE bookings ADD CONSTRAINT chk_valid_dates CHECK (checkout > checkin);
SELECT id, room_id, checkin, checkout
FROM bookings
WHERE checkout <= checkin;
-- Output: (3, 2, '2026-03-05', '2026-03-03'), (4, 3, '2026-03-20', '2026-03-20')

-- A7: Backdated booking created after stay ended (booking 5 created 2026-02-20 for 2026-02-10 to 2026-02-13).
-- App bug: Missing check preventing past-date bookings or manual backdated imports. Constraint: ALTER TABLE bookings ADD CONSTRAINT chk_created_before_checkin CHECK (created_at::date <= checkin);
SELECT id, room_id, checkin, checkout, created_at
FROM bookings
WHERE created_at::date > checkin;
-- Output: (5, 4, '2026-02-10', '2026-02-13', '2026-02-20 12:00:00')

-- A8: Orphan foreign keys in bookings (booking 6 references non-existent room_id=9; booking 7 references non-existent guest_id=42).
-- App bug: Missing referential integrity on booking API/import. Constraint: ADD FOREIGN KEY (room_id) REFERENCES rooms(id) and (guest_id) REFERENCES guests(id);
SELECT b.id, b.room_id, b.guest_id
FROM bookings b
LEFT JOIN rooms r ON b.room_id = r.id
LEFT JOIN guests g ON b.guest_id = g.id
WHERE r.id IS NULL OR g.id IS NULL;
-- Output: (6, 9, 7), (7, 2, 42)

-- A9: Orphan foreign keys in payments (payment 7 -> booking_id=15) and messages (message 3 -> guest_id=99).
-- App bug: Missing FK validation when logging payments/messages. Constraint: ADD FOREIGN KEY (booking_id) REFERENCES bookings(id) and (guest_id) REFERENCES guests(id);
SELECT 'payment' AS entity, p.id, p.booking_id AS missing_ref_id
FROM payments p LEFT JOIN bookings b ON p.booking_id = b.id WHERE b.id IS NULL
UNION ALL
SELECT 'message' AS entity, m.id, m.guest_id AS missing_ref_id
FROM messages m LEFT JOIN guests g ON m.guest_id = g.id WHERE g.id IS NULL;
-- Output: ('payment', 7, 15), ('message', 3, 99)

-- A10: Inconsistent status casing (booking 8 uses 'Confirmed' instead of 'confirmed').
-- App bug: Free-text status string without normalization/enum. Constraint: ALTER TABLE bookings ADD CONSTRAINT chk_booking_status CHECK (status IN ('pending','confirmed','cancelled'));
SELECT id, status
FROM bookings
WHERE status <> LOWER(status);
-- Output: (8, 'Confirmed')

-- A11: Duplicate captured payment on the same booking at identical timestamp (booking 2 charged 7500 twice: payment id=2 and id=3).
-- App bug: Missing idempotency key on payment webhook/retry. Constraint: CREATE UNIQUE INDEX uq_captured_charge_per_booking ON payments (booking_id) WHERE kind = 'charge' AND status = 'captured';
SELECT booking_id, amount, kind, status, paid_at, COUNT(*) AS duplicate_count
FROM payments
GROUP BY booking_id, amount, kind, status, paid_at
HAVING COUNT(*) > 1;
-- Output: (2, 7500, 'charge', 'captured', '2026-02-03 11:31:00', 2)

-- A12: Payment reconciliation mismatches (overcharge on booking 8: 25000 vs 21000; unrefunded capture on cancelled booking 9; failed payment on depositpaid=TRUE booking 11; payment 9 timestamped before booking 6).
-- App bug: Payment state machine decoupled from booking lifecycle. Constraint: Trigger/transactional reconciliation checks + CHECK constraints on payment vs booking state.
SELECT p.id AS payment_id, p.booking_id, p.amount, p.status AS pay_status, p.paid_at,
       b.totalprice, b.depositpaid, b.status AS book_status, b.created_at AS book_created
FROM payments p
JOIN bookings b ON p.booking_id = b.id
WHERE p.amount <> b.totalprice
   OR LOWER(b.status) = 'cancelled'
   OR (p.status = 'failed' AND b.depositpaid = TRUE)
   OR p.paid_at < b.created_at;
-- Output:
-- (5, 8, 25000, 'captured', '2026-02-18 19:06', 21000, TRUE, 'Confirmed', '2026-02-18 19:05')
-- (6, 9, 7600,  'captured', '2026-02-22 07:41', 7600,  TRUE, 'cancelled', '2026-02-22 07:40')
-- (8, 11, 4000, 'failed',   '2026-02-27 10:01', 4000,  TRUE, 'confirmed', '2026-02-27 10:00')
-- (9, 6, 2500,  'captured', '2026-02-15 08:40', 2500,  TRUE, 'confirmed', '2026-02-15 08:45')

-- ----------------------------------------------------------------------------
-- SECTION 3: FROM DATA TO API (2 Comparisons for Restful-booker API)
-- ----------------------------------------------------------------------------
-- Comparison 1 (Inverted Dates - Anomaly A6):
--   POST https://restful-booker.herokuapp.com/booking
--   Body: {"firstname":"Arjun","lastname":"Mehta","totalprice":8000,"depositpaid":false,"bookingdates":{"checkin":"2026-03-05","checkout":"2026-03-03"},"additionalneeds":"None"}
--   Expected: 400 Bad Request. Verify live in Postman (Collection Request #12). Restful-booker is known to accept inverted dates with 200 OK.
--
-- Comparison 2 (Negative / Zero Total Price - Anomaly A2):
--   POST https://restful-booker.herokuapp.com/booking
--   Body: {"firstname":"Test","lastname":"Price","totalprice":-500,"depositpaid":true,"bookingdates":{"checkin":"2026-03-10","checkout":"2026-03-12"},"additionalneeds":"None"}
--   Expected: 400 Bad Request. Verify live in Postman (Collection Request #13).

-- ----------------------------------------------------------------------------
-- SECTION 4: MOST SERIOUS DATA PROBLEM (BUG REPORT SUMMARY)
-- ----------------------------------------------------------------------------
-- Title: [DATA] Overlapping confirmed bookings allowed on Room 101 (id=1) + duplicate captured payment on Booking 2
-- Evidence Queries: A5 (returns bookings 1 & 2 overlapping 2026-03-12..2026-03-14 on room_id=1) and A11 (returns 2 identical 7500 charges on booking_id=2).
-- Impact: Critical (P0) operational failure (two guests arrive for the same room on 2026-03-12/13) and direct financial overcharge (Meera Nair charged 15000 instead of 7500).
