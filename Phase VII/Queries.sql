-- CampusPulse (Group 16)
-- Phase 7 Queries
-- Raneem Murtaza (BCSF25M019)
-- Noor Fatima (BCSF25M035)
-- Multi-table JOINs
-- Q1: Which university venues are currently unreserved on a specific date (2026-11-09) and time slot (10:00 to 13:00) for a proposed society event?
SELECT v.venue_id, v.venue_name, v.building_name, v.seating_capacity
FROM Venue v
LEFT JOIN Venue_Booking vb ON v.venue_id = vb.venue_id
AND vb.booking_status = 'Confirmed'
AND vb.event_id IN (
SELECT e.event_id
FROM Event e
WHERE e.event_date = '2026-11-09'
AND e.start_time < '13:00:00'
AND e.end_time > '10:00:00'
)
WHERE vb.booking_id IS NULL
ORDER BY v.venue_id;
-- Q2: What is the total approved budget versus actual itemized expenditure for a specific student society (Sports Society) in the current academic term?
SELECT s.society_name, e.event_title, ba.allocated_amount,
COALESCE(SUM(ex.amount_spent), 0) AS total_spent,
ba.allocated_amount - COALESCE(SUM(ex.amount_spent), 0) AS remaining_budget
FROM Society s
JOIN Event e ON s.society_id = e.society_id
JOIN Budget_Allocation ba ON e.event_id = ba.event_id
LEFT JOIN Expense ex ON e.event_id = ex.event_id
WHERE s.society_name = 'Sports Society'
GROUP BY s.society_name, e.event_title, ba.allocated_amount
ORDER BY e.event_title;
-- Q3: Which students hold executive roles (President, General Secretary, Media Head, Event Coordinator) in societies, and what is their verified event attendance history?
SELECT u.first_name, u.last_name, st.roll_number, s.society_name, sm.role_title,
COUNT(er.event_id) AS total_registered,
SUM(CASE WHEN er.attendance_status = 'Attended' THEN 1 ELSE 0 END) AS events_attended
FROM Student st
JOIN "User" u ON st.student_id = u.user_id
JOIN Society_Membership sm ON st.student_id = sm.student_id
JOIN Society s ON sm.society_id = s.society_id
LEFT JOIN Event_Registration er ON st.student_id = er.student_id
WHERE sm.role_title <> 'Member'
GROUP BY u.first_name, u.last_name, st.roll_number, s.society_name, sm.role_title
ORDER BY st.roll_number;
-- Q4: List all approved or completed events along with their organizing society, faculty advisor name, and booked venue.
SELECT e.event_title, e.event_date, s.society_name,
u.first_name || ' ' || u.last_name AS advisor_name,
v.venue_name, vb.booking_status
FROM Event e
JOIN Society s ON e.society_id = s.society_id
JOIN Faculty_Advisor fa ON s.advisor_id = fa.advisor_id
JOIN "User" u ON fa.advisor_id = u.user_id
LEFT JOIN Venue_Booking vb ON e.event_id = vb.event_id
LEFT JOIN Venue v ON vb.venue_id = v.venue_id
WHERE e.approval_status IN ('Approved', 'Completed')
ORDER BY e.event_date, e.event_title;
-- Q5: Show all event feedback along with the event title, organizing society, student roll number, and rating score.
SELECT e.event_title, s.society_name, st.roll_number, ef.rating_score, ef.comments
FROM Event_Feedback ef
JOIN Event e ON ef.event_id = e.event_id
JOIN Society s ON e.society_id = s.society_id
JOIN Student st ON ef.student_id = st.student_id
ORDER BY ef.rating_score DESC, e.event_title;
-- GROUP BY and HAVING
-- Q6: Which societies have received a total approved budget greater than 40000 across their events?
SELECT s.society_name, COUNT(e.event_id) AS total_events, SUM(ba.allocated_amount) AS total_budget
FROM Society s
JOIN Event e ON s.society_id = e.society_id
JOIN Budget_Allocation ba ON e.event_id = ba.event_id
GROUP BY s.society_name
HAVING SUM(ba.allocated_amount) > 40000
ORDER BY total_budget DESC;
-- Q7: Which events have an average feedback rating of 4.0 or higher?
SELECT e.event_title, COUNT(ef.feedback_id) AS feedback_count, ROUND(AVG(ef.rating_score), 2) AS avg_rating
FROM Event e
JOIN Event_Feedback ef ON e.event_id = ef.event_id
GROUP BY e.event_title
HAVING AVG(ef.rating_score) >= 4
ORDER BY avg_rating DESC;
-- Q8: Which venues have been confirmed for more than 3 event bookings?
SELECT v.venue_name, v.building_name, COUNT(vb.booking_id) AS confirmed_bookings
FROM Venue v
JOIN Venue_Booking vb ON v.venue_id = vb.venue_id
WHERE vb.booking_status = 'Confirmed'
GROUP BY v.venue_name, v.building_name
HAVING COUNT(vb.booking_id) > 3
ORDER BY confirmed_bookings DESC;
-- Subqueries
-- Q9: List all events whose allocated budget is higher than the overall average allocated budget.
SELECT e.event_title, ba.allocated_amount
FROM Event e
JOIN Budget_Allocation ba ON e.event_id = ba.event_id
WHERE ba.allocated_amount > (
SELECT AVG(allocated_amount)
FROM Budget_Allocation
)
ORDER BY ba.allocated_amount DESC;
-- Q10: Find the roll numbers and departments of students who attended any Qawali Night event.
SELECT st.roll_number, st.department
FROM Student st
WHERE st.student_id IN (
SELECT er.student_id
FROM Event_Registration er
JOIN Event e ON er.event_id = e.event_id
WHERE e.event_title LIKE 'Qawali Night%'
AND er.attendance_status = 'Attended'
)
ORDER BY st.roll_number;
-- Q11: List event expenses whose amount spent is greater than the average expense amount for that same event (correlated subquery).
SELECT e.event_id, e.event_title, ex.item_description, ex.amount_spent
FROM Event e
JOIN Expense ex ON e.event_id = ex.event_id
WHERE ex.amount_spent > (
SELECT AVG(ex2.amount_spent)
FROM Expense ex2
WHERE ex2.event_id = ex.event_id
)
ORDER BY e.event_id;
-- Set Operations
-- Q12: List the email addresses and roles of all faculty advisors and all students in one directory.
SELECT u.first_name, u.last_name, u.university_email, 'Faculty Advisor' AS role_label
FROM Faculty_Advisor fa
JOIN "User" u ON fa.advisor_id = u.user_id
UNION
SELECT u.first_name, u.last_name, u.university_email, 'Student' AS role_label
FROM Student st
JOIN "User" u ON st.student_id = u.user_id
ORDER BY role_label, first_name;
-- Q13: Find all event IDs that exist in the Event table but have no venue booking yet.
SELECT event_id
FROM Event
EXCEPT
SELECT event_id
FROM Venue_Booking
ORDER BY event_id;
-- Additional Domain Queries
-- Q14: Count how many students belong to each department and batch (semester).
SELECT department, current_semester, COUNT(student_id) AS student_count
FROM Student
GROUP BY department, current_semester
ORDER BY department, current_semester;
-- Q15: Count how many active societies exist under each category.
SELECT category, COUNT(society_id) AS active_societies
FROM Society
WHERE is_active = TRUE
GROUP BY category
ORDER BY active_societies DESC;