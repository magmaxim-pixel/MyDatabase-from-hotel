-- вывести топ-5 самых дорогих номеров категорий suite и deluxe
-- с указанием вместимости и цены за ночь.
SELECT room_id, hotel_id, room_number, room_type, capacity, price_per_night
FROM room
WHERE room_type IN ('suite', 'deluxe')
ORDER BY price_per_night DESC, room_id ASC
LIMIT 5;