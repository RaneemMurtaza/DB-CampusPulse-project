TRUNCATE TABLE
  Event_Feedback, Expense, Budget_Allocation, Event_Registration,
  Venue_Booking, Event, Venue, Society_Membership, Society,
  Student, Faculty_Advisor, "User"
RESTART IDENTITY CASCADE;

-- 1. Users: 15 Advisors (1..15) + 45 Students (16..60) = 60 rows
INSERT INTO "User" (first_name, last_name, university_email, password_hash, account_role, created_at)
SELECT
  (ARRAY['Kamran','Sadia','Tariq','Ayesha','Nadeem','Farah','Zafar','Hina','Bilal','Rubina'])[((gs - 1) % 10) + 1],
  (ARRAY['Malik','Qureshi','Mahmood','Siddiqui','Chaudhry','Javed','Iqbal','Riaz','Butt','Mirza'])[((gs - 1) % 10) + 1],
  CASE
    WHEN gs <= 15 THEN 'advisor' || gs || '@pucit.edu.pk'
    WHEN gs = 16 THEN 'bcsf25m035@pucit.edu.pk'
    WHEN gs = 17 THEN 'bcsf25m019@pucit.edu.pk'
    ELSE 'bcsf25m' || LPAD((gs + 100)::TEXT, 3, '0') || '@pucit.edu.pk'
  END,
  MD5('campus_pulse_pass_' || gs::TEXT),
  CASE WHEN gs <= 15 THEN 'faculty_advisor' ELSE 'student' END,
  TIMESTAMP '2026-08-15 09:00:00' + ((gs - 1) || ' hours')::INTERVAL
FROM generate_series(1, 60) AS gs;

-- 2. Faculty Advisors: 15 rows (IDs 1..15)
INSERT INTO Faculty_Advisor (advisor_id, employee_code, designation, department, office_room)
SELECT
  gs,
  'EMP-' || LPAD(gs::TEXT, 4, '0'),
  (ARRAY['Professor','Associate Professor','Assistant Professor','Lecturer'])[((gs - 1) % 4) + 1],
  (ARRAY['Computer Science','Software Engineering','Information Technology'])[((gs - 1) % 3) + 1],
  'Room-' || (101 + gs)
FROM generate_series(1, 15) AS gs;

-- 3. Students: 45 rows (IDs 16..60)
INSERT INTO Student (student_id, roll_number, department, current_semester, phone_numbers)
SELECT
  gs,
  CASE
    WHEN gs = 16 THEN 'BCSF25M035'
    WHEN gs = 17 THEN 'BCSF25M019'
    ELSE 'BCSF25M' || LPAD((gs + 100)::TEXT, 3, '0')
  END,
  (ARRAY['Computer Science','Software Engineering','Data Science'])[((gs - 1) % 3) + 1],
  3,
  ARRAY['0300' || LPAD((1000000 + gs)::TEXT, 7, '0')]
FROM generate_series(16, 60) AS gs;

-- 4. Societies: 30 rows (IDs 1..30)
INSERT INTO Society (advisor_id, society_name, category, founded_date, is_active)
SELECT
  ((gs - 1) % 15) + 1,
  'Campus Society ' || gs,
  (ARRAY['Technical','Literary & Debating','Arts & Culture','Sports','Social Welfare'])[((gs - 1) % 5) + 1],
  DATE '2016-02-01' + ((gs * 35) || ' days')::INTERVAL,
  TRUE
FROM generate_series(1, 30) AS gs;

-- 5. Society_Membership: 45 unique rows (15 events/students spread across 30 societies)
INSERT INTO Society_Membership (student_id, society_id, role_title, joined_date, membership_status)
SELECT
  16 + ((gs - 1) % 45),
  ((gs - 1) % 30) + 1,
  (ARRAY['President','General Secretary','Media Head','Event Coordinator','Member'])[((gs - 1) % 5) + 1],
  DATE '2026-09-01' + ((gs % 20) || ' days')::INTERVAL,
  'Active'
FROM generate_series(1, 45) AS gs;

-- 6. Venues: 30 rows (IDs 1..30)
INSERT INTO Venue (venue_name, building_name, seating_capacity, has_multimedia)
SELECT
  'Venue Hall ' || gs,
  (ARRAY['Main Campus Block','New Campus CS Block','Auditorium Wing','Seminar Block'])[((gs - 1) % 4) + 1],
  60 + (gs * 10),
  (gs % 2 = 0)
FROM generate_series(1, 30) AS gs;

-- 7. Events: 40 rows (IDs 1..40, referencing society_id 1..30)
INSERT INTO Event (society_id, event_title, event_description, event_date, start_time, end_time, max_participants, approval_status)
SELECT
  ((gs - 1) % 30) + 1,
  'Campus Event #' || gs,
  'Society workshop and seminar #' || gs,
  DATE '2026-10-01' + (gs || ' days')::INTERVAL,
  TIME '10:00:00',
  TIME '13:00:00',
  150,
  (ARRAY['Approved','Completed','Pending'])[((gs - 1) % 3) + 1]
FROM generate_series(1, 40) AS gs;

-- 8. Venue_Booking: 35 rows (event_id 1..35, venue_id always 1..30)
INSERT INTO Venue_Booking (event_id, venue_id, booking_status, booked_at)
SELECT
  gs,
  ((gs - 1) % 30) + 1,
  'Confirmed',
  TIMESTAMP '2026-09-20 10:00:00' + (gs || ' hours')::INTERVAL
FROM generate_series(1, 35) AS gs;

-- 9. Budget_Allocation: 35 rows (event_id 1..35 unique, approved_by 1..15)
INSERT INTO Budget_Allocation (event_id, approved_by, allocated_amount, approved_date)
SELECT
  gs,
  ((gs - 1) % 15) + 1,
  25000.00 + (gs * 1000.00),
  DATE '2026-09-25' + ((gs % 15) || ' days')::INTERVAL
FROM generate_series(1, 35) AS gs;

-- 10. Expense: 45 rows (event_id 1..35, expense_id unique per event_id)
INSERT INTO Expense (expense_id, event_id, item_description, amount_spent, receipt_number, expense_date)
SELECT
  ((gs - 1) / 35) + 1,
  ((gs - 1) % 35) + 1,
  (ARRAY['Banners & Standees','Refreshments','Sound & Mic','Printing & Kits'])[((gs - 1) % 4) + 1],
  2000.00 + (gs * 200.00),
  'REC-2026-' || LPAD(gs::TEXT, 4, '0'),
  DATE '2026-10-02' + ((gs % 25) || ' days')::INTERVAL
FROM generate_series(1, 45) AS gs;

-- 11. Event_Registration: 520 UNIQUE rows (largest table >= 500 rows; 40 events x 13 students = 520 pairs)
INSERT INTO Event_Registration (event_id, student_id, registered_at, attendance_status)
SELECT
  e.event_id,
  s.student_id,
  TIMESTAMP '2026-09-28 09:00:00' + ((ROW_NUMBER() OVER (ORDER BY e.event_id, s.student_id)) || ' minutes')::INTERVAL,
  CASE WHEN (ROW_NUMBER() OVER (ORDER BY e.event_id, s.student_id)) % 3 = 0 THEN 'Attended' ELSE 'Registered' END
FROM (
  SELECT event_id FROM Event ORDER BY event_id LIMIT 40
) AS e
CROSS JOIN (
  SELECT student_id FROM Student ORDER BY student_id LIMIT 13
) AS s;

-- 12. Event_Feedback: 40 unique rows
INSERT INTO Event_Feedback (event_id, student_id, rating_score, comments, submitted_at)
SELECT
  gs,
  16 + ((gs - 1) % 45),
  3 + (gs % 3),
  'Feedback for event #' || gs,
  TIMESTAMP '2026-10-05 14:00:00' + (gs || ' hours')::INTERVAL
FROM generate_series(1, 40) AS gs;

-- Row count check across all 12 tables
SELECT 'User' AS table_name, COUNT(*) AS row_count FROM "User"
UNION ALL SELECT 'Faculty_Advisor', COUNT(*) FROM Faculty_Advisor
UNION ALL SELECT 'Student', COUNT(*) FROM Student
UNION ALL SELECT 'Society', COUNT(*) FROM Society
UNION ALL SELECT 'Society_Membership', COUNT(*) FROM Society_Membership
UNION ALL SELECT 'Venue', COUNT(*) FROM Venue
UNION ALL SELECT 'Event', COUNT(*) FROM Event
UNION ALL SELECT 'Venue_Booking', COUNT(*) FROM Venue_Booking
UNION ALL SELECT 'Budget_Allocation', COUNT(*) FROM Budget_Allocation
UNION ALL SELECT 'Expense', COUNT(*) FROM Expense
UNION ALL SELECT 'Event_Registration', COUNT(*) FROM Event_Registration
UNION ALL SELECT 'Event_Feedback', COUNT(*) FROM Event_Feedback
ORDER BY table_name;