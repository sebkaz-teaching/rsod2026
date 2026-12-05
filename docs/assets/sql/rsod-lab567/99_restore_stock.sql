-- Restore only stock quantities changed in the lab 7 function exercise.
-- Run in your own database after finishing any open test transaction.
-- Product definitions, extra rows and functions are not deleted.
BEGIN;
UPDATE proc_lab.products AS p
SET stock = initial.stock
FROM (VALUES (1, 5), (2, 10), (3, 20), (4, 0), (5, 8))
     AS initial(product_id, stock)
WHERE p.product_id = initial.product_id;
COMMIT;
SELECT product_id, product_name, stock
FROM proc_lab.products
ORDER BY product_id;
