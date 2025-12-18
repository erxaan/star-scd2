SELECT populate_product_dim();

SELECT 
    product_dim_id,
    product_id,
    product_name,
    category,
    effective_date,
    expiry_date,
    is_current,
    created_at
FROM product_dim
ORDER BY product_id, effective_date DESC;

