SHELL := cmd.exe

# Настройки локального PostgreSQL 18
PGHOST    := 127.0.0.1
PGPORT    := 5432
PGUSER    := postgres
DB_NAME   := m.gorbachev
DUMP_FILE := m.gorbachev.sql
PGDATA    := C:\pgdata18

# Автоматический пароль и фикс кодировки (убирает вопросики в psql)
export PGPASSWORD       := postgres
export PGCLIENTENCODING := UTF8
export LC_MESSAGES      := C

PSQL := psql -h $(PGHOST) -p $(PGPORT) -U $(PGUSER)

.PHONY: start stop status restore shell tables query run-all

# Запустить локальный сервер
start:
	pg_ctl -D "$(PGDATA)" -l "$(PGDATA)\logfile" start

# Остановить локальный сервер
stop:
	pg_ctl -D "$(PGDATA)" stop

# Проверить, принимает ли сервер подключения
status:
	pg_isready -h $(PGHOST) -p $(PGPORT)

# Загрузить дамп m.gorbachev.sql
restore:
	$(PSQL) -d postgres -v ON_ERROR_STOP=1 -f $(DUMP_FILE)

# Зайти в интерактивный psql внутри базы проекта
shell:
	$(PSQL) -d $(DB_NAME)

# Вывести список таблиц
tables:
	$(PSQL) -d $(DB_NAME) -c "\dt"

# Запустить один запрос: make query FILE=queries\08_hard.sql
query:
	$(PSQL) -d $(DB_NAME) -v ON_ERROR_STOP=1 -f "$(FILE)"

# Прогнать все запросы из папки queries подряд
run-all:
	for %f in (queries\*.sql) do @(echo === %f === & $(PSQL) -d $(DB_NAME) -v ON_ERROR_STOP=1 -f "%f")