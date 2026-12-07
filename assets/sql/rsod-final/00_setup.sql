-- Final assessment dataset. Run once in your own database.
-- No functions or task solutions are included.
BEGIN;
CREATE SCHEMA final_lab;
CREATE TABLE final_lab.trainings (
    training_id integer PRIMARY KEY,
    training_name text NOT NULL,
    capacity integer NOT NULL CHECK (capacity > 0),
    price_per_person numeric(10,2) NOT NULL CHECK (price_per_person >= 0)
);
CREATE TABLE final_lab.participants (
    participant_id integer PRIMARY KEY,
    participant_name text NOT NULL
);
CREATE TABLE final_lab.enrollments (
    enrollment_id integer PRIMARY KEY,
    training_id integer NOT NULL REFERENCES final_lab.trainings(training_id),
    participant_id integer NOT NULL REFERENCES final_lab.participants(participant_id),
    status text NOT NULL CHECK (status IN ('active', 'cancelled')),
    UNIQUE (training_id, participant_id)
);
INSERT INTO final_lab.trainings VALUES
(1, 'SQL Basics', 6, 120.00), (2, 'Data Reporting', 4, 200.00),
(3, 'Model Design', 3, 150.00), (4, 'Database Testing', 2, 180.00),
(5, 'Data Quality', 2, 90.00);
INSERT INTO final_lab.participants VALUES
(1, 'Anna'), (2, 'Jan'), (3, 'Ola'), (4, 'Adam'), (5, 'Ewa'), (6, 'Piotr');
INSERT INTO final_lab.enrollments VALUES
(1, 1, 1, 'active'), (2, 1, 2, 'active'), (3, 1, 3, 'cancelled'),
(4, 2, 1, 'active'), (5, 2, 4, 'active'), (6, 2, 5, 'active'), (7, 2, 6, 'active'),
(8, 3, 2, 'cancelled'), (9, 4, 3, 'active');
COMMIT;
