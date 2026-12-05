-- Guided examples only. Execute the selected task, not the entire file.
-- Requires proc_lab from 00_setup.sql.

-- Task 01
DO $$
BEGIN
    RAISE NOTICE 'Hello from PostgreSQL';
END;
$$;

-- Task 02
DO $$
DECLARE
    v_name text := 'Student';
BEGIN
    RAISE NOTICE 'Hello, %', v_name;
END;
$$;

-- Task 04
DO $$
DECLARE
    v_name text := 'Keyboard';
    v_quantity integer := 2;
    v_price numeric(10,2) := 100.00;
    v_available boolean := true;
BEGIN
    RAISE NOTICE 'Product: %, quantity: %, price: %, available: %',
        v_name, v_quantity, v_price, v_available;
END;
$$;

-- Task 08
DO $$
DECLARE
    v_price numeric(10,2);
BEGIN
    SELECT p.price INTO v_price
    FROM proc_lab.products AS p
    WHERE p.product_id = 2;
    RAISE NOTICE 'Monitor price: %', v_price;
END;
$$;

-- Task 11
DO $$
DECLARE
    v_count bigint;
    v_total_stock bigint;
BEGIN
    SELECT COUNT(*), SUM(p.stock) INTO v_count, v_total_stock
    FROM proc_lab.products AS p;
    RAISE NOTICE 'Products: %, total stock: %', v_count, v_total_stock;
END;
$$;

-- Task 13
DO $$
DECLARE
    v_price numeric(10,2) := 123;
    v_found boolean;
BEGIN
    SELECT p.price INTO v_price FROM proc_lab.products AS p WHERE p.product_id = 999;
    v_found := FOUND;
    RAISE NOTICE 'Found: %, price: %', v_found, v_price;
END;
$$;
