-- Тест 1: Обновление клиента
UPDATE customers 
SET email = 'ivan.ivanov.new@example.com', 
    phone = '+7-900-999-99-99'
WHERE customer_id = 1;

SELECT populate_customer_dim();
SELECT 
    customer_dim_id,
    customer_id,
    name,
    email,
    phone,
    effective_date,
    expiry_date,
    is_current
FROM customer_dim
WHERE customer_id = 1
ORDER BY effective_date DESC;

-- Тест 2: Обновление продукта
UPDATE products 
SET category = 'Компьютеры и ноутбуки'
WHERE product_id = 1;

SELECT populate_product_dim();
SELECT 
    product_dim_id,
    product_id,
    product_name,
    category,
    effective_date,
    expiry_date,
    is_current
FROM product_dim
WHERE product_id = 1
ORDER BY effective_date DESC;

-- Тест 3: Новая продажа
INSERT INTO sales (customer_id, product_id, sale_date, amount, quantity)
VALUES (1, 1, CURRENT_DATE, 90000.00, 1);

SELECT populate_sales_fact();
SELECT
    sf.sale_id,
    sf.sale_date,
    cd.name AS customer_name,
    cd.email AS customer_email,
    pd.product_name,
    pd.category,
    sf.amount,
    sf.quantity
FROM sales_fact sf
JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
WHERE sf.sale_id IN (
    SELECT sale_id FROM sales ORDER BY sale_id DESC LIMIT 3
)
ORDER BY sf.sale_date DESC;

-- Тест 4: Второе изменение клиента
UPDATE customers
SET name = 'Иван Петрович Иванов',
    email = 'ivan.petrovich@example.com'
WHERE customer_id = 1;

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
    CASE
        WHEN expiry_date IS NULL THEN 'Текущая версия'
        ELSE 'Историческая версия'
    END AS version_status
FROM customer_dim
WHERE customer_id = 1
ORDER BY effective_date DESC;

-- Тест 6: Продажа с исторической версией
INSERT INTO sales (customer_id, product_id, sale_date, amount, quantity)
VALUES (1, 2, '2025-12-04', 95000.00, 1);

SELECT populate_sales_fact();
SELECT
    sf.sale_id,
    sf.sale_date,
    cd.name AS customer_name,
    cd.email AS customer_email,
    cd.effective_date AS version_start,
    cd.expiry_date AS version_end,
    pd.product_name,
    sf.amount
FROM sales_fact sf
JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
JOIN product_dim pd ON sf.product_dim_id = pd.product_dim_id
WHERE sf.sale_date = '2025-12-04'
ORDER BY sf.sale_date DESC;

