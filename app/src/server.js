const path = require('path');
const express = require('express');
const db = require('./db');

const app = express();
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, '..', 'views'));
app.use(express.urlencoded({ extended: true }));
app.use('/static', express.static(path.join(__dirname, '..', 'public')));
app.use('/bootstrap', express.static(path.join(__dirname, '..', 'node_modules', 'bootstrap', 'dist')));

// Спільні змінні для всіх шаблонів: повідомлення, форматування
app.use((req, res, next) => {
  res.locals.msg = req.query.msg || null;
  res.locals.err = req.query.err || null;
  res.locals.path = req.path;
  res.locals.money = v => Number(v || 0).toLocaleString('uk-UA', { minimumFractionDigits: 0 }) + ' ₴';
  res.locals.date = v => v ? v.split('-').reverse().join('.') : '—';
  next();
});

app.use('/', require('./routes/home'));
app.use('/tours', require('./routes/tours'));
app.use('/clients', require('./routes/clients'));
app.use('/bookings', require('./routes/bookings'));
app.use('/reports', require('./routes/reports'));

// Обробка помилок: повідомлення СУБД (тригери, обмеження) повертаємо користувачу
app.use((err, req, res, next) => {
  console.error(err.message);
  const back = req.get('Referer') || '/';
  const url = new URL(back, 'http://x');
  url.searchParams.delete('msg');
  url.searchParams.set('err', translate(err));
  res.redirect(url.pathname + url.search);
});

function translate(err) {
  const map = {
    '23505': 'Запис з такими унікальними даними вже існує',
    '23503': 'Операцію заборонено: на запис посилаються інші дані',
    '22P02': 'Некоректний формат введених даних'
  };
  if (err.code === '23514' && err.constraint) return 'Порушено обмеження перевірки: ' + err.constraint;
  return map[err.code] || err.message;
}

const PORT = process.env.PORT || 3000;
(async function start(attempt = 1) {
  try {
    await db.query('SELECT 1');
    app.listen(PORT, () => console.log(`Туристична агенція: http://localhost:${PORT}`));
  } catch (e) {
    if (attempt > 20) throw e;
    console.log('Очікування БД…', e.message);
    setTimeout(() => start(attempt + 1), 2000);
  }
})();
