-- Вывести гостей, совершивших 2 и более неотменённых бронирований,
-- с подсчётом числа броней, суммарных трат и среднего чека.
SELECT g.guest_id,
       g.first_name || ' ' || g.last_name AS guest_name,
       g.email,
       count(b.booking_id)                AS bookings_count,
       sum(b.total_price)                 AS total_spent,
       round(avg(b.total_price), 2)       AS avg_check
FROM guest AS g
JOIN booking AS b
  ON b.guest_id = g.guest_id
WHERE b.status <> 'cancelled'
GROUP BY g.guest_id, g.first_name, g.last_name, g.email
HAVING count(b.booking_id) >= 2
ORDER BY total_spent DESC, bookings_count DESC, g.guest_id ASC;