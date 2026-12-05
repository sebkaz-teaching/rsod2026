-- Guided examples only. Execute the selected task, not the entire file.
-- Requires proc_lab from 00_setup.sql.

-- Task 01
CREATE OR REPLACE FUNCTION proc_lab.add_one(p_value integer)
RETURNS integer
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN p_value + 1;
END;
$$;
SELECT proc_lab.add_one(4) AS result;

-- Task 05
CREATE OR REPLACE FUNCTION proc_lab.stock_label(p_stock integer)
RETURNS text
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_stock = 0 THEN RETURN 'empty'; END IF;
    IF p_stock <= 5 THEN RETURN 'low'; END IF;
    RETURN 'sufficient';
END;
$$;
SELECT proc_lab.stock_label(0), proc_lab.stock_label(3);

-- Task 08
CREATE OR REPLACE FUNCTION proc_lab.product_price(p_id integer)
RETURNS numeric
LANGUAGE plpgsql
AS $$
DECLARE
    v_price proc_lab.products.price%TYPE;
BEGIN
    SELECT p.price INTO STRICT v_price
    FROM proc_lab.products AS p WHERE p.product_id = p_id;
    RETURN v_price;
END;
$$;
SELECT proc_lab.product_price(2);

-- Task 10
CREATE OR REPLACE FUNCTION proc_lab.product_price_or_null(p_id integer)
RETURNS numeric
LANGUAGE plpgsql
AS $$
DECLARE
    v_price proc_lab.products.price%TYPE;
BEGIN
    SELECT p.price INTO STRICT v_price
    FROM proc_lab.products AS p WHERE p.product_id = p_id;
    RETURN v_price;
EXCEPTION
    WHEN no_data_found THEN
        RETURN NULL;
END;
$$;
SELECT proc_lab.product_price_or_null(2), proc_lab.product_price_or_null(999);

-- Task 12
CREATE OR REPLACE FUNCTION proc_lab.take_stock(p_id integer, p_quantity integer)
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
    v_remaining integer;
BEGIN
    IF p_id IS NULL OR p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION 'Invalid product or quantity' USING ERRCODE = '22023';
    END IF;
    UPDATE proc_lab.products AS p
    SET stock = p.stock - p_quantity
    WHERE p.product_id = p_id AND p.stock >= p_quantity
    RETURNING p.stock INTO v_remaining;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product missing or insufficient stock' USING ERRCODE = 'P0001';
    END IF;
    RETURN v_remaining;
END;
$$;
BEGIN;
SELECT proc_lab.take_stock(1, 2) AS remaining;
SELECT stock FROM proc_lab.products WHERE product_id = 1;
ROLLBACK;
SELECT stock FROM proc_lab.products WHERE product_id = 1;
