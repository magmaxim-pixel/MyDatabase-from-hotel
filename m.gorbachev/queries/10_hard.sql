-- Определить самый популярный город (или города при равенстве), по общему числу забронированных ночей среди неотменённых броней,
-- а также его долю от всех ночей в системе.
WITH city_nights AS (
    SELECT c.city_id,
           c.name                                           AS city_name,
           c.country_code,
           count(b.booking_id)                              AS bookings_count,
           sum(upper(b.stay_period) - lower(b.stay_period)) AS total_nights,
           sum(b.total_price)                               AS total_revenue
    FROM city AS c
    JOIN hotel AS h
      ON h.city_id = c.city_id
    JOIN room AS r
      ON r.hotel_id = h.hotel_id
    JOIN booking AS b
      ON b.room_id = r.room_id
    WHERE b.status <> 'cancelled'
    GROUP BY c.city_id, c.name, c.country_code
),
ranked AS (
    SELECT city_name,
           country_code,
           bookings_count,
           total_nights,
           total_revenue,
           round(
               100.0 * total_nights / sum(total_nights) OVER (),
               2
           ) AS nights_share_pct,
           rank() OVER (ORDER BY total_nights DESC) AS place
    FROM city_nights
)
SELECT city_name,
       country_code,
       bookings_count,
       total_nights,
       total_revenue,
       nights_share_pct
FROM ranked
WHERE place = 1
ORDER BY city_name ASC;