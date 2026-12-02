-- =====================================================================
--  Бізнес-логіка на рівні БД: тригери, функції, представлення
-- =====================================================================

-- 1. Перед додаванням виїзду: якщо кількість вільних місць не вказано,
--    вона дорівнює загальній кількості
CREATE OR REPLACE FUNCTION trg_departure_defaults() RETURNS trigger AS $$
BEGIN
    IF NEW.seats_available IS NULL THEN
        NEW.seats_available := NEW.seats_total;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER departure_defaults
BEFORE INSERT ON departures
FOR EACH ROW EXECUTE FUNCTION trg_departure_defaults();

-- 2. Бронювання: розрахунок вартості та облік вільних місць
CREATE OR REPLACE FUNCTION trg_booking_seats() RETURNS trigger AS $$
DECLARE
    v_free  SMALLINT;
    v_price NUMERIC(10,2);
    v_start DATE;
BEGIN
    IF TG_OP = 'INSERT' THEN
        SELECT seats_available, price, start_date INTO v_free, v_price, v_start
        FROM departures WHERE departure_id = NEW.departure_id FOR UPDATE;

        IF NEW.status <> 'скасоване' THEN
            IF v_free < NEW.persons THEN
                RAISE EXCEPTION 'Недостатньо вільних місць: доступно %, потрібно %', v_free, NEW.persons
                    USING ERRCODE = 'check_violation';
            END IF;
            UPDATE departures SET seats_available = seats_available - NEW.persons
            WHERE departure_id = NEW.departure_id;
        END IF;
        NEW.total_price := v_price * NEW.persons;
        RETURN NEW;
    END IF;

    -- UPDATE
    IF NEW.departure_id <> OLD.departure_id THEN
        RAISE EXCEPTION 'Змінювати виїзд у бронюванні заборонено — створіть нове бронювання'
            USING ERRCODE = 'check_violation';
    END IF;

    SELECT seats_available, price INTO v_free, v_price
    FROM departures WHERE departure_id = NEW.departure_id FOR UPDATE;

    IF OLD.status <> 'скасоване' AND NEW.status = 'скасоване' THEN
        -- скасування повертає місця
        UPDATE departures SET seats_available = seats_available + OLD.persons
        WHERE departure_id = NEW.departure_id;
    ELSIF OLD.status = 'скасоване' AND NEW.status <> 'скасоване' THEN
        IF v_free < NEW.persons THEN
            RAISE EXCEPTION 'Недостатньо вільних місць для відновлення бронювання'
                USING ERRCODE = 'check_violation';
        END IF;
        UPDATE departures SET seats_available = seats_available - NEW.persons
        WHERE departure_id = NEW.departure_id;
    ELSIF NEW.status <> 'скасоване' AND NEW.persons <> OLD.persons THEN
        IF v_free < NEW.persons - OLD.persons THEN
            RAISE EXCEPTION 'Недостатньо вільних місць: доступно ще %', v_free
                USING ERRCODE = 'check_violation';
        END IF;
        UPDATE departures SET seats_available = seats_available - (NEW.persons - OLD.persons)
        WHERE departure_id = NEW.departure_id;
    END IF;

    NEW.total_price := v_price * NEW.persons;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER booking_seats
BEFORE INSERT OR UPDATE ON bookings
FOR EACH ROW EXECUTE FUNCTION trg_booking_seats();

-- Видалення бронювання повертає місця на виїзд
CREATE OR REPLACE FUNCTION trg_booking_delete() RETURNS trigger AS $$
BEGIN
    IF OLD.status <> 'скасоване' THEN
        UPDATE departures SET seats_available = seats_available + OLD.persons
        WHERE departure_id = OLD.departure_id;
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER booking_delete
AFTER DELETE ON bookings
FOR EACH ROW EXECUTE FUNCTION trg_booking_delete();

-- 3. Оплата: заборона переплати та автоматична зміна статусу на «оплачене»
CREATE OR REPLACE FUNCTION trg_payment_check() RETURNS trigger AS $$
DECLARE
    v_total  NUMERIC(12,2);
    v_paid   NUMERIC(12,2);
    v_status VARCHAR(15);
BEGIN
    SELECT total_price, status INTO v_total, v_status FROM bookings WHERE booking_id = NEW.booking_id;
    IF v_status = 'скасоване' THEN
        RAISE EXCEPTION 'Неможливо прийняти оплату за скасоване бронювання'
            USING ERRCODE = 'check_violation';
    END IF;
    SELECT COALESCE(sum(amount), 0) INTO v_paid FROM payments
    WHERE booking_id = NEW.booking_id AND payment_id IS DISTINCT FROM NEW.payment_id;
    IF v_paid + NEW.amount > v_total THEN
        RAISE EXCEPTION 'Сума оплат (%) перевищує вартість бронювання (%)', v_paid + NEW.amount, v_total
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER payment_check
BEFORE INSERT OR UPDATE ON payments
FOR EACH ROW EXECUTE FUNCTION trg_payment_check();

CREATE OR REPLACE FUNCTION trg_payment_status() RETURNS trigger AS $$
BEGIN
    UPDATE bookings b SET status = 'оплачене'
    WHERE b.booking_id = NEW.booking_id
      AND b.status IN ('нове','підтверджене')
      AND (SELECT sum(amount) FROM payments p WHERE p.booking_id = b.booking_id) >= b.total_price;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER payment_status
AFTER INSERT OR UPDATE ON payments
FOR EACH ROW EXECUTE FUNCTION trg_payment_status();

-- 4. Відгук можна залишити лише після завершеної поїздки
CREATE OR REPLACE FUNCTION trg_review_check() RETURNS trigger AS $$
BEGIN
    IF (SELECT status FROM bookings WHERE booking_id = NEW.booking_id) <> 'завершене' THEN
        RAISE EXCEPTION 'Відгук можна додати лише для завершеного бронювання'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER review_check
BEFORE INSERT OR UPDATE ON reviews
FOR EACH ROW EXECUTE FUNCTION trg_review_check();

-- 5. Функція: сума, сплачена клієнтом за всіма бронюваннями
CREATE OR REPLACE FUNCTION client_total_paid(p_client_id INTEGER) RETURNS NUMERIC AS $$
    SELECT COALESCE(sum(p.amount), 0)
    FROM payments p JOIN bookings b ON b.booking_id = p.booking_id
    WHERE b.client_id = p_client_id;
$$ LANGUAGE sql STABLE;

-- 6. Представлення: каталог турів з напрямком, готелем і найближчим виїздом
CREATE OR REPLACE VIEW v_tour_catalog AS
SELECT t.tour_id, t.title, t.tour_type, t.duration_days, t.base_price, t.is_active,
       co.country_id, co.name AS country, ci.city_id, ci.name AS city,
       h.name AS hotel, h.stars, h.meal_plan,
       nd.start_date AS next_start, nd.price AS next_price, nd.seats_available AS next_free,
       (SELECT round(avg(r.rating), 1)
          FROM reviews r JOIN bookings b ON b.booking_id = r.booking_id
          JOIN departures d ON d.departure_id = b.departure_id
         WHERE d.tour_id = t.tour_id) AS avg_rating
FROM tours t
JOIN cities ci    ON ci.city_id = t.city_id
JOIN countries co ON co.country_id = ci.country_id
LEFT JOIN hotels h ON h.hotel_id = t.hotel_id
LEFT JOIN LATERAL (
    SELECT d.start_date, d.price, d.seats_available
    FROM departures d
    WHERE d.tour_id = t.tour_id AND d.start_date >= CURRENT_DATE
    ORDER BY d.start_date LIMIT 1
) nd ON TRUE;

-- 7. Представлення: бронювання з повною інформацією і заборгованістю
CREATE OR REPLACE VIEW v_booking_details AS
SELECT b.booking_id, b.booking_date, b.status, b.persons, b.total_price,
       COALESCE(pay.paid, 0) AS paid,
       CASE WHEN b.status = 'скасоване' THEN 0
            ELSE b.total_price - COALESCE(pay.paid, 0) END AS debt,
       c.client_id, c.last_name || ' ' || c.first_name AS client,
       t.tour_id, t.title AS tour, d.departure_id, d.start_date, d.end_date,
       e.employee_id, e.last_name || ' ' || e.first_name AS manager
FROM bookings b
JOIN clients c    ON c.client_id = b.client_id
JOIN departures d ON d.departure_id = b.departure_id
JOIN tours t      ON t.tour_id = d.tour_id
JOIN employees e  ON e.employee_id = b.employee_id
LEFT JOIN (SELECT booking_id, sum(amount) AS paid FROM payments GROUP BY booking_id) pay
       ON pay.booking_id = b.booking_id;
