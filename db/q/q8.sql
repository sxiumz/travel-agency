\pset border 2
\pset footer off
\echo
-- 8. Виручка по місяцях (оплати)
SELECT to_char(date_trunc('month', payment_date), 'YYYY-MM') AS month,
       count(*) AS payments, sum(amount) AS amount
FROM payments
GROUP BY 1 ORDER BY 1;
