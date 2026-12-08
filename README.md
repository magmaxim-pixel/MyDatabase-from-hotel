# База данных системы бронирования отелей (PostgreSQL)

Курсовая работа по дисциплине **«Базы данных»**

**Университет:** Санкт-Петербургский государственный университет (СПбГУ), факультет ПМ-ПУ

**Студент:** Горбачев Максим Алексеевич, группа `25.Б02-ПУ`

**Преподаватель:** Митрофанов Евгений Павлович

**СУБД:** PostgreSQL 17 (база данных `m.gorbachev`)

## Описание предметной области

Реляционная база данных предназначена для информационной системы бронирования отелей. Она хранит справочник городов и часовых поясов, каталог отелей, номерной фонд, справочник удобств и их привязку к отелям (`M:N`), базу гостей, а также историю и текущие бронирования.

### Ключевые архитектурные решения

* **Нормализация (3НФ):** схема состоит из 7 нормализованных таблиц (`city`, `hotel`, `room`, `amenity`, `hotel_amenity`, `guest`, `booking`), без избыточных атрибутов и транзитивных зависимостей.
* **Защита от двойного бронирования (overbooking):** с помощью расширения `btree_gist` и частичного ограничения `EXCLUDE USING gist` на `booking` гарантируется отсутствие пересекающихся по датам (`daterange`) активных броней одного номера. Отменённые брони (`status = 'cancelled'`) номер не блокируют.
* **Ссылочная целостность:** явно заданы правила `ON DELETE RESTRICT` (защита истории бронирований и используемых справочников) и `ON DELETE CASCADE` (удаление зависимых номеров и привязок удобств при удалении отеля).
* **Оптимизация без дублей:** удалён дублирующий индекс по префиксу (`ix_room_hotel_id`), добавлены целевые индексы (`ix_hotel_active_rating`, `ix_room_type_price`, `ix_booking_status`), подтверждённые планами `EXPLAIN (ANALYZE, BUFFERS)`.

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
├── Makefile                # Автоматизация запуска контейнера, сборки БД, дампа и запросов
├── m.gorbachev.sql         # Полный чистый дамп базы данных (UTF-8)
├── m.gorbachev.pdf         # Итоговый отчёт по курсовой работе
└── README.md               # Документация проекта
```

## Быстрый старт и воспроизводимость

### Вариант 1: через `Makefile` (Docker + PostgreSQL 17)

```bash
git clone https://github.com/magmaxim-pixel/MyDatabase-from-hotel.git
cd MyDatabase-from-hotel

make up       # запустить контейнер pg_coursework с PostgreSQL 17
make db       # пересоздать БД m.gorbachev из db/schema.sql и db/seed.sql
make queries  # выполнить все 10 запросов из папки queries/
make dump     # снять чистый дамп m.gorbachev.sql в UTF-8
make restore  # проверить чистую загрузку дампа (ON_ERROR_STOP=1)
make check    # вывести список таблиц в БД (\dt)
make down     # остановить и удалить контейнер
```

### Вариант 2: вручную

#### 1. Запуск PostgreSQL 17 в Docker (опционально)

```bash
docker run -d --name pg_coursework \
  -e POSTGRES_PASSWORD=postgres \
  -p 5432:5432 \
  postgres:17
```

#### 2. Восстановление базы из чистого дампа (`m.gorbachev.sql`)

Команда пересоздаёт базу `m.gorbachev` с нуля и останавливается при первой ошибке (`ON_ERROR_STOP=1`):

```bash
docker cp m.gorbachev.sql pg_coursework:/tmp/m.gorbachev.sql
docker exec pg_coursework psql -U postgres -v ON_ERROR_STOP=1 -f /tmp/m.gorbachev.sql postgres
```

Если используется локальный `psql` без Docker:

```bash
psql -U postgres -v ON_ERROR_STOP=1 -f m.gorbachev.sql postgres
```

#### 3. Проверка установленных таблиц

```bash
docker exec pg_coursework psql -U postgres -d "m.gorbachev" -c "\dt"
```

#### 4. Альтернативная сборка из исходных скриптов

```bash
psql -U postgres -c 'CREATE DATABASE "m.gorbachev";'
psql -U postgres -d "m.gorbachev" -v ON_ERROR_STOP=1 -f db/schema.sql
psql -U postgres -d "m.gorbachev" -v ON_ERROR_STOP=1 -f db/seed.sql
```

## Тестирование запросов

Все запросы написаны без `SELECT *` и с детерминированной сортировкой `ORDER BY`. Запустить любой запрос вручную можно командой:

```bash
psql -U postgres -d "m.gorbachev" -f queries/08_hard.sql
```
