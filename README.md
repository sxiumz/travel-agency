# ІС «Туристична агенція» (курсова робота)

PostgreSQL 15 + Node.js (Express, EJS, Bootstrap) у Docker.

```
docker compose up -d --build
```
Вебзастосунок: http://localhost:3000  ·  БД: localhost:5440 (travel_admin / travel_pass, база travel_agency)

Запити: `docker exec -it travel_db psql -U travel_admin -d travel_agency -f /scripts/04_queries.sql`
