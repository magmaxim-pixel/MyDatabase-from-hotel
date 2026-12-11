# База данных системы бронирования отелей (PostgreSQL)

Курсовая работа по дисциплине **«Базы данных»**

**Университет:** Санкт-Петербургский государственный университет (СПбГУ), факультет ПМ-ПУ

**Студент:** Горбачев Максим Алексеевич, группа `25.Б02-ПУ`

**Преподаватель:** Митрофанов Евгений Павлович

**СУБД:** PostgreSQL 18 (локальный сервер `127.0.0.1:5432`, база данных `m.gorbachev`)

## Описание предметной области

Реляционная база данных предназначена для информационной системы бронирования отелей. Она хранит справочник городов и часовых поясов, каталог отелей, номерной фонд, справочник удобств и их привязку к отелям (`M:N`), базу гостей, а также историю и текущие бронирования.

### Ключевые архитектурные решения

- **Нормализация (3НФ):** схема состоит из 7 нормализованных таблиц (`city`, `hotel`, `room`, `amenity`, `hotel_amenity`, `guest`, `booking`), без избыточных атрибутов и транзитивных зависимостей.
- **Защита от двойного бронирования (overbooking):** с помощью расширения `btree_gist` и частичного ограничения `EXCLUDE USING gist` на `booking` гарантируется отсутствие пересекающихся по датам (`daterange`) активных броней одного номера. Отменённые брони (`status = 'cancelled'`) номер не блокируют.
- **Ссылочная целостность:** явно заданы правила `ON DELETE RESTRICT` (защита истории бронирований и используемых справочников) и `ON DELETE CASCADE` (удаление зависимых номеров и привязок удобств при удалении отеля).
- **Оптимизация без дублей:** удалён дублирующий индекс по префиксу (`ix_room_hotel_id`), добавлены целевые индексы (`ix_hotel_active_rating`, `ix_room_type_price`, `ix_booking_status`), подтверждённые планами `EXPLAIN (ANALYZE, BUFFERS)`.

## Структура репозитория

```text
MyDatabase-from-hotel/
├── db/
│   ├── schema.sql          # DDL-скрипт: расширение btree_gist, 7 таблиц, ограничения и индексы
│   └── seed.sql            # Тестовые данные (10–28 строк на таблицу) и граничные случаи
├── queries/
│   ├── 01_easy.sql         # Фильтр по диапазону (активные отели 4–5*, рейтинг >= 8.5)
│   ├── 02_easy.sql         # Топ-5 самых дорогих номеров suite и deluxe (LIMIT)
│   ├── 03_easy.sql         # Уникальные комбинации типа номера и вместимости (DISTINCT)
│   ├── 04_easy.sql         # Статистика бронирований по статусам с учётом NULL
│   ├── 05_medium.sql       # LEFT JOIN: активные отели и средний рейтинг по городам (с нулями)
│   ├── 06_medium.sql       # JOIN через M:N: отели с бесплатным Wi-Fi и бесплатной парковкой
│   ├── 07_medium.sql       # Постоянные гости (2+ неотменённых бронирований, HAVING)
│   ├── 08_hard.sql         # CTE + RANK(): рейтинг отелей по выручке внутри каждого города
│   ├── 09_hard.sql         # Поиск свободных номеров на интервал дат (оператор &&)
│   └── 10_hard.sql         # Лидер по числу забронированных ночей и доля от итога (SUM OVER)
├── Makefile                # Автоматизация запуска PostgreSQL 18, восстановления дампа и запросов
├── m.gorbachev.sql         # Полный чистый дамп базы данных (UTF-8)
├── m.gorbachev.pdf         # Итоговый отчёт по курсовой работе
└── README.md               # Документация проекта
```

## Быстрый старт и воспроизводимость

### Вариант 1: через `Makefile` (локальный PostgreSQL 18, порт `5432`)

Требуются установленные **PostgreSQL 18** (`psql`, `pg_ctl`, `pg_isready`, `pg_dump` в `PATH`) и **GNU Make** (`GnuWin32.Make` или `ezwinports.make` в `PATH`).

```bat
git clone [https://github.com/magmaxim-pixel/MyDatabase-from-hotel.git](https://github.com/magmaxim-pixel/MyDatabase-from-hotel.git)
cd MyDatabase-from-hotel

make start                            :: запустить локальный сервер PostgreSQL 18 (C:\pgdata18)
make status                           :: проверить доступность сервера на 127.0.0.1:5432
make restore                          :: развернуть БД m.gorbachev из дампа m.gorbachev.sql
make tables                           :: вывести список таблиц в БД (\dt)
make query FILE=queries\08_hard.sql   :: выполнить один конкретный SQL-запрос
make run-all                          :: выполнить все 10 запросов из папки queries\
make shell                            :: открыть интерактивную консоль psql в БД m.gorbachev
make stop                             :: остановить локальный сервер PostgreSQL 18
```

> В `Makefile` уже заданы `PGCLIENTENCODING=UTF8` и `LC_MESSAGES=C` для корректного отображения кириллицы в консоли Windows (`cmd`).

### Вариант 2: вручную через `cmd` (без `make`)

#### 1. Настройка кодировки и запуск PostgreSQL 18

```bat
chcp 65001
set PGCLIENTENCODING=UTF8
set LC_MESSAGES=C
set PGPASSWORD=postgres

pg_ctl -D "C:\pgdata18" -l "C:\pgdata18\logfile" start
pg_isready -h 127.0.0.1 -p 5432
```

#### 2. Восстановление базы из чистого дампа (`m.gorbachev.sql`)

Команда пересоздаёт базу `m.gorbachev` с нуля и останавливается при первой ошибке (`ON_ERROR_STOP=1`):

```bat
psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -v ON_ERROR_STOP=1 -f m.gorbachev.sql
```

#### 3. Проверка установленных таблиц

```bat
psql -h 127.0.0.1 -p 5432 -U postgres -d m.gorbachev -c "\dt"
```

#### 4. Альтернативная сборка из исходных скриптов

```bat
psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -c "CREATE DATABASE \"m.gorbachev\";"
psql -h 127.0.0.1 -p 5432 -U postgres -d m.gorbachev -v ON_ERROR_STOP=1 -f db\schema.sql
psql -h 127.0.0.1 -p 5432 -U postgres -d m.gorbachev -v ON_ERROR_STOP=1 -f db\seed.sql
```

#### 5. Создание актуального дампа базы

```bat
pg_dump -h 127.0.0.1 -p 5432 -U postgres -d m.gorbachev --create --clean --if-exists -E UTF8 -f m.gorbachev.sql
```

## Тестирование запросов

Все запросы написаны без `SELECT *` и с детерминированной сортировкой `ORDER BY`. Запустить любой запрос вручную можно командой:

```bat
psql -h 127.0.0.1 -p 5432 -U postgres -d m.gorbachev -v ON_ERROR_STOP=1 -f queries\08_hard.sql
```
