-- Run in the student's database after 00_setup.sql, or to inspect an existing dataset.
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM shop_lab.customers
UNION ALL
SELECT 'products', COUNT(*) FROM shop_lab.products
UNION ALL
SELECT 'orders', COUNT(*) FROM shop_lab.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM shop_lab.order_items;

-- Reference total of all order lines, regardless of payment status: 8160.00 PLN.
SELECT SUM(quantity * unit_price) AS line_value FROM shop_lab.order_items;

-- Inspect the actual records, not only their counts.
SELECT * FROM shop_lab.customers ORDER BY customer_id;
SELECT * FROM shop_lab.products ORDER BY product_id;
SELECT * FROM shop_lab.orders ORDER BY order_id;
SELECT * FROM shop_lab.order_items ORDER BY order_id, product_id;
