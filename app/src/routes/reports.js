const router = require('express').Router();
const db = require('../db');

router.get('/', async (req, res, next) => {
  try {
    const destinations = await db.query(`
      SELECT co.name AS country, count(b.booking_id) AS bookings, sum(b.persons) AS tourists,
             sum(b.total_price) AS revenue
      FROM bookings b JOIN departures d USING (departure_id) JOIN tours t USING (tour_id)
      JOIN cities ci ON ci.city_id = t.city_id JOIN countries co ON co.country_id = ci.country_id
      WHERE b.status <> 'скасоване' GROUP BY co.name ORDER BY revenue DESC`);
    const managers = await db.query(`
      SELECT e.last_name || ' ' || e.first_name AS manager, count(*) AS bookings,
             sum(b.total_price) AS sales, round(avg(b.total_price), 2) AS avg_check
      FROM bookings b JOIN employees e USING (employee_id)
      WHERE b.status <> 'скасоване' AND b.booking_date >= date_trunc('year', CURRENT_DATE)
      GROUP BY manager ORDER BY sales DESC`);
    const rating = await db.query(`
      SELECT t.tour_id, t.title, count(r.review_id) AS reviews, round(avg(r.rating), 2) AS rating
      FROM reviews r JOIN bookings b USING (booking_id) JOIN departures d USING (departure_id)
      JOIN tours t USING (tour_id) GROUP BY t.tour_id, t.title HAVING count(r.review_id) >= 2
      ORDER BY rating DESC, reviews DESC`);
    const debtors = await db.query(`
      SELECT booking_id, client, tour, start_date, total_price, paid, debt
      FROM v_booking_details WHERE debt > 0 ORDER BY start_date`);
    const monthly = await db.query(`
      SELECT to_char(date_trunc('month', payment_date), 'YYYY-MM') AS month, count(*) AS payments,
             sum(amount) AS amount FROM payments GROUP BY 1 ORDER BY 1`);
    res.render('reports', { title: 'Звіти', destinations, managers, rating, debtors, monthly });
  } catch (e) { next(e); }
});

module.exports = router;
