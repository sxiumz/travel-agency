\pset border 2
\pset footer off
\echo
-- 1. Пошук турів за країною, типом і бюджетом з найближчими виїздами
SELECT t.title, co.name AS country, ci.name AS city, d.start_date, d.price, d.seats_available
FROM tours t
JOIN cities ci    ON ci.city_id = t.city_id
JOIN countries co ON co.country_id = ci.country_id
JOIN departures d ON d.tour_id = t.tour_id
WHERE co.name = 'Туреччина' AND t.tour_type = 'пляжний'
  AND d.price <= 40000 AND d.start_date >= CURRENT_DATE AND d.seats_available > 0
ORDER BY d.start_date;
