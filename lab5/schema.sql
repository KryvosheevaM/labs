CREATE TABLE clients (
    client_id         BIGSERIAL PRIMARY KEY,
    phone             VARCHAR(20) NOT NULL,
    email             VARCHAR(100) NOT NULL,
    first_name        VARCHAR(50) NOT NULL,
    last_name         VARCHAR(50) NOT NULL,
    rating            NUMERIC(3,2) NOT NULL DEFAULT 5.00,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
    is_blocked        BOOLEAN NOT NULL DEFAULT FALSE,
    is_corporate      BOOLEAN NOT NULL DEFAULT FALSE,
    company_name      VARCHAR(150),
    CONSTRAINT uq_clients_phone UNIQUE (phone),
    CONSTRAINT uq_clients_email UNIQUE (email),
    CONSTRAINT chk_clients_phone CHECK (phone ~ '^\+[0-9]{10,15}$'),
    CONSTRAINT chk_clients_email CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    CONSTRAINT chk_clients_rating CHECK (rating BETWEEN 1.00 AND 5.00),
    CONSTRAINT chk_clients_corporate CHECK (NOT is_corporate OR company_name IS NOT NULL)
);

CREATE TABLE drivers (
    driver_id           BIGSERIAL PRIMARY KEY,
    phone               VARCHAR(20) NOT NULL,
    first_name          VARCHAR(50) NOT NULL,
    last_name           VARCHAR(50) NOT NULL,
    license_number      VARCHAR(20) NOT NULL,
    license_issued_date DATE NOT NULL,
    rating              NUMERIC(3,2) NOT NULL DEFAULT 5.00,
    total_rides         INTEGER NOT NULL DEFAULT 0,
    status              VARCHAR(20) NOT NULL DEFAULT 'offline',
    registration_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    is_blocked          BOOLEAN NOT NULL DEFAULT FALSE,
    penalty_points      SMALLINT NOT NULL DEFAULT 0,
    CONSTRAINT uq_drivers_phone UNIQUE (phone),
    CONSTRAINT uq_drivers_license_number UNIQUE (license_number),
    CONSTRAINT chk_drivers_phone CHECK (phone ~ '^\+[0-9]{10,15}$'),
    CONSTRAINT chk_drivers_license CHECK (license_number ~ '^[0-9]{2}\s?[0-9]{2}\s?[0-9]{6}$'),
    CONSTRAINT chk_drivers_rating CHECK (rating BETWEEN 1.00 AND 5.00),
    CONSTRAINT chk_drivers_status CHECK (status IN ('online','busy','offline')),
    CONSTRAINT chk_drivers_total_rides CHECK (total_rides >= 0),
    CONSTRAINT chk_drivers_penalty CHECK (penalty_points BETWEEN 0 AND 10)
);

CREATE TABLE cars (
    car_id                 BIGSERIAL PRIMARY KEY,
    driver_id              BIGINT NOT NULL,
    brand                  VARCHAR(50) NOT NULL,
    model                  VARCHAR(50) NOT NULL,
    year                   SMALLINT NOT NULL,
    plate_number           VARCHAR(15) NOT NULL,
    color                  VARCHAR(30) NOT NULL,
    class                  VARCHAR(30) NOT NULL,
    has_child_seat_0_1     BOOLEAN NOT NULL DEFAULT FALSE,
    has_child_seat_1_7     BOOLEAN NOT NULL DEFAULT FALSE,
    has_child_seat_7_12    BOOLEAN NOT NULL DEFAULT FALSE,
    has_conditioner        BOOLEAN NOT NULL DEFAULT FALSE,
    has_wheelchair_lift    BOOLEAN NOT NULL DEFAULT FALSE,
    has_wheelchair_ramp    BOOLEAN NOT NULL DEFAULT FALSE,
    wheelchair_cert_number VARCHAR(50),
    CONSTRAINT uq_cars_plate_number UNIQUE (plate_number),
    CONSTRAINT fk_cars_driver FOREIGN KEY (driver_id)
        REFERENCES drivers (driver_id) ON DELETE RESTRICT,
    CONSTRAINT chk_cars_class CHECK (class IN
        ('econom','comfort','comfort_plus','business','premium','minivan','courier','accessible')),
    CONSTRAINT chk_cars_year CHECK (year BETWEEN 1980 AND 2030),
    CONSTRAINT chk_cars_plate CHECK (char_length(plate_number) BETWEEN 6 AND 15),
    CONSTRAINT chk_cars_wheelchair_cert CHECK (class <> 'accessible' OR
        (wheelchair_cert_number IS NOT NULL AND has_wheelchair_lift = TRUE))
);

CREATE TABLE tariffs (
    tariff_id           BIGSERIAL PRIMARY KEY,
    name                VARCHAR(50) NOT NULL,
    car_class           VARCHAR(30) NOT NULL,
    base_fee            NUMERIC(10,2) NOT NULL,
    per_km_rate         NUMERIC(8,2) NOT NULL,
    per_minute_rate     NUMERIC(8,2) NOT NULL,
    min_price           NUMERIC(10,2) NOT NULL,
    commission_rate     NUMERIC(4,2) NOT NULL,
    waiting_fee_per_min NUMERIC(8,2) NOT NULL,
    free_waiting_min    SMALLINT NOT NULL,
    valid_from          DATE NOT NULL DEFAULT CURRENT_DATE,
    valid_to            DATE,
    CONSTRAINT uq_tariffs_class_valid_from UNIQUE (car_class, valid_from),
    CONSTRAINT chk_tariffs_class CHECK (car_class IN
        ('econom','comfort','comfort_plus','business','premium','minivan','courier','accessible')),
    CONSTRAINT chk_tariffs_rates CHECK (base_fee >= 0 AND per_km_rate >= 0
        AND per_minute_rate >= 0 AND min_price >= 0),
    CONSTRAINT chk_tariffs_commission CHECK (commission_rate BETWEEN 12.00 AND 22.00),
    CONSTRAINT chk_tariffs_waiting CHECK (free_waiting_min >= 0 AND waiting_fee_per_min >= 0),
    CONSTRAINT chk_tariffs_validity CHECK (valid_to IS NULL OR valid_to > valid_from)
);

CREATE TABLE services (
    service_id  BIGSERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description VARCHAR(200) NOT NULL,
    is_paid     BOOLEAN NOT NULL DEFAULT FALSE,
    price       NUMERIC(10,2),
    CONSTRAINT uq_services_name UNIQUE (name),
    CONSTRAINT chk_services_price CHECK (price IS NULL OR price > 0),
    CONSTRAINT chk_services_paid_price CHECK (NOT is_paid OR price IS NOT NULL)
);

CREATE TABLE orders (
    order_id            BIGSERIAL PRIMARY KEY,
    client_id           BIGINT NOT NULL,
    driver_id           BIGINT,
    car_id              BIGINT,
    tariff_id           BIGINT NOT NULL,
    payment_type        VARCHAR(20) NOT NULL,
    status              VARCHAR(20) NOT NULL DEFAULT 'created',
    pickup_address      VARCHAR(200) NOT NULL,
    pickup_lat          NUMERIC(9,6) NOT NULL,
    pickup_lon          NUMERIC(9,6) NOT NULL,
    destination_address VARCHAR(200) NOT NULL,
    dest_lat            NUMERIC(9,6) NOT NULL,
    dest_lon            NUMERIC(9,6) NOT NULL,
    estimated_cost      NUMERIC(10,2) NOT NULL,
    final_cost          NUMERIC(10,2),
    actual_distance_km  NUMERIC(6,2),
    actual_duration_min SMALLINT,
    waiting_cost        NUMERIC(10,2),
    commission_amount   NUMERIC(10,2),
    driver_payout       NUMERIC(10,2),
    is_scheduled        BOOLEAN NOT NULL DEFAULT FALSE,
    scheduled_time      TIMESTAMPTZ,
    created_ts          TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_ts        TIMESTAMPTZ,
    CONSTRAINT fk_orders_client FOREIGN KEY (client_id)
        REFERENCES clients (client_id) ON DELETE RESTRICT,
    CONSTRAINT fk_orders_driver FOREIGN KEY (driver_id)
        REFERENCES drivers (driver_id) ON DELETE SET NULL,
    CONSTRAINT fk_orders_car FOREIGN KEY (car_id)
        REFERENCES cars (car_id) ON DELETE SET NULL,
    CONSTRAINT fk_orders_tariff FOREIGN KEY (tariff_id)
        REFERENCES tariffs (tariff_id) ON DELETE RESTRICT,
    CONSTRAINT chk_orders_status CHECK (status IN
        ('created','searching','assigned','accepted','driver_en_route','arrived','riding','completed','cancelled')),
    CONSTRAINT chk_orders_payment_type CHECK (payment_type IN ('card','cash','corporate')),
    CONSTRAINT chk_orders_coords CHECK (pickup_lat BETWEEN -90 AND 90
        AND pickup_lon BETWEEN -180 AND 180
        AND dest_lat BETWEEN -90 AND 90 AND dest_lon BETWEEN -180 AND 180),
    CONSTRAINT chk_orders_costs CHECK (estimated_cost >= 0
        AND (final_cost IS NULL OR final_cost >= 0)
        AND (waiting_cost IS NULL OR waiting_cost >= 0)
        AND (commission_amount IS NULL OR commission_amount >= 0)
        AND (driver_payout IS NULL OR driver_payout >= 0)),
    CONSTRAINT chk_orders_actuals CHECK ((actual_distance_km IS NULL OR actual_distance_km >= 0)
        AND (actual_duration_min IS NULL OR actual_duration_min >= 0)),
    CONSTRAINT chk_orders_scheduled CHECK (NOT is_scheduled OR scheduled_time IS NOT NULL),
    CONSTRAINT chk_orders_completed_ts CHECK (completed_ts IS NULL OR completed_ts >= created_ts)
);

CREATE TABLE order_services (
    order_service_id    BIGSERIAL PRIMARY KEY,
    order_id            BIGINT NOT NULL,
    service_id          BIGINT NOT NULL,
    price_at_order_time NUMERIC(10,2) NOT NULL,
    CONSTRAINT uq_order_services UNIQUE (order_id, service_id),
    CONSTRAINT fk_order_services_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_services_service FOREIGN KEY (service_id)
        REFERENCES services (service_id) ON DELETE RESTRICT,
    CONSTRAINT chk_order_services_price CHECK (price_at_order_time >= 0)
);

CREATE TABLE payments (
    payment_id     BIGSERIAL PRIMARY KEY,
    order_id       BIGINT NOT NULL,
    amount         NUMERIC(10,2) NOT NULL,
    payment_type   VARCHAR(20) NOT NULL,
    status         VARCHAR(20) NOT NULL DEFAULT 'pending',
    provider       VARCHAR(30) NOT NULL,
    provider_tx_id VARCHAR(50) NOT NULL,
    paid_ts        TIMESTAMPTZ,
    CONSTRAINT uq_payments_provider_tx_id UNIQUE (provider_tx_id),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT chk_payments_amount CHECK (amount > 0),
    CONSTRAINT chk_payments_type CHECK (payment_type IN ('card','cash','corporate')),
    CONSTRAINT chk_payments_status CHECK (status IN ('pending','paid','failed','refunded','cancelled')),
    CONSTRAINT chk_payments_provider CHECK (provider IN ('sberbank','yookassa','tinkoff')),
    CONSTRAINT chk_payments_paid_ts CHECK (status <> 'paid' OR paid_ts IS NOT NULL)
);

CREATE TABLE ratings (
    rating_id        BIGSERIAL PRIMARY KEY,
    order_id         BIGINT NOT NULL,
    rater_type       VARCHAR(10) NOT NULL,
    rater_client_id  BIGINT,
    rater_driver_id  BIGINT,
    target_client_id BIGINT,
    target_driver_id BIGINT,
    rating           SMALLINT NOT NULL,
    comment          VARCHAR(500),
    created_ts       TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ratings_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT fk_ratings_rater_client FOREIGN KEY (rater_client_id)
        REFERENCES clients (client_id) ON DELETE SET NULL,
    CONSTRAINT fk_ratings_rater_driver FOREIGN KEY (rater_driver_id)
        REFERENCES drivers (driver_id) ON DELETE SET NULL,
    CONSTRAINT fk_ratings_target_client FOREIGN KEY (target_client_id)
        REFERENCES clients (client_id) ON DELETE SET NULL,
    CONSTRAINT fk_ratings_target_driver FOREIGN KEY (target_driver_id)
        REFERENCES drivers (driver_id) ON DELETE SET NULL,
    CONSTRAINT chk_ratings_value CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT chk_ratings_rater_type CHECK (rater_type IN ('CLIENT','DRIVER')),
    CONSTRAINT chk_ratings_rater_consistency CHECK (
        (rater_client_id IS NULL AND rater_driver_id IS NULL) OR
        (rater_type = 'CLIENT' AND rater_client_id IS NOT NULL AND rater_driver_id IS NULL) OR
        (rater_type = 'DRIVER' AND rater_driver_id IS NOT NULL AND rater_client_id IS NULL)),
    CONSTRAINT chk_ratings_target_consistency CHECK (
        (target_client_id IS NULL AND target_driver_id IS NULL) OR
        (target_client_id IS NOT NULL AND target_driver_id IS NULL) OR
        (target_client_id IS NULL AND target_driver_id IS NOT NULL))
);

CREATE TABLE complaints (
    complaint_id           BIGSERIAL PRIMARY KEY,
    order_id               BIGINT NOT NULL,
    complainant_client_id  BIGINT,
    complainant_driver_id  BIGINT,
    target_client_id       BIGINT,
    target_driver_id       BIGINT,
    category               VARCHAR(50) NOT NULL,
    description            VARCHAR(500) NOT NULL,
    status                 VARCHAR(20) NOT NULL DEFAULT 'new',
    priority               VARCHAR(10) NOT NULL DEFAULT 'medium',
    resolution             VARCHAR(500),
    created_ts             TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_ts            TIMESTAMPTZ,
    CONSTRAINT fk_complaints_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT fk_complaints_client_complainant FOREIGN KEY (complainant_client_id)
        REFERENCES clients (client_id) ON DELETE SET NULL,
    CONSTRAINT fk_complaints_driver_complainant FOREIGN KEY (complainant_driver_id)
        REFERENCES drivers (driver_id) ON DELETE SET NULL,
    CONSTRAINT fk_complaints_target_client FOREIGN KEY (target_client_id)
        REFERENCES clients (client_id) ON DELETE SET NULL,
    CONSTRAINT fk_complaints_target_driver FOREIGN KEY (target_driver_id)
        REFERENCES drivers (driver_id) ON DELETE SET NULL,
    CONSTRAINT chk_complaints_category CHECK (category IN
        ('driver_rudeness','dirty_interior','route_deviation','overcharge','late_arrival','service_refusal')),
    CONSTRAINT chk_complaints_status CHECK (status IN ('new','in_progress','resolved','rejected')),
    CONSTRAINT chk_complaints_priority CHECK (priority IN ('low','medium','high')),
    CONSTRAINT chk_complaints_complainant CHECK (
        (complainant_client_id IS NULL AND complainant_driver_id IS NULL) OR
        (complainant_client_id IS NOT NULL AND complainant_driver_id IS NULL) OR
        (complainant_client_id IS NULL AND complainant_driver_id IS NOT NULL)),
    CONSTRAINT chk_complaints_target CHECK (
        (target_client_id IS NULL AND target_driver_id IS NULL) OR
        (target_client_id IS NOT NULL AND target_driver_id IS NULL) OR
        (target_client_id IS NULL AND target_driver_id IS NOT NULL)),
    CONSTRAINT chk_complaints_resolved_ts CHECK (resolved_ts IS NULL OR resolved_ts >= created_ts)
);

CREATE INDEX idx_cars_driver_id ON cars (driver_id);
CREATE INDEX idx_orders_client_id ON orders (client_id);
CREATE INDEX idx_orders_driver_id ON orders (driver_id);
CREATE INDEX idx_orders_car_id ON orders (car_id);
CREATE INDEX idx_orders_tariff_id ON orders (tariff_id);
CREATE INDEX idx_order_services_service_id ON order_services (service_id);
CREATE INDEX idx_payments_order_id ON payments (order_id);
CREATE INDEX idx_ratings_rater_client_id ON ratings (rater_client_id);
CREATE INDEX idx_ratings_rater_driver_id ON ratings (rater_driver_id);
CREATE INDEX idx_complaints_order_id ON complaints (order_id);
CREATE INDEX idx_complaints_client_compl ON complaints (complainant_client_id);
CREATE INDEX idx_complaints_driver_compl ON complaints (complainant_driver_id);
CREATE INDEX idx_complaints_target_client ON complaints (target_client_id);
CREATE INDEX idx_complaints_target_driver ON complaints (target_driver_id);
CREATE INDEX idx_drivers_search ON drivers (status, rating DESC) WHERE is_blocked = FALSE;
CREATE INDEX idx_orders_status_created ON orders (status, created_ts DESC);
CREATE INDEX idx_payments_status_paid ON payments (status, paid_ts DESC);
CREATE INDEX idx_complaints_status_priority ON complaints (status, priority DESC);













