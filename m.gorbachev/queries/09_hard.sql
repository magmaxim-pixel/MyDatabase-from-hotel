-- Найти свободные номера в активных отелях Рима и Токио на неделю
-- с 26 июня по 3 июля 2026 года (отменённые брони номер не блокируют),
-- с расчётом ориентировочной стоимости проживания за весь период.
WITH params AS (
    SELECT daterange(date '2026-06-26', date '2026-07-03', '[)') AS target_period
)
SELECT c.name AS city_name,
       h.name AS hotel_name,
       r.room_number,
       r.room_type,
       r.capacity,
       r.price_per_night,
       r.price_per_night * (upper(p.target_period) - lower(p.target_period)) AS estimated_total
FROM params AS p
CROSS JOIN city AS c
JOIN hotel AS h
  ON h.city_id = c.city_id
 AND h.is_active = true
JOIN room AS r
  ON r.hotel_id = h.hotel_id
LEFT JOIN booking AS b
       ON b.room_id = r.room_id
      AND b.status <> 'cancelled'
      AND b.stay_period && p.target_period
WHERE c.name IN ('Rome', 'Tokyo')
  AND b.booking_id IS NULL
ORDER BY c.name ASC, estimated_total ASC, h.name ASC, r.room_number ASC;