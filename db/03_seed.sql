-- =====================================================================
--  Початкове наповнення бази даних тестовими даними
-- =====================================================================
INSERT INTO countries (name, visa_required, currency) VALUES
 ('Туреччина', FALSE, 'TRY'), ('Єгипет', TRUE, 'EGP'), ('Греція', FALSE, 'EUR'),
 ('Іспанія', FALSE, 'EUR'), ('Італія', FALSE, 'EUR'), ('Хорватія', FALSE, 'EUR'),
 ('Австрія', FALSE, 'EUR'), ('Україна', FALSE, 'UAH'), ('ОАЕ', FALSE, 'AED'),
 ('Таїланд', FALSE, 'THB');

INSERT INTO cities (country_id, name) VALUES
 (1,'Анталія'), (1,'Стамбул'), (2,'Хургада'), (2,'Шарм-ель-Шейх'), (3,'Крит'),
 (3,'Афіни'), (4,'Барселона'), (4,'Тенерифе'), (5,'Рим'), (5,'Венеція'),
 (6,'Дубровник'), (7,'Зельден'), (8,'Буковель'), (8,'Трускавець'), (8,'Львів'),
 (9,'Дубай'), (10,'Пхукет');

INSERT INTO hotels (city_id, name, stars, meal_plan, price_per_night) VALUES
 (1,'Rixos Downtown Antalya',5,'AI',5200), (1,'Lara Family Club',4,'AI',3100),
 (2,'Sultanahmet Palace',4,'BB',2900), (3,'Steigenberger Al Dau Beach',5,'AI',4300),
 (4,'Sunrise Arabian Beach',5,'AI',4100), (5,'Aldemar Knossos Royal',5,'HB',6200),
 (6,'Plaka Hotel Athens',3,'BB',2400), (7,'Catalonia Ramblas',4,'BB',3800),
 (8,'Iberostar Bouganville Playa',4,'HB',4600), (9,'Hotel Artemide',4,'BB',4200),
 (10,'Hotel Ai Reali',4,'BB',5100), (11,'Hotel Excelsior Dubrovnik',5,'HB',7400),
 (12,'Hotel Bergland Sölden',4,'HB',6900), (13,'Radisson Blu Resort Bukovel',5,'BB',5600),
 (14,'Шале Грааль',4,'FB',3300), (15,'Готель Жорж',3,'BB',2100),
 (16,'Atlantis The Palm',5,'HB',11500), (17,'Kata Beach Resort',4,'BB',3600);

INSERT INTO employees (last_name, first_name, position, phone, email, hire_date) VALUES
 ('Коваленко','Ірина','директор','+380501110001','kovalenko@travel.ua','2019-03-01'),
 ('Шевчук','Олег','старший менеджер','+380501110002','shevchuk@travel.ua','2020-06-15'),
 ('Бондар','Марина','менеджер','+380501110003','bondar@travel.ua','2021-09-01'),
 ('Ткаченко','Дмитро','менеджер','+380501110004','tkachenko@travel.ua','2022-02-14'),
 ('Мельник','Анна','менеджер','+380501110005','melnyk@travel.ua','2023-05-10'),
 ('Гнатюк','Святослав','менеджер','+380501110006','hnatiuk@travel.ua','2024-08-20');

INSERT INTO tours (title, city_id, hotel_id, tour_type, duration_days, base_price, description) VALUES
 ('Анталія All Inclusive',            1, 1,'пляжний',       8, 38000,'Відпочинок на узбережжі Середземного моря, система «все включено».'),
 ('Сімейний відпочинок у Ларі',       1, 2,'пляжний',      10, 29500,'Готель для сімей з дітьми, аквапарк і дитячий клуб.'),
 ('Стамбул: місто двох континентів',  2, 3,'екскурсійний',  5, 21000,'Айя-Софія, Блакитна мечеть, Гранд-базар, прогулянка Босфором.'),
 ('Хургада: Червоне море',            3, 4,'пляжний',       8, 33500,'Коралові рифи, дайвінг і снорклінг.'),
 ('Шарм-ель-Шейх Premium',            4, 5,'пляжний',      10, 36800,'Відпочинок у затоці Наама-Бей.'),
 ('Крит: острів міфів',               5, 6,'пляжний',       9, 47900,'Пляжі Криту та екскурсія до палацу Кносс.'),
 ('Класичні Афіни',                   6, 7,'екскурсійний',  5, 24500,'Акрополь, Парфенон, мис Суніон.'),
 ('Барселона і Гауді',                7, 8,'екскурсійний',  6, 33900,'Саграда Фамілія, парк Гуель, квартал Готика.'),
 ('Тенерифе: вічна весна',            8, 9,'пляжний',      10, 52400,'Канарські острови, вулкан Тейде.'),
 ('Вічний Рим',                       9,10,'екскурсійний',  6, 35600,'Колізей, Ватикан, фонтан Треві.'),
 ('Романтична Венеція',              10,11,'екскурсійний',  4, 31800,'Гранд-канал, гондоли, острови Мурано і Бурано.'),
 ('Перлина Адріатики',               11,12,'пляжний',       8, 58900,'Старе місто Дубровника і пляжі Адріатики.'),
 ('Гірськолижний Зельден',           12,13,'гірськолижний', 7, 61200,'Льодовики Тіролю, траси для всіх рівнів.'),
 ('Зимовий Буковель',                13,14,'гірськолижний', 5, 27800,'Найбільший гірськолижний курорт України.'),
 ('Оздоровлення у Трускавці',        14,15,'лікувальний',  12, 23900,'Лікувальні води «Нафтуся», SPA та процедури.'),
 ('Різдвяний Львів',                 15,16,'екскурсійний',  3,  8900,'Різдвяний ярмарок, кав''ярні та старе місто.'),
 ('Дубай: розкіш пустелі',           16,17,'пляжний',       7, 89500,'Бурдж-Халіфа, сафарі в пустелі, Palm Jumeirah.'),
 ('Пхукет: тропічний рай',           17,18,'пляжний',      12, 64300,'Острови Пхі-Пхі, тайський масаж, нічні ринки.'),
 ('Круїз грецькими островами',        5, NULL,'круїз',      7, 55700,'Морський круїз: Санторіні, Міконос, Родос.'),
 ('Буковель влітку',                 13,14,'лікувальний',   6, 19900,'Гірське повітря, озеро Молодості, SPA.');

-- Виїзди: для кожного туру 3 минулих і 3 майбутніх дати (детерміновано)
SELECT setseed(0.2026);
INSERT INTO departures (tour_id, start_date, end_date, seats_total, seats_available, price)
SELECT t.tour_id, d.start_date, d.start_date + t.duration_days,
       s.seats, s.seats,
       round(t.base_price * (0.9 + random() * 0.3) / 100) * 100
FROM tours t
CROSS JOIN LATERAL (
    SELECT (DATE '2026-06-15' + (k * 40 + t.tour_id * 3) * INTERVAL '1 day')::date AS start_date
    FROM generate_series(0, 5) AS k
) d
CROSS JOIN LATERAL (SELECT (ARRAY[12, 16, 20, 24, 30])[1 + (t.tour_id % 5)] AS seats) s;

-- Клієнти
INSERT INTO clients (last_name, first_name, birth_date, phone, email, passport_no, registered_at)
SELECT ln, fn,
       DATE '1965-01-01' + (random() * 15000)::int,
       '+38067' || lpad((1000000 + i * 7919 % 8999999)::text, 7, '0'),
       translit || i || '@gmail.com',
       chr(65 + (i % 26)) || chr(65 + ((i * 7) % 26)) || lpad((123456 + i * 3571)::text, 6, '0'),
       DATE '2024-01-01' + (random() * 900)::int
FROM (
    SELECT i,
           (ARRAY['Петренко','Іваненко','Сидоренко','Кравчук','Олійник','Лисенко','Мороз','Савченко',
                  'Руденко','Марченко','Поліщук','Литвиненко','Гончаренко','Захарченко','Павленко',
                  'Кузьменко','Федоренко','Остапенко','Яковенко','Клименко'])[1 + (i % 20)] AS ln,
           (ARRAY['Андрій','Олена','Максим','Наталія','Віктор','Юлія','Сергій','Оксана','Тарас',
                  'Катерина','Богдан','Ірина','Роман','Софія','Денис','Аліна','Микола','Дарина'])[1 + (i * 7 % 18)] AS fn,
           (ARRAY['petrenko','ivanenko','sydorenko','kravchuk','oliinyk','lysenko','moroz','savchenko',
                  'rudenko','marchenko','polishchuk','lytvynenko','honcharenko','zakharchenko','pavlenko',
                  'kuzmenko','fedorenko','ostapenko','yakovenko','klymenko'])[1 + (i % 20)] AS translit
    FROM generate_series(1, 60) AS i
) src;

-- Бронювання (тригер сам рахує вартість і зменшує кількість вільних місць)
INSERT INTO bookings (client_id, departure_id, employee_id, booking_date, persons, status)
SELECT c, d.departure_id, 2 + (n % 5),
       LEAST(d.start_date - (10 + (random() * 50)::int), DATE '2026-12-01'),
       p, 'нове'
FROM (
    SELECT n, 1 + (n * 13 % 60) AS c, 1 + (n * 17 % 120) AS dep, 1 + (n % 3) AS p
    FROM generate_series(1, 170) AS n
) src
JOIN departures d ON d.departure_id = src.dep
WHERE d.seats_available >= src.p;

-- Оплати: минулі поїздки оплачено повністю, майбутні — частково або повністю
INSERT INTO payments (booking_id, amount, payment_date, method)
SELECT b.booking_id,
       CASE WHEN d.start_date < DATE '2026-12-02' OR b.booking_id % 3 = 0 THEN b.total_price
            ELSE round(b.total_price * 0.3, 2) END,
       LEAST(b.booking_date + 2, DATE '2026-12-01'),
       (ARRAY['готівка','картка','переказ'])[1 + (b.booking_id % 3)]
FROM bookings b JOIN departures d ON d.departure_id = b.departure_id
WHERE b.booking_id % 7 <> 0;

-- Поїздки, що вже відбулися, — завершені; частину майбутніх підтверджено або скасовано
UPDATE bookings b SET status = 'завершене'
FROM departures d
WHERE d.departure_id = b.departure_id AND d.end_date < DATE '2026-12-02' AND b.status = 'оплачене';

-- неоплачені бронювання на поїздки, що вже минули, вважаються скасованими
UPDATE bookings b SET status = 'скасоване'
FROM departures d
WHERE d.departure_id = b.departure_id AND d.start_date < DATE '2026-12-02' AND b.status = 'нове';

UPDATE bookings SET status = 'підтверджене' WHERE status = 'нове' AND booking_id % 2 = 0;
UPDATE bookings SET status = 'скасоване'   WHERE status = 'нове' AND booking_id % 7 = 0;

-- Відгуки до завершених поїздок
INSERT INTO reviews (booking_id, rating, comment, created_at)
SELECT b.booking_id,
       (ARRAY[5,5,4,5,4,3,5,4])[1 + (b.booking_id % 8)],
       (ARRAY['Чудовий відпочинок, усе як в описі!',
              'Гарний готель, привітний персонал.',
              'Трохи затримали трансфер, але загалом добре.',
              'Неймовірні екскурсії, рекомендую.',
              'Хороше співвідношення ціни та якості.',
              'Очікували більшого від харчування.',
              'Поїдемо ще раз з цією агенцією!',
              'Менеджер допоміг з усіма питаннями.'])[1 + (b.booking_id % 8)],
       d.end_date + 3
FROM bookings b JOIN departures d ON d.departure_id = b.departure_id
WHERE b.status = 'завершене' AND b.booking_id % 4 <> 1;
