-- Baseline: five rows, stock 43, current stock value 26600.00 PLN.
SELECT product_id, product_name, category, price, stock, supplier
FROM proc_lab.products
ORDER BY product_id;
SELECT COUNT(*) AS product_count, SUM(stock) AS total_stock,
       SUM(price * stock) AS stock_value
FROM proc_lab.products;
