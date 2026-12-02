const router = require('express').Router();
const db = require('../db');

router.get('/', async (req, res, next) => {
  try {
    const stats = await db.one(`
      SELECT (SELECT count(*) FROM tours WHERE is_active)                       AS tours,
             (SELECT count(*) FROM clients)                                     AS clients,
             (SELECT count(*) FROM bookings WHERE status IN ('нове','підтверджене','оплачене')) AS active,
             (SELECT COALESCE(sum(amount),0) FROM payments
               WHERE payment_date >= date_trunc('year', CURRENT_DATE))          AS revenue`);
    const upcoming = await db.query(`
      SELECT d.departure_id, t.tour_id, t.title, d.start_date, d.end_date, d.price,
             d.seats_total, d.seats_available
      FROM departures d JOIN tours t ON t.tour_id = d.tour_id
      WHERE d.start_date >= CURRENT_DATE
      ORDER BY d.start_date LIMIT 8`);
    const recent = await db.query(`
      SELECT booking_id, client, tour, start_date, total_price, status
      FROM v_booking_details ORDER BY booking_id DESC LIMIT 6`);
    res.render('home', { title: 'Головна', stats, upcoming, recent });
  } catch (e) { next(e); }
});

module.exports = router;
