-- Run once in your own database. Existing objects are never overwritten.
BEGIN;
CREATE SCHEMA proc_lab;
CREATE TABLE proc_lab.products (
    product_id integer PRIMARY KEY,
    product_name text NOT NULL,
    category text NOT NULL,
    price numeric(10,2) NOT NULL CHECK (price >= 0),
    stock integer NOT NULL CHECK (stock >= 0),
    supplier text
);
INSERT INTO proc_lab.products VALUES
    (1, 'Laptop', 'computers', 3000.00, 5, 'Acme'),
    (2, 'Monitor', 'displays', 800.00, 10, NULL),
    (3, 'Keyboard', 'accessories', 100.00, 20, 'Acme'),
    (4, 'Mouse', 'accessories', 50.00, 0, NULL),
    (5, 'Router', 'network', 200.00, 8, 'NetCo');
COMMIT;
