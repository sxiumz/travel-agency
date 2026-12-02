\pset border 2
\pset footer off
\echo
-- 7. Завантаженість виїздів найближчих 60 днів
SELECT t.title, d.start_date, d.seats_total, d.seats_available,
       round(100.0 * (d.seats_total - d.seats_available) / d.seats_total, 1) AS load_pct
FROM departures d JOIN tours t ON t.tour_id = d.tour_id
WHERE d.start_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 60
ORDER BY load_pct DESC
LIMIT 12;
