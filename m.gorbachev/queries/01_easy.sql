-- вывести активные отели категории 4–5 звёзд с известным рейтингом от 8.5 и выше
-- отсортированные по убыванию рейтинга и названию.
SELECT hotel_id, name, stars, rating, address
FROM hotel
WHERE is_active = true
  AND stars >= 4
  AND rating IS NOT NULL
  AND rating >= 8.5
ORDER BY rating DESC, stars DESC, name ASC;