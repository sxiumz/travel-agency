-- =====================================================================
--  Типові запити інформаційної системи «Туристична агенція»
-- =====================================================================

-- 1. Пошук турів за країною, типом і бюджетом з найближчими виїздами
SELECT t.title, co.name AS country, ci.name AS city, d.start_date, d.price, d.seats_available
FROM tours t
JOIN cities ci    ON ci.city_id = t.city_id
JOIN countries co ON co.country_id = ci.country_id
JOIN departures d ON d.tour_id = t.tour_id
WHERE co.name = 'Туреччина' AND t.tour_type = 'пляжний'
  AND d.price <= 40000 AND d.start_date >= CURRENT_DATE AND d.seats_available > 0
ORDER BY d.start_date;

-- 2. Найпопулярніші напрямки (кількість туристів і виручка за країнами)
SELECT co.name AS country, count(b.booking_id) AS bookings, sum(b.persons) AS tourists,
       sum(b.total_price) AS revenue
FROM bookings b
JOIN departures d ON d.departure_id = b.departure_id
JOIN tours t      ON t.tour_id = d.tour_id
JOIN cities ci    ON ci.city_id = t.city_id
JOIN countries co ON co.country_id = ci.country_id
WHERE b.status <> 'скасоване'
GROUP BY co.name
ORDER BY revenue DESC;

-- 3. Ефективність менеджерів за поточний рік
SELECT e.last_name || ' ' || e.first_name AS manager, count(*) AS bookings,
       sum(b.total_price) AS sales, round(avg(b.total_price), 2) AS avg_check
FROM bookings b JOIN employees e ON e.employee_id = b.employee_id
WHERE b.status <> 'скасоване' AND b.booking_date >= date_trunc('year', CURRENT_DATE)
GROUP BY manager
ORDER BY sales DESC;

-- 4. Бронювання із заборгованістю (боржники)
SELECT booking_id, client, tour, start_date, total_price, paid, debt
FROM v_booking_details
WHERE debt > 0
ORDER BY start_date;

-- 5. Рейтинг турів за відгуками (не менше двох відгуків)
SELECT t.title, count(r.review_id) AS reviews, round(avg(r.rating), 2) AS rating
FROM reviews r
JOIN bookings b   ON b.booking_id = r.booking_id
JOIN departures d ON d.departure_id = b.departure_id
JOIN tours t      ON t.tour_id = d.tour_id
GROUP BY t.title
HAVING count(r.review_id) >= 2
ORDER BY rating DESC, reviews DESC;

-- 6. Постійні клієнти: більше одного бронювання, загальна сума оплат
SELECT c.last_name || ' ' || c.first_name AS client, c.phone,
       count(b.booking_id) AS trips, client_total_paid(c.client_id) AS total_paid
FROM clients c JOIN bookings b ON b.client_id = c.client_id
WHERE b.status <> 'скасоване'
GROUP BY c.client_id
HAVING count(b.booking_id) > 1
ORDER BY total_paid DESC;

-- 7. Завантаженість виїздів найближчих 60 днів
SELECT t.title, d.start_date, d.seats_total, d.seats_available,
       round(100.0 * (d.seats_total - d.seats_available) / d.seats_total, 1) AS load_pct
FROM departures d JOIN tours t ON t.tour_id = d.tour_id
WHERE d.start_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 60
ORDER BY load_pct DESC;

-- 8. Виручка по місяцях (оплати)
SELECT to_char(date_trunc('month', payment_date), 'YYYY-MM') AS month,
       count(*) AS payments, sum(amount) AS amount
FROM payments
GROUP BY 1 ORDER BY 1;
