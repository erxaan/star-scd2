-- Тестовые данные

INSERT INTO customers (customer_id, name, email, phone, created_at) VALUES
(1, 'Иван Иванов', 'ivan.ivanov@example.com', '+7-495-234-56-78', '2025-11-15 14:23:00'),
(2, 'Мария Петрова', 'maria.petrova@example.com', '+7-812-987-65-43', '2025-11-22 09:15:00'),
(3, 'Алексей Сидоров', 'alexey.sidorov@example.com', '+7-999-445-12-33', '2025-12-03 16:42:00'),
(4, 'Елена Козлова', 'elena.kozlova@example.com', '+7-495-876-12-34', '2025-11-28 11:30:00'),
(5, 'Дмитрий Смирнов', 'dmitry.smirnov@example.com', '+7-926-555-78-90', '2025-12-05 13:50:00')
ON CONFLICT (customer_id) DO NOTHING;

SELECT setval('customers_customer_id_seq', COALESCE((SELECT MAX(customer_id) FROM customers), 1), true);

INSERT INTO products (product_id, product_name, category, created_at) VALUES
(1, 'Ноутбук Dell XPS 15', 'Электроника', '2025-11-10 10:00:00'),
(2, 'Смартфон iPhone 15', 'Электроника', '2025-11-18 08:30:00'),
(3, 'Стол офисный', 'Мебель', '2025-11-05 14:15:00'),
(4, 'Стул эргономичный', 'Мебель', '2025-11-12 16:45:00'),
(5, 'Монитор LG 27"', 'Электроника', '2025-11-25 12:20:00'),
(6, 'Клавиатура механическая', 'Электроника', '2025-12-01 09:50:00'),
(7, 'Мышь беспроводная', 'Электроника', '2025-12-08 15:30:00')
ON CONFLICT (product_id) DO NOTHING;

SELECT setval('products_product_id_seq', COALESCE((SELECT MAX(product_id) FROM products), 1), true);

INSERT INTO sales (sale_id, customer_id, product_id, sale_date, amount, quantity) VALUES
(1, 1, 1, '2025-12-05', 85000.00, 1),
(2, 1, 5, '2025-12-09', 25000.00, 1),
(3, 2, 2, '2025-12-11', 95000.00, 1),
(4, 3, 3, '2025-12-12', 15000.00, 2),
(5, 3, 4, '2025-12-14', 12000.00, 2),
(6, 4, 6, '2025-12-15', 8000.00, 1),
(7, 4, 7, '2025-12-16', 3500.00, 1),
(8, 5, 1, '2025-12-17', 85000.00, 1),
(9, 1, 2, '2025-12-17', 95000.00, 1),
(10, 2, 5, '2025-12-18', 25000.00, 1)
ON CONFLICT (sale_id) DO NOTHING;

SELECT setval('sales_sale_id_seq', COALESCE((SELECT MAX(sale_id) FROM sales), 1), true);

