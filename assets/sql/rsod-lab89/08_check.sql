-- Execute queries separately to inspect each result.
SELECT 'members' AS table_name, COUNT(*) AS row_count FROM rental_design.members
UNION ALL SELECT 'equipment', COUNT(*) FROM rental_design.equipment
UNION ALL SELECT 'loans', COUNT(*) FROM rental_design.loans;
SELECT * FROM rental_design.members ORDER BY member_id;
SELECT * FROM rental_design.equipment ORDER BY equipment_id;
SELECT * FROM rental_design.loans ORDER BY loan_id;
