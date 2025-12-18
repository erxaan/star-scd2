-- Проверка целостности данных
SELECT 'Исходные таблицы' AS section;
SELECT 
    'customers' AS table_name, 
    COUNT(*) AS record_count 
FROM customers
UNION ALL
SELECT 
    'products' AS table_name, 
    COUNT(*) AS record_count 
FROM products
UNION ALL
SELECT 
    'sales' AS table_name, 
    COUNT(*) AS record_count 
FROM sales;

-- Таблицы измерений
SELECT 'Таблицы измерений' AS section;
SELECT 
    'customer_dim' AS table_name,
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE is_current = TRUE) AS current_records,
    COUNT(*) FILTER (WHERE is_current = FALSE) AS historical_records
FROM customer_dim
UNION ALL
SELECT 
    'product_dim' AS table_name,
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE is_current = TRUE) AS current_records,
    COUNT(*) FILTER (WHERE is_current = FALSE) AS historical_records
FROM product_dim;

-- Фактическая таблица
SELECT 'Фактическая таблица' AS section;
SELECT 
    COUNT(*) AS total_sales_facts,
    COUNT(DISTINCT customer_dim_id) AS unique_customers,
    COUNT(DISTINCT product_dim_id) AS unique_products,
    SUM(amount * quantity) AS total_revenue
FROM sales_fact;

-- Соответствие продаж
SELECT 'Проверка соответствия продаж' AS section;
SELECT 
    (SELECT COUNT(*) FROM sales) AS source_sales_count,
    (SELECT COUNT(*) FROM sales_fact) AS fact_sales_count,
    CASE 
        WHEN (SELECT COUNT(*) FROM sales) = (SELECT COUNT(*) FROM sales_fact) 
        THEN 'OK - Все продажи загружены'
        ELSE 'WARNING - Не все продажи загружены'
    END AS status;

-- Клиенты с историей изменений
SELECT 'Клиенты с историей изменений (SCD Type 2)' AS section;
SELECT 
    customer_id,
    COUNT(*) AS version_count,
    MIN(effective_date) AS first_version_date,
    MAX(COALESCE(expiry_date, CURRENT_DATE)) AS last_version_date
FROM customer_dim
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY version_count DESC;

-- Продукты с историей изменений
SELECT 'Продукты с историей изменений (SCD Type 2)' AS section;
SELECT 
    product_id,
    COUNT(*) AS version_count,
    MIN(effective_date) AS first_version_date,
    MAX(COALESCE(expiry_date, CURRENT_DATE)) AS last_version_date
FROM product_dim
GROUP BY product_id
HAVING COUNT(*) > 1
ORDER BY version_count DESC;

-- Целостность ссылок
SELECT 'Проверка целостности ссылок' AS section;
SELECT 
    'sales_fact -> customer_dim' AS check_name,
    COUNT(*) AS orphaned_records
FROM sales_fact sf
LEFT JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
WHERE cd.customer_dim_id IS NULL
UNION ALL
SELECT 
    'sales_fact -> product_dim' AS check_name,
    COUNT(*) AS orphaned_records
FROM sales_fact sf
LEFT JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
WHERE pd.product_dim_id IS NULL;

-- Примеры данных
SELECT 
    sf.sale_id,
    sf.sale_date,
    cd.name AS customer_name,
    pd.product_name,
    pd.category,
    sf.amount,
    sf.quantity,
    (sf.amount * sf.quantity) AS total_amount
FROM sales_fact sf
JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
ORDER BY sf.sale_date DESC, sf.sale_id DESC
LIMIT 5;

