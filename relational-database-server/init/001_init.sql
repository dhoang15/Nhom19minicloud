CREATE DATABASE IF NOT EXISTS studentdb
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE studentdb;

CREATE TABLE IF NOT EXISTS students (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_id VARCHAR(10) NOT NULL UNIQUE,
    fullname VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    major VARCHAR(50) NOT NULL,
    gpa DECIMAL(3, 2) NOT NULL
);

-- Synthetic local-only demo records; do not insert real student personal data.
INSERT INTO students (student_id, fullname, dob, major, gpa) VALUES
    ('SV001', 'Demo Student 01', '2000-01-01', 'Information Technology', 3.20),
    ('SV002', 'Demo Student 02', '2000-01-02', 'Information Technology', 3.40),
    ('SV003', 'Demo Student 03', '2000-01-03', 'Information Technology', 3.60),
    ('SV004', 'Demo Student 04', '2000-01-04', 'Computer Science', 3.00),
    ('SV005', 'Demo Student 05', '2000-01-05', 'Computer Science', 3.30)
ON DUPLICATE KEY UPDATE
    fullname = VALUES(fullname),
    dob = VALUES(dob),
    major = VALUES(major),
    gpa = VALUES(gpa);