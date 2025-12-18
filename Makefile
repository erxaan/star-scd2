.PHONY: help up down restart logs shell psql verify test clean populate examples

help:
	@echo "Доступные команды:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-15s %s\n", $$1, $$2}'

up: ## Запустить контейнер
	docker-compose up -d
	@echo "Ожидание готовности PostgreSQL..."
	@sleep 5
	@docker-compose ps

down: ## Остановить контейнер
	docker-compose down

restart: ## Перезапустить
	docker-compose restart

logs: ## Логи
	docker-compose logs -f postgres

shell: ## Bash в контейнере
	docker exec -it star-scd2-postgres bash

psql: ## Подключиться к БД
	docker exec -it star-scd2-postgres psql -U postgres -d sales_dw

verify: ## Проверить данные
	docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/verify_data.sql

test: ## Запустить тесты
	docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/test_scd2.sql

populate: ## Заполнить витрину
	docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/populate_customer_dim.sql
	docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/populate_product_dim.sql
	docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/populate_sales_fact.sql

examples: ## Примеры запросов
	docker exec -i star-scd2-postgres psql -U postgres -d sales_dw < scripts/query_examples.sql

clean: ## Удалить все данные
	docker-compose down -v
	@echo "Все данные удалены"

