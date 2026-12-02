const router = require('express').Router();
const db = require('../db');

router.get('/', async (req, res, next) => {
  try {
    const q = req.query.q || '';
    const clients = await db.query(
      `SELECT c.*, count(b.booking_id) FILTER (WHERE b.status <> 'скасоване') AS trips,
              client_total_paid(c.client_id) AS paid
       FROM clients c LEFT JOIN bookings b USING (client_id)
       WHERE $1 = '' OR c.last_name ILIKE $1 || '%' OR c.first_name ILIKE $1 || '%'
             OR c.phone LIKE '%' || $1 || '%' OR c.passport_no ILIKE $1 || '%'
       GROUP BY c.client_id ORDER BY c.last_name, c.first_name`, [q]);
    res.render('clients/list', { title: 'Клієнти', clients, q });
  } catch (e) { next(e); }
});

router.get('/new', (req, res) => res.render('clients/form', { title: 'Новий клієнт', person: {} }));

router.post('/', async (req, res, next) => {
  try {
    const b = req.body;
    const c = await db.one(
      `INSERT INTO clients (last_name, first_name, birth_date, phone, email, passport_no)
       VALUES ($1,$2,$3,$4,$5,$6) RETURNING client_id`,
      [b.last_name, b.first_name, b.birth_date || null, b.phone, b.email || null, b.passport_no || null]);
    res.redirect(`/clients/${c.client_id}?msg=Клієнта додано`);
  } catch (e) { next(e); }
});

router.get('/:id', async (req, res, next) => {
  try {
    const client = await db.one('SELECT *, client_total_paid(client_id) AS paid FROM clients WHERE client_id = $1', [req.params.id]);
    if (!client) return res.redirect('/clients?err=Клієнта не знайдено');
    const bookings = await db.query('SELECT * FROM v_booking_details WHERE client_id = $1 ORDER BY start_date DESC', [req.params.id]);
    res.render('clients/show', { title: client.last_name + ' ' + client.first_name, person: client, bookings });
  } catch (e) { next(e); }
});

router.get('/:id/edit', async (req, res, next) => {
  try {
    const client = await db.one('SELECT * FROM clients WHERE client_id = $1', [req.params.id]);
    res.render('clients/form', { title: 'Редагування клієнта', person: client });
  } catch (e) { next(e); }
});

router.post('/:id', async (req, res, next) => {
  try {
    const b = req.body;
    await db.query(
      `UPDATE clients SET last_name=$1, first_name=$2, birth_date=$3, phone=$4, email=$5, passport_no=$6
       WHERE client_id=$7`,
      [b.last_name, b.first_name, b.birth_date || null, b.phone, b.email || null, b.passport_no || null, req.params.id]);
    res.redirect(`/clients/${req.params.id}?msg=Дані клієнта оновлено`);
  } catch (e) { next(e); }
});

router.post('/:id/delete', async (req, res, next) => {
  try {
    await db.query('DELETE FROM clients WHERE client_id = $1', [req.params.id]);
    res.redirect('/clients?msg=Клієнта видалено');
  } catch (e) { next(e); }
});

module.exports = router;
