\pset border 2
\pset footer off
\echo
-- 5. Рейтинг турів за відгуками (не менше двох відгуків)
SELECT t.title, count(r.review_id) AS reviews, round(avg(r.rating), 2) AS rating
FROM reviews r
JOIN bookings b   ON b.booking_id = r.booking_id
JOIN departures d ON d.departure_id = b.departure_id
JOIN tours t      ON t.tour_id = d.tour_id
GROUP BY t.title
HAVING count(r.review_id) >= 2
ORDER BY rating DESC, reviews DESC;
