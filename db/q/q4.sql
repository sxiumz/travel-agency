\pset border 2
\pset footer off
\echo
-- 4. Бронювання із заборгованістю (боржники)
SELECT booking_id, client, tour, start_date, total_price, paid, debt
FROM v_booking_details
WHERE debt > 0
ORDER BY start_date
LIMIT 12;
