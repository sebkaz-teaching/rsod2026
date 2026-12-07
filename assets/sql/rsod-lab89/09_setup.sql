-- Independent lab 9 dataset. Existing schemas are never overwritten.
BEGIN;
CREATE SCHEMA rental_lab;
CREATE TABLE rental_lab.members (
    member_id integer PRIMARY KEY,
    member_name text NOT NULL
);
CREATE TABLE rental_lab.equipment (
    equipment_id integer PRIMARY KEY,
    equipment_name text NOT NULL,
    serial_no text NOT NULL UNIQUE,
    daily_fee numeric(10,2) NOT NULL CHECK (daily_fee >= 0)
);
CREATE TABLE rental_lab.loans (
    loan_id integer PRIMARY KEY,
    member_id integer NOT NULL REFERENCES rental_lab.members(member_id),
    equipment_id integer NOT NULL REFERENCES rental_lab.equipment(equipment_id),
    start_date date NOT NULL,
    due_date date NOT NULL,
    returned_date date,
    CHECK (due_date >= start_date),
    CHECK (returned_date IS NULL OR returned_date >= start_date)
);
INSERT INTO rental_lab.members VALUES
(1, 'Anna'), (2, 'Jan'), (3, 'Ola'), (4, 'Adam');
INSERT INTO rental_lab.equipment VALUES
(1, 'Camera', 'CAM-01', 40.00), (2, 'Tripod', 'TRI-01', 10.00),
(3, 'Projector', 'PRO-01', 60.00), (4, 'Recorder', 'REC-01', 25.00),
(5, 'Light', 'LIG-01', 15.00);
INSERT INTO rental_lab.loans VALUES
(101, 1, 1, '2026-12-01', '2026-12-03', '2026-12-03'),
(102, 2, 1, '2026-12-05', '2026-12-08', NULL),
(103, 1, 2, '2026-12-04', '2026-12-06', NULL),
(104, 3, 3, '2026-12-02', '2026-12-04', '2026-12-05'),
(105, 2, 4, '2026-12-06', '2026-12-09', NULL);
COMMIT;
