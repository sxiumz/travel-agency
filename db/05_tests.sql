-- Перевірка бізнес-правил (кожна команда має завершитися помилкою)
\set ON_ERROR_STOP off
-- 1) замало місць
INSERT INTO bookings (client_id, departure_id, employee_id, persons)
SELECT 1, departure_id, 2, seats_available + 1 FROM departures
WHERE seats_available < 10 ORDER BY seats_available LIMIT 1;
-- 2) переплата
INSERT INTO payments (booking_id, amount, method) VALUES (1, 99999999, 'картка');
-- 3) відгук до незавершеної поїздки
INSERT INTO reviews (booking_id, rating) SELECT booking_id, 5 FROM bookings WHERE status = 'нове' LIMIT 1;
-- 4) некоректний паспорт
INSERT INTO clients (last_name, first_name, phone, passport_no) VALUES ('Тест','Тест','+380000000000','12345');
-- 5) дата завершення раніше дати початку
INSERT INTO departures (tour_id, start_date, end_date, seats_total, price) VALUES (1, '2027-05-10', '2027-05-01', 10, 1000);
