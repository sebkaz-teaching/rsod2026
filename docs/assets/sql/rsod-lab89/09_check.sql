-- Execute queries separately to inspect each result.
SELECT 'members' AS table_name, COUNT(*) AS row_count FROM rental_lab.members
UNION ALL SELECT 'equipment', COUNT(*) FROM rental_lab.equipment
UNION ALL SELECT 'loans', COUNT(*) FROM rental_lab.loans;
SELECT * FROM rental_lab.members ORDER BY member_id;
SELECT * FROM rental_lab.equipment ORDER BY equipment_id;
SELECT * FROM rental_lab.loans ORDER BY loan_id;
