const router = require('express').Router();
const db = require('../db');

const STATUSES = ['нове', 'підтверджене', 'оплачене', 'скасоване', 'завершене'];

router.get('/', async (req, res, next) => {
  try {
    const f = { status: req.query.status || '', manager: req.query.manager || '', debt: req.query.debt === '1' };
    const where = [], params = [];
    if (f.status)  { params.push(f.status);  where.push(`status = $${params.length}`); }
    if (f.manager) { params.push(f.manager); where.push(`employee_id = $${params.length}`); }
    if (f.debt) where.push('debt > 0');
    const bookings = await db.query(
      `SELECT * FROM v_booking_details ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
       ORDER BY booking_id DESC`, params);
    const managers = await db.query(`SELECT employee_id, last_name || ' ' || first_name AS name FROM employees ORDER BY 2`);
    res.render('bookings/list', { title: 'Бронювання', bookings, managers, statuses: STATUSES, f });
  } catch (e) { next(e); }
});

router.get('/new', async (req, res, next) => {
  try {
    const clients = await db.query(`SELECT client_id, last_name || ' ' || first_name || ' (' || phone || ')' AS name FROM clients ORDER BY 2`);
    const departures = await db.query(
      `SELECT d.departure_id, t.title, d.start_date, d.price, d.seats_available
       FROM departures d JOIN tours t USING (tour_id)
       WHERE d.start_date > CURRENT_DATE AND d.seats_available > 0 AND t.is_active
       ORDER BY d.start_date`);
    const managers = await db.query(`SELECT employee_id, last_name || ' ' || first_name AS name FROM employees ORDER BY 2`);
    res.render('bookings/form', { title: 'Нове бронювання', clients, departures, managers,
      sel: { client: req.query.client, departure: req.query.departure } });
  } catch (e) { next(e); }
});

router.post('/', async (req, res, next) => {
  try {
    const b = req.body;
    const r = await db.one(
      `INSERT INTO bookings (client_id, departure_id, employee_id, persons)
       VALUES ($1,$2,$3,$4) RETURNING booking_id`,
      [b.client_id, b.departure_id, b.employee_id, b.persons]);
    res.redirect(`/bookings/${r.booking_id}?msg=Бронювання створено`);
  } catch (e) { next(e); }
});

router.get('/:id', async (req, res, next) => {
  try {
    const booking = await db.one('SELECT * FROM v_booking_details WHERE booking_id = $1', [req.params.id]);
    if (!booking) return res.redirect('/bookings?err=Бронювання не знайдено');
    const payments = await db.query('SELECT * FROM payments WHERE booking_id = $1 ORDER BY payment_date', [req.params.id]);
    const review = await db.one('SELECT * FROM reviews WHERE booking_id = $1', [req.params.id]);
    res.render('bookings/show', { title: 'Бронювання №' + booking.booking_id, booking, payments, review, statuses: STATUSES });
  } catch (e) { next(e); }
});

router.post('/:id/status', async (req, res, next) => {
  try {
    await db.query('UPDATE bookings SET status = $1 WHERE booking_id = $2', [req.body.status, req.params.id]);
    res.redirect(`/bookings/${req.params.id}?msg=Статус змінено`);
  } catch (e) { next(e); }
});

router.post('/:id/payments', async (req, res, next) => {
  try {
    await db.query('INSERT INTO payments (booking_id, amount, method) VALUES ($1,$2,$3)',
      [req.params.id, req.body.amount, req.body.method]);
    res.redirect(`/bookings/${req.params.id}?msg=Оплату зараховано`);
  } catch (e) { next(e); }
});

router.post('/:id/review', async (req, res, next) => {
  try {
    await db.query('INSERT INTO reviews (booking_id, rating, comment) VALUES ($1,$2,$3)',
      [req.params.id, req.body.rating, req.body.comment || null]);
    res.redirect(`/bookings/${req.params.id}?msg=Відгук збережено`);
  } catch (e) { next(e); }
});

router.post('/:id/delete', async (req, res, next) => {
  try {
    await db.query('DELETE FROM bookings WHERE booking_id = $1', [req.params.id]);
    res.redirect('/bookings?msg=Бронювання видалено');
  } catch (e) { next(e); }
});

module.exports = router;
