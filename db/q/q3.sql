\pset border 2
\pset footer off
\echo
-- 3. Ефективність менеджерів за поточний рік
SELECT e.last_name || ' ' || e.first_name AS manager, count(*) AS bookings,
       sum(b.total_price) AS sales, round(avg(b.total_price), 2) AS avg_check
FROM bookings b JOIN employees e ON e.employee_id = b.employee_id
WHERE b.status <> 'скасоване' AND b.booking_date >= date_trunc('year', CURRENT_DATE)
GROUP BY manager
ORDER BY sales DESC;
