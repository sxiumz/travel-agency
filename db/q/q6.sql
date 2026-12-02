\pset border 2
\pset footer off
\echo
-- 6. Постійні клієнти: більше одного бронювання, загальна сума оплат
SELECT c.last_name || ' ' || c.first_name AS client, c.phone,
       count(b.booking_id) AS trips, client_total_paid(c.client_id) AS total_paid
FROM clients c JOIN bookings b ON b.client_id = c.client_id
WHERE b.status <> 'скасоване'
GROUP BY c.client_id
HAVING count(b.booking_id) > 1
ORDER BY total_paid DESC
LIMIT 12;
