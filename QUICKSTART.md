# Быстрый старт

## Шаг 1: Запуск проекта

```bash
# Запустить PostgreSQL контейнер
docker-compose up -d

# Или через Makefile
make up
```

Скрипты из `init-scripts/` выполнятся автоматически при первом запуске.

## Шаг 2: Проверка данных

```bash
# Подключиться к базе данных
docker exec -it star-scd2-postgres psql -U postgres -d sales_dw

# Или через Makefile
make psql
```

В psql выполните:

```sql
-- Проверить таблицы измерений
SELECT * FROM customer_dim;
SELECT * FROM product_dim;

-- Проверить фактическую таблицу
SELECT * FROM sales_fact LIMIT 10;

-- Проверить целостность данных
\i scripts/verify_data.sql
```

## Шаг 3: Тестирование SCD Type 2

```bash
# Запустить тестовый скрипт
docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/test_scd2.sql

# Или через Makefile
make test
```

Этот скрипт:
1. Обновит данные клиента
2. Обновит данные продукта
3. Добавит новую продажу
4. Покажет историю изменений

## Шаг 4: Примеры запросов

```bash
# Запустить примеры аналитических запросов
docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/query_examples.sql

# Или через Makefile
make examples
```

## Полезные команды

```bash
# Показать логи
make logs

# Остановить контейнер
make down

# Удалить все данные
make clean

# Заполнить витрину вручную
make populate
```

## Структура выполнения скриптов

При первом запуске контейнера скрипты выполняются в следующем порядке:

1. `01_create_source_schema.sql` - Создание нормализованных таблиц
2. `02_create_star_schema.sql` - Создание схемы "Звезда"
3. `03_insert_test_data.sql` - Вставка тестовых данных
4. `04_scd2_customer_dim.sql` - Заполнение Customer_Dim
5. `05_scd2_product_dim.sql` - Заполнение Product_Dim
6. `06_populate_sales_fact.sql` - Заполнение Sales_Fact

## Подключение из внешних приложений

- **Host**: localhost
- **Port**: 5432
- **Database**: sales_dw
- **User**: postgres
- **Password**: postgres

## Пример подключения через psql (локально)

```bash
psql -h localhost -U postgres -d sales_dw
```

## Пример подключения через Python

```python
import psycopg2

conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="sales_dw",
    user="postgres",
    password="postgres"
)
```

