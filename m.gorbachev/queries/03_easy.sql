-- вывести все уникальные комбинации типа номера и его вместимости, представленные в каталоге.
SELECT DISTINCT room_type, capacity
FROM room
ORDER BY room_type ASC, capacity ASC;