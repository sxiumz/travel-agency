const router = require('express').Router();
const db = require('../db');

const TYPES = ['пляжний', 'екскурсійний', 'гірськолижний', 'лікувальний', 'круїз'];

// Каталог турів з пошуком і фільтрами
router.get('/', async (req, res, next) => {
  try {
    const f = { q: req.query.q || '', country: req.query.country || '', type: req.query.type || '',
                maxPrice: req.query.maxPrice || '', onlyFree: req.query.onlyFree === '1' };
    const where = [], params = [];
    if (f.q)        { params.push('%' + f.q + '%'); where.push(`(title ILIKE $${params.length} OR city ILIKE $${params.length})`); }
    if (f.country)  { params.push(f.country);       where.push(`country_id = $${params.length}`); }
    if (f.type)     { params.push(f.type);          where.push(`tour_type = $${params.length}`); }
    if (f.maxPrice) { params.push(f.maxPrice);      where.push(`COALESCE(next_price, base_price) <= $${params.length}`); }
    if (f.onlyFree) where.push('next_free > 0');
    const tours = await db.query(
      `SELECT * FROM v_tour_catalog ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
       ORDER BY is_active DESC, title`, params);
    const countries = await db.query('SELECT country_id, name FROM countries ORDER BY name');
    res.render('tours/list', { title: 'Тури', tours, countries, types: TYPES, f });
  } catch (e) { next(e); }
});

async function formData() {
  const cities = await db.query(`SELECT ci.city_id, co.name || ', ' || ci.name AS name
                                 FROM cities ci JOIN countries co USING (country_id) ORDER BY 2`);
  const hotels = await db.query(`SELECT hotel_id, city_id, name || ' ' || stars || '★ (' || meal_plan || ')' AS name
                                 FROM hotels ORDER BY name`);
  return { cities, hotels, types: TYPES };
}

router.get('/new', async (req, res, next) => {
  try { res.render('tours/form', { title: 'Новий тур', tour: {}, ...(await formData()) }); }
  catch (e) { next(e); }
});

router.post('/', async (req, res, next) => {
  try {
    const b = req.body;
    const t = await db.one(
      `INSERT INTO tours (title, city_id, hotel_id, tour_type, duration_days, base_price, description)
       VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING tour_id`,
      [b.title, b.city_id, b.hotel_id || null, b.tour_type, b.duration_days, b.base_price, b.description]);
    res.redirect(`/tours/${t.tour_id}?msg=Тур додано`);
  } catch (e) { next(e); }
});

// Картка туру: виїзди та відгуки
router.get('/:id', async (req, res, next) => {
  try {
    const tour = await db.one('SELECT * FROM v_tour_catalog WHERE tour_id = $1', [req.params.id]);
    if (!tour) return res.redirect('/tours?err=Тур не знайдено');
    const t = await db.one('SELECT description FROM tours WHERE tour_id = $1', [req.params.id]);
    const departures = await db.query(
      `SELECT d.*, (SELECT count(*) FROM bookings b WHERE b.departure_id = d.departure_id
                    AND b.status <> 'скасоване') AS bookings
       FROM departures d WHERE tour_id = $1 ORDER BY start_date`, [req.params.id]);
    const reviews = await db.query(
      `SELECT r.rating, r.comment, r.created_at::date AS created, c.last_name || ' ' || c.first_name AS client
       FROM reviews r JOIN bookings b USING (booking_id) JOIN clients c USING (client_id)
       JOIN departures d USING (departure_id) WHERE d.tour_id = $1 ORDER BY r.created_at DESC`, [req.params.id]);
    res.render('tours/show', { title: tour.title, tour, description: t.description, departures, reviews });
  } catch (e) { next(e); }
});

router.get('/:id/edit', async (req, res, next) => {
  try {
    const tour = await db.one('SELECT * FROM tours WHERE tour_id = $1', [req.params.id]);
    res.render('tours/form', { title: 'Редагування туру', tour, ...(await formData()) });
  } catch (e) { next(e); }
});

router.post('/:id', async (req, res, next) => {
  try {
    const b = req.body;
    await db.query(
      `UPDATE tours SET title=$1, city_id=$2, hotel_id=$3, tour_type=$4, duration_days=$5,
              base_price=$6, description=$7, is_active=$8 WHERE tour_id=$9`,
      [b.title, b.city_id, b.hotel_id || null, b.tour_type, b.duration_days, b.base_price,
       b.description, b.is_active === 'on', req.params.id]);
    res.redirect(`/tours/${req.params.id}?msg=Зміни збережено`);
  } catch (e) { next(e); }
});

router.post('/:id/delete', async (req, res, next) => {
  try {
    await db.query('DELETE FROM tours WHERE tour_id = $1', [req.params.id]);
    res.redirect('/tours?msg=Тур видалено');
  } catch (e) { next(e); }
});

// Додавання виїзду до туру
router.post('/:id/departures', async (req, res, next) => {
  try {
    const b = req.body;
    await db.query(
      `INSERT INTO departures (tour_id, start_date, end_date, seats_total, price)
       VALUES ($1, $2, $2::date + (SELECT duration_days FROM tours WHERE tour_id = $1), $3, $4)`,
      [req.params.id, b.start_date, b.seats_total, b.price]);
    res.redirect(`/tours/${req.params.id}?msg=Виїзд додано`);
  } catch (e) { next(e); }
});

module.exports = router;
