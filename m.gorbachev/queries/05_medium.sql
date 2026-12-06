-- Для каждого города вывести количество активных отелей и их средний рейтинг
-- (включая города без активных отелей).
SELECT c.name                  AS city_name,
       c.country_code,
       count(h.hotel_id)       AS active_hotels_count,
       round(avg(h.rating), 2) AS avg_rating
FROM city AS c
LEFT JOIN hotel AS h
       ON h.city_id = c.city_id
      AND h.is_active = true
GROUP BY c.city_id, c.name, c.country_code
ORDER BY active_hotels_count DESC, avg_rating DESC NULLS LAST, c.name ASC;