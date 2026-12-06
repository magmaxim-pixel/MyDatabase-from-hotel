-- посчитать статистику бронирований по каждому статусу: 
-- общее число броней
-- сколько из них содержат особые пожелания (special_requests)
-- общую сумму и средний чек.
SELECT status,
       count(*)                 AS bookings_count,
       count(special_requests)  AS with_requests_count,
       sum(total_price)         AS total_amount,
       round(avg(total_price), 2) AS avg_price
FROM booking
GROUP BY status
ORDER BY bookings_count DESC, status ASC;