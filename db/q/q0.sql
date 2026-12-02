\pset border 2
\pset footer off
SELECT 'countries' AS "Таблиця", count(*) AS "Рядків" FROM countries UNION ALL
SELECT 'cities', count(*) FROM cities UNION ALL
SELECT 'hotels', count(*) FROM hotels UNION ALL
SELECT 'employees', count(*) FROM employees UNION ALL
SELECT 'tours', count(*) FROM tours UNION ALL
SELECT 'departures', count(*) FROM departures UNION ALL
SELECT 'clients', count(*) FROM clients UNION ALL
SELECT 'bookings', count(*) FROM bookings UNION ALL
SELECT 'payments', count(*) FROM payments UNION ALL
SELECT 'reviews', count(*) FROM reviews;
