-- Setup check only: 5 trainings, 6 participants, 9 enrollments.
SELECT 'trainings' AS table_name, COUNT(*) AS row_count FROM final_lab.trainings
UNION ALL SELECT 'participants', COUNT(*) FROM final_lab.participants
UNION ALL SELECT 'enrollments', COUNT(*) FROM final_lab.enrollments;
SELECT * FROM final_lab.trainings ORDER BY training_id;
SELECT * FROM final_lab.enrollments ORDER BY enrollment_id;
