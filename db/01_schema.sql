-- =====================================================================
--  Інформаційна система «Туристична агенція» — структура бази даних
--  СУБД: PostgreSQL 15
-- =====================================================================

-- Країни призначення
CREATE TABLE countries (
    country_id     SERIAL       CONSTRAINT cnt_pk PRIMARY KEY,
    name           VARCHAR(60)  NOT NULL CONSTRAINT cnt_name_uq UNIQUE,
    visa_required  BOOLEAN      NOT NULL DEFAULT FALSE,
    currency       CHAR(3)      NOT NULL CONSTRAINT cnt_currency_chk CHECK (currency ~ '^[A-Z]{3}$')
);

-- Міста (курорти) країн
CREATE TABLE cities (
    city_id     SERIAL      CONSTRAINT cty_pk PRIMARY KEY,
    country_id  INTEGER     NOT NULL CONSTRAINT cty_cnt_fk REFERENCES countries(country_id),
    name        VARCHAR(60) NOT NULL,
    CONSTRAINT cty_country_name_uq UNIQUE (country_id, name)
);

-- Готелі
CREATE TABLE hotels (
    hotel_id         SERIAL        CONSTRAINT htl_pk PRIMARY KEY,
    city_id          INTEGER       NOT NULL CONSTRAINT htl_cty_fk REFERENCES cities(city_id),
    name             VARCHAR(100)  NOT NULL,
    stars            SMALLINT      NOT NULL CONSTRAINT htl_stars_chk CHECK (stars BETWEEN 1 AND 5),
    meal_plan        VARCHAR(2)    NOT NULL DEFAULT 'BB'
                     CONSTRAINT htl_meal_chk CHECK (meal_plan IN ('RO','BB','HB','FB','AI')),
    price_per_night  NUMERIC(10,2) NOT NULL CONSTRAINT htl_price_chk CHECK (price_per_night > 0),
    CONSTRAINT htl_city_name_uq UNIQUE (city_id, name)
);

-- Працівники агенції
CREATE TABLE employees (
    employee_id  SERIAL       CONSTRAINT emp_pk PRIMARY KEY,
    last_name    VARCHAR(50)  NOT NULL,
    first_name   VARCHAR(50)  NOT NULL,
    position     VARCHAR(30)  NOT NULL
                 CONSTRAINT emp_position_chk CHECK (position IN ('менеджер','старший менеджер','директор')),
    phone        VARCHAR(20)  NOT NULL CONSTRAINT emp_phone_uq UNIQUE,
    email        VARCHAR(100) NOT NULL CONSTRAINT emp_email_uq UNIQUE,
    hire_date    DATE         NOT NULL DEFAULT CURRENT_DATE
);

-- Тури (пакетні пропозиції)
CREATE TABLE tours (
    tour_id        SERIAL        CONSTRAINT tur_pk PRIMARY KEY,
    title          VARCHAR(120)  NOT NULL CONSTRAINT tur_title_uq UNIQUE,
    city_id        INTEGER       NOT NULL CONSTRAINT tur_cty_fk REFERENCES cities(city_id),
    hotel_id       INTEGER       CONSTRAINT tur_htl_fk REFERENCES hotels(hotel_id) ON DELETE SET NULL,
    tour_type      VARCHAR(20)   NOT NULL
                   CONSTRAINT tur_type_chk CHECK (tour_type IN ('пляжний','екскурсійний','гірськолижний','лікувальний','круїз')),
    duration_days  SMALLINT      NOT NULL CONSTRAINT tur_duration_chk CHECK (duration_days BETWEEN 1 AND 30),
    base_price     NUMERIC(10,2) NOT NULL CONSTRAINT tur_price_chk CHECK (base_price > 0),
    description    TEXT,
    is_active      BOOLEAN       NOT NULL DEFAULT TRUE
);

-- Виїзди (дати конкретних заїздів туру)
CREATE TABLE departures (
    departure_id     SERIAL        CONSTRAINT dep_pk PRIMARY KEY,
    tour_id          INTEGER       NOT NULL CONSTRAINT dep_tur_fk REFERENCES tours(tour_id) ON DELETE CASCADE,
    start_date       DATE          NOT NULL,
    end_date         DATE          NOT NULL,
    seats_total      SMALLINT      NOT NULL CONSTRAINT dep_seats_total_chk CHECK (seats_total > 0),
    seats_available  SMALLINT      NOT NULL,
    price            NUMERIC(10,2) NOT NULL CONSTRAINT dep_price_chk CHECK (price > 0),
    CONSTRAINT dep_dates_chk CHECK (end_date > start_date),
    CONSTRAINT dep_seats_chk CHECK (seats_available BETWEEN 0 AND seats_total),
    CONSTRAINT dep_tour_start_uq UNIQUE (tour_id, start_date)
);

-- Клієнти
CREATE TABLE clients (
    client_id      SERIAL       CONSTRAINT cli_pk PRIMARY KEY,
    last_name      VARCHAR(50)  NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    birth_date     DATE         CONSTRAINT cli_birth_chk CHECK (birth_date > DATE '1900-01-01'),
    phone          VARCHAR(20)  NOT NULL CONSTRAINT cli_phone_uq UNIQUE,
    email          VARCHAR(100) CONSTRAINT cli_email_uq UNIQUE,
    passport_no    VARCHAR(9)   CONSTRAINT cli_passport_uq UNIQUE
                   CONSTRAINT cli_passport_chk CHECK (passport_no ~ '^[A-Z]{2}[0-9]{6}$'),
    registered_at  DATE         NOT NULL DEFAULT CURRENT_DATE
);

-- Бронювання
CREATE TABLE bookings (
    booking_id    SERIAL        CONSTRAINT bkg_pk PRIMARY KEY,
    client_id     INTEGER       NOT NULL CONSTRAINT bkg_cli_fk REFERENCES clients(client_id),
    departure_id  INTEGER       NOT NULL CONSTRAINT bkg_dep_fk REFERENCES departures(departure_id),
    employee_id   INTEGER       NOT NULL CONSTRAINT bkg_emp_fk REFERENCES employees(employee_id),
    booking_date  DATE          NOT NULL DEFAULT CURRENT_DATE,
    persons       SMALLINT      NOT NULL CONSTRAINT bkg_persons_chk CHECK (persons BETWEEN 1 AND 10),
    total_price   NUMERIC(12,2) NOT NULL DEFAULT 0 CONSTRAINT bkg_total_chk CHECK (total_price >= 0),
    status        VARCHAR(15)   NOT NULL DEFAULT 'нове'
                  CONSTRAINT bkg_status_chk CHECK (status IN ('нове','підтверджене','оплачене','скасоване','завершене'))
);

-- Оплати за бронюваннями
CREATE TABLE payments (
    payment_id    SERIAL        CONSTRAINT pay_pk PRIMARY KEY,
    booking_id    INTEGER       NOT NULL CONSTRAINT pay_bkg_fk REFERENCES bookings(booking_id) ON DELETE CASCADE,
    amount        NUMERIC(12,2) NOT NULL CONSTRAINT pay_amount_chk CHECK (amount > 0),
    payment_date  DATE          NOT NULL DEFAULT CURRENT_DATE,
    method        VARCHAR(10)   NOT NULL CONSTRAINT pay_method_chk CHECK (method IN ('готівка','картка','переказ'))
);

-- Відгуки клієнтів про поїздку (не більше одного на бронювання)
CREATE TABLE reviews (
    review_id   SERIAL    CONSTRAINT rev_pk PRIMARY KEY,
    booking_id  INTEGER   NOT NULL CONSTRAINT rev_bkg_fk REFERENCES bookings(booking_id) ON DELETE CASCADE
                          CONSTRAINT rev_booking_uq UNIQUE,
    rating      SMALLINT  NOT NULL CONSTRAINT rev_rating_chk CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    created_at  TIMESTAMP NOT NULL DEFAULT now()
);

-- Індекси для зовнішніх ключів і частих пошукових запитів
CREATE INDEX idx_cities_country     ON cities(country_id);
CREATE INDEX idx_hotels_city        ON hotels(city_id);
CREATE INDEX idx_tours_city         ON tours(city_id);
CREATE INDEX idx_departures_tour    ON departures(tour_id);
CREATE INDEX idx_departures_start   ON departures(start_date);
CREATE INDEX idx_bookings_client    ON bookings(client_id);
CREATE INDEX idx_bookings_departure ON bookings(departure_id);
CREATE INDEX idx_bookings_employee  ON bookings(employee_id);
CREATE INDEX idx_payments_booking   ON payments(booking_id);
CREATE INDEX idx_clients_name       ON clients(lower(last_name), lower(first_name));
