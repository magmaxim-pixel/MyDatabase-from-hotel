-- Рейтинг отелей внутри каждого города по суммарной выручке
-- от неотменённых бронирований (учитываются отели с 2 и более бронями;
-- одинаковая выручка даёт одинаковое место).
WITH hotel_stats AS (
    SELECT h.city_id,
           h.hotel_id,
           h.name              AS hotel_name,
           count(b.booking_id) AS bookings_count,
           sum(b.total_price)  AS total_revenue
    FROM hotel AS h
    JOIN room AS r
      ON r.hotel_id = h.hotel_id
    JOIN booking AS b
      ON b.room_id = r.room_id
    WHERE b.status <> 'cancelled'
    GROUP BY h.city_id, h.hotel_id, h.name
    HAVING count(b.booking_id) >= 2
)
SELECT c.name AS city_name,
       hs.hotel_name,
       hs.bookings_count,
       hs.total_revenue,
       rank() OVER (
           PARTITION BY hs.city_id
           ORDER BY hs.total_revenue DESC
       ) AS city_rank
FROM hotel_stats AS hs
JOIN city AS c
  ON c.city_id = hs.city_id
ORDER BY c.name ASC, city_rank ASC, hs.hotel_name ASC;