// Підключення до PostgreSQL через пул з'єднань
const { Pool, types } = require('pg');

// DATE повертаємо рядком 'YYYY-MM-DD', NUMERIC — числом
types.setTypeParser(1082, v => v);
types.setTypeParser(1700, v => parseFloat(v));
types.setTypeParser(20, v => parseInt(v, 10));

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: Number(process.env.DB_PORT || 5432),
  user: process.env.DB_USER || 'travel_admin',
  password: process.env.DB_PASSWORD || 'travel_pass',
  database: process.env.DB_NAME || 'travel_agency',
  max: 10
});

const query = (text, params) => pool.query(text, params).then(r => r.rows);
const one = (text, params) => query(text, params).then(r => r[0]);

module.exports = { pool, query, one };
