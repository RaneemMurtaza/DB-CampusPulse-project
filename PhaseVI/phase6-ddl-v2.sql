DROP TABLE IF EXISTS Event_Feedback CASCADE;
DROP TABLE IF EXISTS Expense CASCADE;
DROP TABLE IF EXISTS Budget_Allocation CASCADE;
DROP TABLE IF EXISTS Event_Registration CASCADE;
DROP TABLE IF EXISTS Venue_Booking CASCADE;
DROP TABLE IF EXISTS Event CASCADE;
DROP TABLE IF EXISTS Venue CASCADE;
DROP TABLE IF EXISTS Society_Membership CASCADE;
DROP TABLE IF EXISTS Society CASCADE;
DROP TABLE IF EXISTS Student CASCADE;
DROP TABLE IF EXISTS Faculty_Advisor CASCADE;
DROP TABLE IF EXISTS "User" CASCADE;

CREATE TABLE "User" (
    user_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    university_email VARCHAR(120) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    account_role VARCHAR(20) NOT NULL CHECK (account_role IN ('student', 'faculty_advisor')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE TABLE Faculty_Advisor (
    advisor_id INT PRIMARY KEY,
    employee_code VARCHAR(20) UNIQUE NOT NULL,
    designation VARCHAR(50) NOT NULL,
    department VARCHAR(80) NOT NULL,
    office_room VARCHAR(30) DEFAULT 'TBD' NOT NULL,
    CONSTRAINT fk_advisor_user FOREIGN KEY (advisor_id)
        REFERENCES "User"(user_id) ON DELETE CASCADE
);

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    roll_number VARCHAR(20) UNIQUE NOT NULL,
    department VARCHAR(80) NOT NULL,
    current_semester INT NOT NULL CHECK (current_semester BETWEEN 1 AND 8),
    phone_numbers TEXT[] DEFAULT ARRAY[]::TEXT[],
    CONSTRAINT fk_student_user FOREIGN KEY (student_id)
        REFERENCES "User"(user_id) ON DELETE CASCADE
);

CREATE TABLE Society (
    society_id SERIAL PRIMARY KEY,
    advisor_id INT NOT NULL,
    society_name VARCHAR(100) UNIQUE NOT NULL,
    category VARCHAR(50) NOT NULL,
    founded_date DATE DEFAULT CURRENT_DATE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE NOT NULL,
    CONSTRAINT fk_society_advisor FOREIGN KEY (advisor_id)
        REFERENCES Faculty_Advisor(advisor_id) ON DELETE RESTRICT
);

CREATE TABLE Society_Membership (
    student_id INT NOT NULL,
    society_id INT NOT NULL,
    role_title VARCHAR(50) DEFAULT 'Member' NOT NULL,
    joined_date DATE DEFAULT CURRENT_DATE NOT NULL,
    membership_status VARCHAR(20) DEFAULT 'Active' NOT NULL
        CHECK (membership_status IN ('Active', 'Inactive', 'Alumni')),
    PRIMARY KEY (student_id, society_id),
    CONSTRAINT fk_membership_student FOREIGN KEY (student_id)
        REFERENCES Student(student_id) ON DELETE CASCADE,
    CONSTRAINT fk_membership_society FOREIGN KEY (society_id)
        REFERENCES Society(society_id) ON DELETE CASCADE
);

CREATE TABLE Venue (
    venue_id SERIAL PRIMARY KEY,
    venue_name VARCHAR(100) UNIQUE NOT NULL,
    building_name VARCHAR(80) NOT NULL,
    seating_capacity INT NOT NULL CHECK (seating_capacity > 0),
    has_multimedia BOOLEAN DEFAULT FALSE NOT NULL
);

CREATE TABLE Event (
    event_id SERIAL PRIMARY KEY,
    society_id INT NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    event_description TEXT DEFAULT 'Campus society event',
    event_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    max_participants INT DEFAULT 100 NOT NULL CHECK (max_participants > 0),
    approval_status VARCHAR(20) DEFAULT 'Pending' NOT NULL
        CHECK (approval_status IN ('Pending', 'Approved', 'Rejected', 'Completed')),
    CONSTRAINT chk_event_time CHECK (end_time > start_time),
    CONSTRAINT fk_event_society FOREIGN KEY (society_id)
        REFERENCES Society(society_id) ON DELETE CASCADE
);

CREATE TABLE Venue_Booking (
    booking_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    venue_id INT NOT NULL,
    booking_status VARCHAR(20) DEFAULT 'Pending' NOT NULL
        CHECK (booking_status IN ('Confirmed', 'Pending', 'Cancelled')),
    booked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_booking_event FOREIGN KEY (event_id)
        REFERENCES Event(event_id) ON DELETE CASCADE,
    CONSTRAINT fk_booking_venue FOREIGN KEY (venue_id)
        REFERENCES Venue(venue_id) ON DELETE RESTRICT
);

CREATE TABLE Event_Registration (
    event_id INT NOT NULL,
    student_id INT NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    attendance_status VARCHAR(20) DEFAULT 'Registered' NOT NULL
        CHECK (attendance_status IN ('Registered', 'Attended', 'Absent', 'Cancelled')),
    PRIMARY KEY (event_id, student_id),
    CONSTRAINT fk_reg_event FOREIGN KEY (event_id)
        REFERENCES Event(event_id) ON DELETE CASCADE,
    CONSTRAINT fk_reg_student FOREIGN KEY (student_id)
        REFERENCES Student(student_id) ON DELETE CASCADE
);

CREATE TABLE Budget_Allocation (
    allocation_id SERIAL PRIMARY KEY,
    event_id INT UNIQUE NOT NULL,
    approved_by INT NOT NULL,
    allocated_amount NUMERIC(10, 2) DEFAULT 0.00 NOT NULL CHECK (allocated_amount >= 0),
    approved_date DATE DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT fk_budget_event FOREIGN KEY (event_id)
        REFERENCES Event(event_id) ON DELETE CASCADE,
    CONSTRAINT fk_budget_advisor FOREIGN KEY (approved_by)
        REFERENCES Faculty_Advisor(advisor_id) ON DELETE RESTRICT
);

CREATE TABLE Expense (
    expense_id INT NOT NULL,
    event_id INT NOT NULL,
    item_description VARCHAR(150) NOT NULL,
    amount_spent NUMERIC(10, 2) NOT NULL CHECK (amount_spent > 0),
    receipt_number VARCHAR(50) UNIQUE NOT NULL,
    expense_date DATE DEFAULT CURRENT_DATE NOT NULL,
    PRIMARY KEY (event_id, expense_id),
    CONSTRAINT fk_expense_event FOREIGN KEY (event_id)
        REFERENCES Event(event_id) ON DELETE CASCADE
);

CREATE TABLE Event_Feedback (
    feedback_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    student_id INT NOT NULL,
    rating_score INT NOT NULL CHECK (rating_score BETWEEN 1 AND 5),
    comments TEXT DEFAULT '',
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT uq_feedback_student_event UNIQUE (event_id, student_id),
    CONSTRAINT fk_feedback_event FOREIGN KEY (event_id)
        REFERENCES Event(event_id) ON DELETE CASCADE,
    CONSTRAINT fk_feedback_student FOREIGN KEY (student_id)
        REFERENCES Student(student_id) ON DELETE CASCADE
);
