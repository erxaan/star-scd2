-- Примеры аналитических запросов

-- Продажи по клиентам
SELECT 
    cd.name AS customer_name,
    cd.email AS customer_email,
    COUNT(sf.sale_fact_id) AS total_sales,
    SUM(sf.amount * sf.quantity) AS total_amount
FROM sales_fact sf
JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
WHERE cd.is_current = TRUE
GROUP BY cd.customer_dim_id, cd.name, cd.email
ORDER BY total_amount DESC;

-- Продажи по категориям
SELECT 
    pd.category,
    COUNT(sf.sale_fact_id) AS total_sales,
    SUM(sf.quantity) AS total_quantity,
    SUM(sf.amount * sf.quantity) AS total_amount
FROM sales_fact sf
JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
WHERE pd.is_current = TRUE
GROUP BY pd.category
ORDER BY total_amount DESC;

-- Продажи по месяцам
SELECT 
    DATE_TRUNC('month', sf.sale_date) AS month,
    COUNT(sf.sale_fact_id) AS total_sales,
    SUM(sf.quantity) AS total_quantity,
    SUM(sf.amount * sf.quantity) AS total_amount
FROM sales_fact sf
GROUP BY DATE_TRUNC('month', sf.sale_date)
ORDER BY month DESC;

-- Топ-5 продуктов
SELECT 
    pd.product_name,
    pd.category,
    COUNT(sf.sale_fact_id) AS sales_count,
    SUM(sf.quantity) AS total_quantity,
    SUM(sf.amount * sf.quantity) AS total_amount
FROM sales_fact sf
JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
WHERE pd.is_current = TRUE
GROUP BY pd.product_dim_id, pd.product_name, pd.category
ORDER BY total_amount DESC
LIMIT 5;

-- История изменений клиента
SELECT 
    customer_id,
    name,
    email,
    phone,
    effective_date,
    expiry_date,
    is_current,
    CASE 
        WHEN expiry_date IS NULL THEN 'Текущая версия'
        ELSE 'Историческая версия'
    END AS version_status
FROM customer_dim
WHERE customer_id = 1
ORDER BY effective_date DESC;

-- Продажи с историческими версиями
SELECT 
    sf.sale_date,
    cd.name AS customer_name,
    cd.email AS customer_email,
    pd.product_name,
    pd.category,
    sf.amount * sf.quantity AS total_amount,
    cd.effective_date AS customer_version_start,
    cd.expiry_date AS customer_version_end,
    pd.effective_date AS product_version_start,
    pd.expiry_date AS product_version_end
FROM sales_fact sf
JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
ORDER BY sf.sale_date DESC;

