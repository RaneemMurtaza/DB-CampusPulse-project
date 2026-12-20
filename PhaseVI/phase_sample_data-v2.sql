truncate table
  event_feedback, expense, budget_allocation, event_registration,
  venue_booking, event, venue, society_membership, society,
  student, faculty_advisor, "User"
restart identity cascade;

-- 1. Users: 15 Advisors (1..15) + 45 Students (16..60) = 60 rows
insert into "User" (first_name, last_name, university_email, password_hash, account_role, created_at)
select
  (array['Kamran','Sadia','Tariq','Ayesha','Nadeem','Farah','Zafar','Hina','Bilal','Rubina'])[((gs - 1) % 10) + 1],
  (array['Malik','Qureshi','Mahmood','Siddiqui','Chaudhry','Javed','Iqbal','Riaz','Butt','Mirza'])[((gs - 1) % 10) + 1],
  case
    when gs <= 15 then 'advisor' || gs || '@pucit.edu.pk'
    when ((gs - 16) % 4) = 0 then lower('BCSF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')) || '@pucit.edu.pk'
    when ((gs - 16) % 4) = 1 then lower('BSEF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')) || '@pucit.edu.pk'
    when ((gs - 16) % 4) = 2 then lower('BITF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')) || '@pucit.edu.pk'
    else lower('BAIF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')) || '@pucit.edu.pk'
  end,
  'CampusPass' || lpad(gs::text, 2, '0'),
  case when gs <= 15 then 'faculty_advisor' else 'student' end,
  timestamp '2026-08-15 09:00:00' + ((gs - 1) || ' hours')::interval
from generate_series(1, 60) as gs;

-- 2. Faculty Advisors: 15 rows (IDs 1..15)
insert into faculty_advisor (advisor_id, employee_code, designation, department, office_room)
select
  gs,
  'EMP-' || lpad(gs::text, 4, '0'),
  (array['Professor','Associate Professor','Assistant Professor','Lecturer'])[((gs - 1) % 4) + 1],
  (array['Computer Science','Software Engineering','Information Technology','Artificial Intelligence'])[((gs - 1) % 4) + 1],
  'Room-' || (101 + gs)
from generate_series(1, 15) as gs;

-- 3. Students: 45 rows (IDs 16..60)
insert into student (student_id, roll_number, department, current_semester, phone_numbers)
select
  gs,
  case
    when ((gs - 16) % 4) = 0 then 'BCSF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')
    when ((gs - 16) % 4) = 1 then 'BSEF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')
    when ((gs - 16) % 4) = 2 then 'BITF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')
    else 'BAIF' || (25 - ((gs - 16) % 3)) || 'M' || lpad((gs - 15)::text, 3, '0')
  end,
  (array['Computer Science','Software Engineering','Information Technology','Artificial Intelligence'])[((gs - 16) % 4) + 1],
  case
    when (25 - ((gs - 16) % 3)) = 25 then 3
    when (25 - ((gs - 16) % 3)) = 24 then 5
    else 7
  end,
  array['0300' || lpad((1000000 + gs)::text, 7, '0')]
from generate_series(16, 60) as gs;

-- 4. Societies: 30 rows (IDs 1..30)
insert into society (advisor_id, society_name, category, founded_date, is_active)
select
  ((gs - 1) % 15) + 1,
  (array[
    'Sports Society',
    'Debating Society',
    'Urdu Literary Society',
    'English Literary Society',
    'Robotics Society',
    'Pioneers Media Society',
    'Qira''at Society',
    'PUCIT ACM Chapter',
    'IEEE Student Branch',
    'AI & ML Society',
    'Cyber Security Society',
    'Web Dev Guild',
    'Game Dev Society',
    'Data & Analytics Club',
    'Open Source Club',
    'Dramatics Club',
    'Photography Society',
    'Fine Arts Society',
    'Calligraphy Society',
    'Music & Qawali Society',
    'Badminton Club',
    'Cricket Society',
    'Football Society',
    'Table Tennis Club',
    'Chess Society',
    'Naat Society',
    'Islamic Studies Society',
    'Quran Recitation Circle',
    'Seerat Society',
    'Entrepreneurship Society'
  ])[gs],
  (array[
    'Sports',
    'Literary & Debates',
    'Literary & Debates',
    'Literary & Debates',
    'Technical',
    'Arts & Culture',
    'Qira''at & Naat',
    'Technical',
    'Technical',
    'Technical',
    'Technical',
    'Technical',
    'Technical',
    'Technical',
    'Technical',
    'Arts & Culture',
    'Arts & Culture',
    'Arts & Culture',
    'Arts & Culture',
    'Arts & Culture',
    'Sports',
    'Sports',
    'Sports',
    'Sports',
    'Sports',
    'Qira''at & Naat',
    'Qira''at & Naat',
    'Qira''at & Naat',
    'Qira''at & Naat',
    'Technical'
  ])[gs],
  date '2016-02-01' + ((gs * 35) || ' days')::interval,
  true
from generate_series(1, 30) as gs;

-- 5. Society_Membership: 45 unique rows
insert into society_membership (student_id, society_id, role_title, joined_date, membership_status)
select
  16 + ((gs - 1) % 45),
  ((gs - 1) % 30) + 1,
  (array['President','General Secretary','Media Head','Event Coordinator','Member'])[((gs - 1) % 5) + 1],
  date '2026-09-01' + ((gs % 20) || ' days')::interval,
  'Active'
from generate_series(1, 45) as gs;

-- 6. Venues: 30 rows (IDs 1..30) kept under Main Lab, Old Seminar Hall, Senate Hall, Lawn
insert into venue (venue_name, building_name, seating_capacity, has_multimedia)
select
  (array[
    'Main Lab',
    'Old Seminar Hall',
    'Senate Hall',
    'Lawn',
    'Main Lab 2',
    'Main Lab 3',
    'Main Lab 4',
    'Main Lab 5',
    'Main Lab 6',
    'Main Lab 7',
    'Main Lab 8',
    'Old Seminar Hall - Block A',
    'Old Seminar Hall - Block B',
    'Old Seminar Hall - Wing 1',
    'Old Seminar Hall - Wing 2',
    'Old Seminar Hall - Section C',
    'Old Seminar Hall - Section D',
    'Old Seminar Hall - Annex 1',
    'Senate Hall - Main',
    'Senate Hall - Gallery A',
    'Senate Hall - Gallery B',
    'Senate Hall - East',
    'Senate Hall - West',
    'Senate Hall - Annex',
    'Senate Hall - Upper Deck',
    'Lawn - Central',
    'Lawn - East Wing',
    'Lawn - West Wing',
    'Lawn - North',
    'Lawn - South'
  ])[gs],
  case
    when gs in (1,5,6,7,8,9,10,11) then 'CS Lab Block'
    when gs in (2,12,13,14,15,16,17,18) then 'Old Campus Seminar Block'
    when gs in (3,19,20,21,22,23,24,25) then 'Main Administration Wing'
    else 'Central Campus Ground'
  end,
  case
    when gs in (4,26,27,28,29,30) then 500
    when gs in (3,19,20,21,22,23,24,25) then 250
    when gs in (2,12,13,14,15,16,17,18) then 180
    else 80
  end,
  case
    when gs in (4,26,27,28,29,30) then false
    else true
  end
from generate_series(1, 30) as gs;

-- 7. Events: 40 rows (IDs 1..40)
insert into event (society_id, event_title, event_description, event_date, start_time, end_time, max_participants, approval_status)
select
  ((gs - 1) % 30) + 1,
  case
    when gs = 1 then 'Sports Day'
    when gs = 2 then 'Iqbal Day'
    when gs = 3 then 'Quaid Day'
    when gs = 4 then 'Qawali Night'
    when gs = 5 then 'Guest Speaker Session'
    when gs = 6 then 'Project Exhibition'
    when gs = 7 then 'PUCON'
    when gs % 7 = 1 then 'Sports Day ' || (gs / 7 + 1)
    when gs % 7 = 2 then 'Iqbal Day Seminar ' || (gs / 7 + 1)
    when gs % 7 = 3 then 'Quaid Day Tribute ' || (gs / 7 + 1)
    when gs % 7 = 4 then 'Qawali Night ' || (gs / 7 + 1)
    when gs % 7 = 5 then 'Guest Speaker Session ' || (gs / 7 + 1)
    when gs % 7 = 6 then 'Project Exhibition ' || (gs / 7 + 1)
    else 'PUCON Session ' || (gs / 7)
  end,
  case
    when gs % 7 = 1 then 'Annual inter-department athletics, cricket, and indoor sports competitions.'
    when gs % 7 = 2 then 'Poetry recitation, speeches, and tribute celebrating Allama Iqbal.'
    when gs % 7 = 3 then 'Commemorating Quaid-e-Azam Muhammad Ali Jinnah with talks and displays.'
    when gs % 7 = 4 then 'Evening traditional Qawali musical performance in the campus lawn.'
    when gs % 7 = 5 then 'Industry expert guest speaker session held in the seminar hall.'
    when gs % 7 = 6 then 'Showcase of student software, AI, and engineering projects.'
    else 'PUCIT annual tech competition featuring coding, robotics, and gaming.'
  end,
  case
    when gs = 2 then date '2026-11-09'
    when gs = 3 then date '2026-12-25'
    else date '2026-10-01' + (gs || ' days')::interval
  end,
  case when gs % 7 = 4 then time '18:00:00' else time '10:00:00' end,
  case when gs % 7 = 4 then time '21:30:00' else time '13:00:00' end,
  case when gs % 7 = 4 then 400 else 150 end,
  (array['Approved','Completed','Pending'])[((gs - 1) % 3) + 1]
from generate_series(1, 40) as gs;

-- 8. Venue_Booking: 35 rows (event_id 1..35; Lawn used ONLY for Qawali Night events)
insert into venue_booking (event_id, venue_id, booking_status, booked_at)
select
  gs,
  case
    when gs % 7 = 4 then 4
    when gs % 7 = 5 then 2
    when gs % 7 in (2, 3) then 3
    else 1
  end,
  'Confirmed',
  timestamp '2026-09-20 10:00:00' + (gs || ' hours')::interval
from generate_series(1, 35) as gs;

-- 9. Budget_Allocation: 35 rows (event_id 1..35 unique, approved_by 1..15)
insert into budget_allocation (event_id, approved_by, allocated_amount, approved_date)
select
  gs,
  ((gs - 1) % 15) + 1,
  25000.00 + (gs * 1000.00),
  date '2026-09-25' + ((gs % 15) || ' days')::interval
from generate_series(1, 35) as gs;

-- 10. Expense: 45 rows (event_id 1..35, expense_id unique per event_id)
insert into expense (expense_id, event_id, item_description, amount_spent, receipt_number, expense_date)
select
  ((gs - 1) / 35) + 1,
  ((gs - 1) % 35) + 1,
  (array['Banners & Standees','Refreshments','Sound & Mic','Printing & Kits'])[((gs - 1) % 4) + 1],
  2000.00 + (gs * 200.00),
  'REC-2026-' || lpad(gs::text, 4, '0'),
  date '2026-10-02' + ((gs % 25) || ' days')::interval
from generate_series(1, 45) as gs;

-- 11. Event_Registration: 520 UNIQUE rows (40 events x 13 students = 520 pairs)
insert into event_registration (event_id, student_id, registered_at, attendance_status)
select
  e.event_id,
  s.student_id,
  timestamp '2026-09-28 09:00:00' + ((row_number() over (order by e.event_id, s.student_id)) || ' minutes')::interval,
  case when (row_number() over (order by e.event_id, s.student_id)) % 3 = 0 then 'Attended' else 'Registered' end
from (
  select event_id from event order by event_id limit 40
) as e
cross join (
  select student_id from student order by student_id limit 13
) as s;

-- 12. Event_Feedback: 40 unique rows
insert into event_feedback (event_id, student_id, rating_score, comments, submitted_at)
select
  gs,
  16 + ((gs - 1) % 45),
  3 + (gs % 3),
  'Great experience at event #' || gs,
  timestamp '2026-10-05 14:00:00' + (gs || ' hours')::interval
from generate_series(1, 40) as gs;

-- Row count check across all 12 tables
select 'User' as table_name, count(*) as row_count from "User"
union all select 'Faculty_Advisor', count(*) from faculty_advisor
union all select 'Student', count(*) from student
union all select 'Society', count(*) from society
union all select 'Society_Membership', count(*) from society_membership
union all select 'Venue', count(*) from venue
union all select 'Event', count(*) from event
union all select 'Venue_Booking', count(*) from venue_booking
union all select 'Budget_Allocation', count(*) from budget_allocation
union all select 'Expense', count(*) from expense
union all select 'Event_Registration', count(*) from event_registration
union all select 'Event_Feedback', count(*) from event_feedback
order by table_name;
