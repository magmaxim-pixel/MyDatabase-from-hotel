-- Вывести активные отели, в которых одновременно есть бесплатный Wi-Fi
-- и бесплатная парковка, с указанием города и звёздности.
SELECT c.name AS city_name,
       h.name AS hotel_name,
       h.stars,
       h.rating
FROM hotel AS h
JOIN city AS c
  ON c.city_id = h.city_id
JOIN hotel_amenity AS ha
  ON ha.hotel_id = h.hotel_id
JOIN amenity AS a
  ON a.amenity_id = ha.amenity_id
WHERE h.is_active = true
  AND ha.is_free = true
  AND a.code IN ('wifi', 'parking')
GROUP BY c.name, h.hotel_id, h.name, h.stars, h.rating
HAVING count(DISTINCT a.code) = 2
ORDER BY h.stars DESC, h.rating DESC NULLS LAST, h.name ASC;