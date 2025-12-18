-- Заполнение Customer_Dim с SCD Type 2

CREATE OR REPLACE FUNCTION populate_customer_dim()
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
        SELECT customer_id, name, email, phone,
               created_at::DATE as created_date,
               COALESCE(updated_at, created_at)::DATE as updated_date
        FROM customers
        ORDER BY customer_id
    LOOP
        IF rec.name IS NULL OR trim(rec.name) = '' THEN
            RAISE EXCEPTION 'Customer name cannot be null or empty for customer_id: %', rec.customer_id;
        END IF;
        IF rec.email IS NULL OR trim(rec.email) = '' OR rec.email NOT LIKE '%@%' THEN
            RAISE EXCEPTION 'Invalid email format for customer_id: %', rec.customer_id;
        END IF;

        SELECT * INTO current_rec
        FROM customer_dim
        WHERE customer_id = rec.customer_id
          AND is_current = TRUE
        LIMIT 1;

        IF current_rec IS NULL THEN
            effective_date_val := rec.created_date;
            INSERT INTO customer_dim (
                customer_id, name, email, phone,
                effective_date, expiry_date, is_current
            ) VALUES (
                rec.customer_id, rec.name, rec.email, rec.phone,
                effective_date_val, NULL, TRUE
            );
            processed_count := processed_count + 1;
        ELSIF current_rec.name != rec.name
           OR current_rec.email != rec.email
           OR COALESCE(current_rec.phone, '') != COALESCE(rec.phone, '') THEN

            change_date := CASE
                WHEN rec.updated_date > CURRENT_DATE THEN rec.updated_date
                ELSE GREATEST(CURRENT_DATE, (current_rec.effective_date + INTERVAL '1 day')::DATE)
            END;
            effective_date_val := change_date;

            UPDATE customer_dim
            SET expiry_date = effective_date_val - INTERVAL '1 day',
                is_current = FALSE
            WHERE customer_dim_id = current_rec.customer_dim_id;

            INSERT INTO customer_dim (
                customer_id, name, email, phone,
                effective_date, expiry_date, is_current
            ) VALUES (
                rec.customer_id, rec.name, rec.email, rec.phone,
                effective_date_val, NULL, TRUE
            );
            new_versions_count := new_versions_count + 1;
            processed_count := processed_count + 1;
        END IF;
    END LOOP;

    RAISE NOTICE 'Customer_Dim population completed. Processed: %, New versions created: %', processed_count, new_versions_count;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Error in populate_customer_dim: %', SQLERRM;
END;
$$ LANGUAGE plpgsql;

SELECT populate_customer_dim();

