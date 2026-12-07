-- Run once after creating your three ERD tables. No definitions are replaced.
BEGIN;
INSERT INTO rental_design.members VALUES
(1, 'Anna'), (2, 'Jan'), (3, 'Ola'), (4, 'Adam');
INSERT INTO rental_design.equipment VALUES
(1, 'Camera', 'CAM-01', 40.00), (2, 'Tripod', 'TRI-01', 10.00),
(3, 'Projector', 'PRO-01', 60.00), (4, 'Recorder', 'REC-01', 25.00),
(5, 'Light', 'LIG-01', 15.00);
INSERT INTO rental_design.loans VALUES
(101, 1, 1, '2026-12-01', '2026-12-03', '2026-12-03'),
(102, 2, 1, '2026-12-05', '2026-12-08', NULL),
(103, 1, 2, '2026-12-04', '2026-12-06', NULL),
(104, 3, 3, '2026-12-02', '2026-12-04', '2026-12-05'),
(105, 2, 4, '2026-12-06', '2026-12-09', NULL);
COMMIT;
