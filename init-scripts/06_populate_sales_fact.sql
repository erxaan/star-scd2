-- Заполнение Sales_Fact

CREATE OR REPLACE FUNCTION populate_sales_fact()
RETURNS void AS $$
DECLARE
    rec RECORD;
    customer_dim_id_val INTEGER;
    product_dim_id_val INTEGER;
    processed_count INTEGER := 0;
    skipped_count INTEGER := 0;
BEGIN
    FOR rec IN
        SELECT s.sale_id, s.customer_id, s.product_id,
               s.sale_date, s.amount, s.quantity
        FROM sales s
        WHERE NOT EXISTS (
            SELECT 1 FROM sales_fact sf WHERE sf.sale_id = s.sale_id
        )
        ORDER BY s.sale_id
    LOOP
        IF rec.amount <= 0 THEN
            RAISE EXCEPTION 'Invalid amount for sale_id: %, must be > 0', rec.sale_id;
        END IF;
        IF rec.quantity <= 0 THEN
            RAISE EXCEPTION 'Invalid quantity for sale_id: %, must be > 0', rec.sale_id;
        END IF;
        IF rec.sale_date > CURRENT_DATE THEN
            RAISE EXCEPTION 'Sale date cannot be in the future for sale_id: %', rec.sale_id;
        END IF;

        SELECT customer_dim_id INTO customer_dim_id_val
        FROM customer_dim
        WHERE customer_id = rec.customer_id
          AND effective_date <= rec.sale_date
          AND (expiry_date IS NULL OR expiry_date >= rec.sale_date)
        ORDER BY effective_date DESC
        LIMIT 1;

        SELECT product_dim_id INTO product_dim_id_val
        FROM product_dim
        WHERE product_id = rec.product_id
          AND effective_date <= rec.sale_date
          AND (expiry_date IS NULL OR expiry_date >= rec.sale_date)
        ORDER BY effective_date DESC
        LIMIT 1;

        IF customer_dim_id_val IS NOT NULL AND product_dim_id_val IS NOT NULL THEN
            INSERT INTO sales_fact (
                sale_id, customer_dim_id, product_dim_id,
                sale_date, amount, quantity
            ) VALUES (
                rec.sale_id, customer_dim_id_val, product_dim_id_val,
                rec.sale_date, rec.amount, rec.quantity
            );
            processed_count := processed_count + 1;
        ELSE
            RAISE NOTICE 'Не найдены измерения для sale_id: %, customer_id: %, product_id: %',
                rec.sale_id, rec.customer_id, rec.product_id;
            skipped_count := skipped_count + 1;
        END IF;
    END LOOP;

    RAISE NOTICE 'Sales_Fact population completed. Processed: %, Skipped: %', processed_count, skipped_count;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Error in populate_sales_fact: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;

SELECT populate_sales_fact();

