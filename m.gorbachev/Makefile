CONTAINER  ?= pg_coursework
PG_IMAGE   ?= postgres:17
PG_USER    ?= postgres
PG_PASS    ?= postgres
PG_PORT    ?= 5434
DB_NAME    ?= m.gorbachev
DUMP_FILE  ?= $(DB_NAME).sql

.DEFAULT_GOAL := help
.PHONY: help up down db queries dump restore check psql

help:
	@echo "Доступные команды:"
	@echo "  make up       - запустить (или создать) контейнер PostgreSQL 17"
	@echo "  make down     - остановить контейнер"
	@echo "  make db       - пересоздать БД $(DB_NAME) и загрузить schema.sql + seed.sql"
	@echo "  make queries  - выполнить все SQL-запросы из queries/"
	@echo "  make dump     - снять чистый UTF-8 дамп $(DUMP_FILE)"
	@echo "  make restore  - проверить восстановление из $(DUMP_FILE)"
	@echo "  make check    - показать таблицы и число строк"
	@echo "  make psql     - открыть консоль psql в БД $(DB_NAME)"

up:
	@if docker ps -a --format '{{.Names}}' | grep -qx '$(CONTAINER)'; then \
		docker start $(CONTAINER); \
	else \
		docker run -d --name $(CONTAINER) \
			-e POSTGRES_USER=$(PG_USER) \
			-e POSTGRES_PASSWORD=$(PG_PASS) \
			-p $(PG_PORT):5432 \
			$(PG_IMAGE); \
	fi
	@until docker exec $(CONTAINER) pg_isready -U $(PG_USER) >/dev/null 2>&1; do sleep 1; done
	@echo "Контейнер $(CONTAINER) готов к работе (порт $(PG_PORT))."

down:
	docker stop $(CONTAINER)

db:
	docker exec $(CONTAINER) psql -U $(PG_USER) -d postgres -v ON_ERROR_STOP=1 -c 'DROP DATABASE IF EXISTS "$(DB_NAME)" WITH (FORCE);'
	docker exec $(CONTAINER) psql -U $(PG_USER) -d postgres -v ON_ERROR_STOP=1 -c 'CREATE DATABASE "$(DB_NAME)";'
	docker exec -i $(CONTAINER) psql -U $(PG_USER) -d "$(DB_NAME)" -v ON_ERROR_STOP=1 < db/schema.sql
	docker exec -i $(CONTAINER) psql -U $(PG_USER) -d "$(DB_NAME)" -v ON_ERROR_STOP=1 < db/seed.sql

queries:
	@for f in queries/*.sql; do \
		echo "=== $$f ==="; \
		docker exec -i $(CONTAINER) psql -U $(PG_USER) -d "$(DB_NAME)" -v ON_ERROR_STOP=1 < "$$f"; \
	done

dump:
	docker exec $(CONTAINER) pg_dump -U $(PG_USER) \
		--encoding=UTF8 --no-owner --no-privileges --clean --if-exists --create \
		-d "$(DB_NAME)" -f /tmp/$(DUMP_FILE)
	docker cp $(CONTAINER):/tmp/$(DUMP_FILE) $(DUMP_FILE)

restore:
	docker cp $(DUMP_FILE) $(CONTAINER):/tmp/$(DUMP_FILE)
	docker exec $(CONTAINER) psql -U $(PG_USER) -d postgres -v ON_ERROR_STOP=1 \
		-c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$(DB_NAME)' AND pid <> pg_backend_pid();"
	docker exec $(CONTAINER) psql -U $(PG_USER) -d postgres -v ON_ERROR_STOP=1 -f /tmp/$(DUMP_FILE)

check:
	docker exec $(CONTAINER) psql -U $(PG_USER) -d "$(DB_NAME)" -v ON_ERROR_STOP=1 -c "\dt"

psql:
	docker exec -it $(CONTAINER) psql -U $(PG_USER) -d "$(DB_NAME)"