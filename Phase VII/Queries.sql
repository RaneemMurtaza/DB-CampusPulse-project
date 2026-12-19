-- CampusPulse (Group 16)
-- Phase 7 Queries
--Raneem Murtaza (BCSF25M019)
-- Noor Fatima (BCSF25M035)

-- Multi-table JOINs

-- Q1: Events with hosting society and faculty advisor
SELECT e.event_id, e.event_title, s.society_name, u.first_name || ' ' || u.last_name AS advisor_name, fa.department
FROM Event e
JOIN Society s ON e.society_id = s.society_id
JOIN Faculty_Advisor fa ON s.advisor_id = fa.advisor_id
JOIN "User" u ON fa.advisor_id = u.user_id;

-- Q2: All societies with their events and booked venues
SELECT s.society_name, e.event_title, v.venue_name, vb.booking_status
FROM Society s
LEFT JOIN Event e ON s.society_id = e.society_id
LEFT JOIN Venue_Booking vb ON e.event_id = vb.event_id
LEFT JOIN Venue v ON vb.venue_id = v.venue_id;

-- Q3: Event registrations with student, society, and venue details
SELECT u.first_name || ' ' || u.last_name AS student_name, st.roll_number, e.event_title, s.society_name, v.venue_name
FROM Event_Registration er
JOIN Student st ON er.student_id = st.student_id
JOIN "User" u ON st.student_id = u.user_id
JOIN Event e ON er.event_id = e.event_id
JOIN Society s ON e.society_id = s.society_id
LEFT JOIN Venue_Booking vb ON e.event_id = vb.event_id
LEFT JOIN Venue v ON vb.venue_id = v.venue_id;

-- Q4: Events with budget allocations and expenses
SELECT e.event_title, s.society_name, ba.allocated_amount, ex.item_description, ex.amount_spent
FROM Event e
JOIN Society s ON e.society_id = s.society_id
LEFT JOIN Budget_Allocation ba ON e.event_id = ba.event_id
LEFT JOIN Expense ex ON e.event_id = ex.event_id;

-- Q5: All societies and venues comparison (matched and unmatched)
SELECT s.society_name, v.venue_name, vb.booking_status
FROM Society s
FULL OUTER JOIN Event e ON s.society_id = e.society_id
FULL OUTER JOIN Venue_Booking vb ON e.event_id = vb.event_id
FULL OUTER JOIN Venue v ON vb.venue_id = v.venue_id;


-- GROUP BY & HAVING

-- Q6: Societies with total allocated budget over 50,000
SELECT s.society_id, s.society_name, SUM(ba.allocated_amount) AS total_budget
FROM Budget_Allocation ba
JOIN Event e ON ba.event_id = e.event_id
JOIN Society s ON e.society_id = s.society_id
GROUP BY s.society_id, s.society_name
HAVING SUM(ba.allocated_amount) > 50000;

-- Q7: Events with avg rating >= 3.0 and at least 5 reviews
SELECT e.event_id, e.event_title, COUNT(ef.feedback_id) AS total_reviews, ROUND(AVG(ef.rating_score), 2) AS avg_rating
FROM Event_Feedback ef
JOIN Event e ON ef.event_id = e.event_id
GROUP BY e.event_id, e.event_title
HAVING COUNT(ef.feedback_id) >= 1 AND AVG(ef.rating_score) >= 3.0;

-- Q8 : Societies with at least 2 members
SELECT s.society_id, s.society_name, COUNT(sm.student_id) AS member_count
FROM Society s
JOIN Society_Membership sm ON s.society_id = sm.society_id
GROUP BY s.society_id, s.society_name
HAVING COUNT(sm.student_id) >= 2;

-- Subqueries

-- Q9: Events that have received a budget allocation
SELECT event_id, event_title, society_id
FROM Event
WHERE event_id IN (
    SELECT event_id
    FROM Budget_Allocation
    WHERE allocated_amount > 0
);

-- Q10 (Subquery): Events that have at least one high feedback rating (4 or 5)
SELECT event_id, event_title, approval_status
FROM Event
WHERE event_id IN (
    SELECT event_id
    FROM Event_Feedback
    WHERE rating_score >= 4
);

-- Q11 (Correlated Subquery): Events that have an expense above 5000
SELECT e.event_id, e.event_title
FROM Event e
WHERE EXISTS (
    SELECT 1
    FROM Expense ex
    WHERE ex.event_id = e.event_id
      AND ex.amount_spent > 5000
);


-- Set Operations

-- Q12: Students in Society_Membership or Event_Registration
SELECT student_id FROM Society_Membership
UNION
SELECT student_id FROM Event_Registration;

-- Q13: Students in both Society_Membership and Event_Registration
SELECT student_id FROM Society_Membership
INTERSECT
SELECT student_id FROM Event_Registration;