\pset border 2
\pset footer off
\echo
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
