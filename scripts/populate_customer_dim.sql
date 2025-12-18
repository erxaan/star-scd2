SELECT populate_customer_dim();

SELECT 
    customer_dim_id,
    customer_id,
    name,
    email,
    phone,
    effective_date,
    expiry_date,
    is_current,
    created_at
FROM customer_dim
ORDER BY customer_id, effective_date DESC;

