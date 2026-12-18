-- CareTrack | Assisted Living Management System
-- Database: SQLite
-- All people and records are fictional.
-- Run this script in a new, empty database.

PRAGMA foreign_keys = ON;

-- PHASE 2: DDL
CREATE TABLE residents (
    resident_id INTEGER NOT NULL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    admission_date DATE NOT NULL
);

CREATE TABLE caregivers (
    caregiver_id INTEGER NOT NULL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    job_title VARCHAR(60) NOT NULL
);

CREATE TABLE services (
    service_id INTEGER NOT NULL PRIMARY KEY,
    service_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE appointments (
    appointment_id INTEGER NOT NULL PRIMARY KEY,
    resident_id INTEGER NOT NULL,
    caregiver_id INTEGER NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status VARCHAR(15) NOT NULL
        CHECK (status IN ('Scheduled', 'Completed', 'Cancelled')),
    FOREIGN KEY (resident_id) REFERENCES residents(resident_id),
    FOREIGN KEY (caregiver_id) REFERENCES caregivers(caregiver_id)
);

CREATE TABLE appointment_services (
    appointment_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    PRIMARY KEY (appointment_id, service_id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
    FOREIGN KEY (service_id) REFERENCES services(service_id)
);

-- PHASE 3: DML / sample data
INSERT INTO residents (resident_id, first_name, last_name, admission_date) VALUES
    (1, 'Margaret', 'Wilson', '2025-05-14'),
    (2, 'Robert', 'Johnson', '2025-07-21'),
    (3, 'Helen', 'Davis', '2026-01-08'),
    (4, 'James', 'Brown', '2026-03-19'),
    (5, 'Evelyn', 'Clark', '2026-06-03');

INSERT INTO caregivers (caregiver_id, first_name, last_name, job_title) VALUES
    (1, 'Alicia', 'Reed', 'Medication Technician'),
    (2, 'Marcus', 'Lee', 'Care Assistant'),
    (3, 'Nina', 'Patel', 'Care Assistant'),
    (4, 'Jordan', 'Miller', 'Activities Coordinator'),
    (5, 'Sofia', 'Garcia', 'Medication Technician');

INSERT INTO services (service_id, service_name) VALUES
    (1, 'Medication Assistance'),
    (2, 'Mobility Assistance'),
    (3, 'Meal Assistance'),
    (4, 'Wellness Check'),
    (5, 'Recreational Activity');

INSERT INTO appointments (appointment_id, resident_id, caregiver_id,
    appointment_date, appointment_time, status) VALUES
    (1, 1, 1, '2026-12-16', '09:00:00', 'Completed'),
    (2, 2, 2, '2026-12-16', '11:00:00', 'Completed'),
    (3, 3, 3, '2026-12-18', '10:00:00', 'Scheduled'),
    (4, 4, 4, '2026-12-18', '14:00:00', 'Scheduled'),
    (5, 1, 1, '2026-12-19', '09:00:00', 'Scheduled');

INSERT INTO appointment_services (appointment_id, service_id) VALUES
    (1, 1),
    (1, 4),
    (2, 2),
    (2, 3),
    (3, 3),
    (4, 5),
    (5, 1);

-- QUERY 1: How many appointments are assigned to each caregiver?
-- Includes employees with no assignments so managers can distribute work.
SELECT c.first_name, c.last_name,
       COUNT(a.appointment_id) AS total_appointments,
       SUM(CASE WHEN a.status = 'Scheduled' THEN 1 ELSE 0 END) AS scheduled_appointments
FROM caregivers AS c
LEFT JOIN appointments AS a ON c.caregiver_id = a.caregiver_id
GROUP BY c.caregiver_id, c.first_name, c.last_name
ORDER BY total_appointments DESC, c.caregiver_id;

-- QUERY 2: Which residents have scheduled appointments, with whom,
-- and which services are planned?
SELECT r.first_name AS resident_first_name,
       r.last_name AS resident_last_name,
       a.appointment_date, a.appointment_time,
       c.first_name AS caregiver_first_name,
       c.last_name AS caregiver_last_name,
       s.service_name
FROM appointments AS a
JOIN residents AS r ON a.resident_id = r.resident_id
JOIN caregivers AS c ON a.caregiver_id = c.caregiver_id
JOIN appointment_services AS aps ON a.appointment_id = aps.appointment_id
JOIN services AS s ON aps.service_id = s.service_id
WHERE a.status = 'Scheduled'
ORDER BY a.appointment_date, a.appointment_time, s.service_name;

-- QUERY 3: Which services have the greatest demand in non-cancelled
-- appointments, and how many of those appointments are completed?
SELECT s.service_name,
       COUNT(a.appointment_id) AS times_requested,
       SUM(CASE WHEN a.status = 'Completed' THEN 1 ELSE 0 END) AS times_completed
FROM services AS s
LEFT JOIN appointment_services AS aps ON s.service_id = aps.service_id
LEFT JOIN appointments AS a
       ON aps.appointment_id = a.appointment_id AND a.status <> 'Cancelled'
GROUP BY s.service_id, s.service_name
ORDER BY times_requested DESC, s.service_name;
