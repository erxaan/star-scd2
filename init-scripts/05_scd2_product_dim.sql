-- Заполнение Product_Dim с SCD Type 2

CREATE OR REPLACE FUNCTION populate_product_dim()
RETURNS void AS $$
DECLARE
    rec RECORD;
    current_rec RECORD;
    effective_date_val DATE;
    change_date DATE;
    processed_count INTEGER := 0;
    new_versions_count INTEGER := 0;
BEGIN
    FOR rec IN
        SELECT product_id, product_name, category,
               created_at::DATE as created_date,
               COALESCE(updated_at, created_at)::DATE as updated_date
        FROM products
        ORDER BY product_id
    LOOP
        IF rec.product_name IS NULL OR trim(rec.product_name) = '' THEN
            RAISE EXCEPTION 'Product name cannot be null or empty for product_id: %', rec.product_id;
        END IF;
        IF rec.category IS NULL OR trim(rec.category) = '' THEN
            RAISE EXCEPTION 'Category cannot be null or empty for product_id: %', rec.product_id;
        END IF;

        SELECT * INTO current_rec
        FROM product_dim
        WHERE product_id = rec.product_id
          AND is_current = TRUE
        LIMIT 1;

        IF current_rec IS NULL THEN
            effective_date_val := rec.created_date;
            INSERT INTO product_dim (
                product_id, product_name, category,
                effective_date, expiry_date, is_current
            ) VALUES (
                rec.product_id, rec.product_name, rec.category,
                effective_date_val, NULL, TRUE
            );
            processed_count := processed_count + 1;
        ELSIF current_rec.product_name != rec.product_name
           OR current_rec.category != rec.category THEN

            change_date := CASE
                WHEN rec.updated_date > CURRENT_DATE THEN rec.updated_date
                ELSE GREATEST(CURRENT_DATE, (current_rec.effective_date + INTERVAL '1 day')::DATE)
            END;
            effective_date_val := change_date;

            UPDATE product_dim
            SET expiry_date = effective_date_val - INTERVAL '1 day',
                is_current = FALSE
            WHERE product_dim_id = current_rec.product_dim_id;

            INSERT INTO product_dim (
                product_id, product_name, category,
                effective_date, expiry_date, is_current
            ) VALUES (
                rec.product_id, rec.product_name, rec.category,
                effective_date_val, NULL, TRUE
            );
            new_versions_count := new_versions_count + 1;
            processed_count := processed_count + 1;
        END IF;
    END LOOP;

    RAISE NOTICE 'Product_Dim population completed. Processed: %, New versions created: %', processed_count, new_versions_count;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Error in populate_product_dim: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;

SELECT populate_product_dim();

