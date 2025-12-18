SELECT populate_sales_fact();

SELECT 
    sf.sale_fact_id,
    sf.sale_id,
    sf.sale_date,
    cd.name AS customer_name,
    cd.email AS customer_email,
    pd.product_name,
    pd.category,
    sf.amount,
    sf.quantity,
    (sf.amount * sf.quantity) AS total_amount
FROM sales_fact sf
JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
ORDER BY sf.sale_date DESC, sf.sale_id;

