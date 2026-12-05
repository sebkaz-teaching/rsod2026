-- Guided examples only. Execute the selected task, not the entire file.
-- Requires proc_lab from 00_setup.sql.

-- Task 01
DO $$
DECLARE
    v_stock integer;
BEGIN
    SELECT p.stock INTO v_stock FROM proc_lab.products AS p WHERE p.product_id = 4;
    IF v_stock > 0 THEN
        RAISE NOTICE 'available';
    ELSE
        RAISE NOTICE 'out of stock';
    END IF;
END;
$$;

-- Task 04
DO $$
DECLARE
    v_id integer := 999;
    v_stock integer;
BEGIN
    SELECT p.stock INTO v_stock FROM proc_lab.products AS p WHERE p.product_id = v_id;
    IF NOT FOUND THEN
        RAISE NOTICE 'product missing';
    ELSIF v_stock = 0 THEN
        RAISE NOTICE 'out of stock';
    ELSE
        RAISE NOTICE 'available';
    END IF;
END;
$$;

-- Task 07
DO $$
BEGIN
    FOR v_i IN 1..5 LOOP
        RAISE NOTICE 'Step: %', v_i;
    END LOOP;
END;
$$;

-- Task 10
DO $$
DECLARE
    v_i integer := 1;
BEGIN
    WHILE v_i <= 3 LOOP
        RAISE NOTICE 'Step: %', v_i;
        v_i := v_i + 1;
    END LOOP;
END;
$$;

-- Task 12
DO $$
DECLARE
    v_product record;
BEGIN
    FOR v_product IN
        SELECT p.product_id, p.product_name, p.stock
        FROM proc_lab.products AS p ORDER BY p.product_id
    LOOP
        RAISE NOTICE 'Product %: %, stock: %',
            v_product.product_id, v_product.product_name, v_product.stock;
    END LOOP;
END;
$$;
