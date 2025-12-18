# Star Schema с SCD Type 2

Витрина данных продаж со схемой "Звезда" и поддержкой SCD Type 2.

### Исходные таблицы

- **customers**: customer_id, name, email, phone
- **products**: product_id, product_name, category
- **sales**: sale_id, customer_id, product_id, sale_date, amount, quantity

### Витрина данных (Star Schema)

**customer_dim** - измерение клиентов (SCD Type 2)
- customer_dim_id, customer_id, name, email, phone
- effective_date, expiry_date, is_current

**product_dim** - измерение продуктов (SCD Type 2)
- product_dim_id, product_id, product_name, category
- effective_date, expiry_date, is_current

**sales_fact** - факты продаж
- sale_fact_id, sale_id, customer_dim_id, product_dim_id, sale_date, amount, quantity

## SCD Type 2

При изменении данных измерений:
- Старая запись закрывается (is_current = FALSE, expiry_date = дата изменения - 1 день)
- Создается новая запись (is_current = TRUE, effective_date = дата изменения)
- При заполнении Sales_Fact используется версия измерения, актуальная на дату продажи

## Быстрый старт

```bash
# Запуск
make up

# Подключение к БД
make psql

# Проверка данных
make verify

# Тесты
make test
```

После запуска скрипты из `init-scripts/` выполняются автоматически.

## Использование

Для ручного запуска используйте скрипты из `scripts/`:

```bash
make populate  # заполнить все таблицы
make test      # тесты SCD Type 2
make verify    # проверка целостности
make examples  # примеры запросов
```

## Примеры

```sql
-- Обновление клиента (создастся новая версия)
UPDATE customers SET email = 'new@example.com' WHERE customer_id = 1;
SELECT populate_customer_dim();

-- Добавление продажи
INSERT INTO sales (customer_id, product_id, sale_date, amount, quantity)
VALUES (1, 1, CURRENT_DATE, 100000.00, 1);
SELECT populate_sales_fact();

-- Продажи по клиентам
SELECT cd.name, SUM(sf.amount * sf.quantity) AS total
FROM sales_fact sf
JOIN customer_dim cd ON sf.customer_dim_id = cd.customer_dim_id
WHERE cd.is_current = TRUE
GROUP BY cd.name;
```

## Остановка

```bash
make down      # остановить
make clean     # остановить и удалить данные
```

**Параметры БД**: PostgreSQL 15, порт 5432, БД: sales_dw, пользователь/пароль: postgres

