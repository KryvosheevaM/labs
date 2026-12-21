-- ЛР № 5. Задание 2.2. Наполнение базы taxi_db тестовыми данными
-- Порядок: сначала родительские таблицы, затем дочерние (по внешним ключам)

-- 1. clients
INSERT INTO clients (client_id, phone, email, first_name, last_name, rating, registration_date, is_blocked, is_corporate, company_name) VALUES
(1, '+79161234501', 'ivanov@mail.ru',     'Иван',    'Иванов',   4.85, '2024-02-10', FALSE, FALSE, NULL),
(2, '+79161234502', 'petrova@mail.ru',    'Мария',   'Петрова',  4.92, '2024-05-12', FALSE, FALSE, NULL),
(3, '+79161234503', 'sidorov@gmail.com',  'Алексей', 'Сидоров',  4.10, '2024-08-01', FALSE, FALSE, NULL),
(4, '+79161234504', 'smirnova@yandex.ru', 'Ольга',   'Смирнова', 4.55, '2025-01-15', FALSE, FALSE, NULL),
(5, '+79161234505', 'ooo_alfa@mail.ru',   'Павел',   'Волков',   4.30, '2025-03-20', FALSE, TRUE,  'ООО Альфа-Транс'),
(6, '+79161234506', 'kuznetsov@mail.ru',  'Дмитрий', 'Кузнецов', 3.75, '2025-06-01', TRUE,  FALSE, NULL);

-- 2. drivers
INSERT INTO drivers (driver_id, phone, first_name, last_name, license_number, license_issued_date, rating, total_rides, status, registration_date, is_blocked, penalty_points) VALUES
(1, '+79169876501', 'Сергей',  'Морозов', '77 01 123456', '2018-05-14', 4.90, 1240, 'online',  '2023-03-01', FALSE, 0),
(2, '+79169876502', 'Андрей',  'Петухов', '77 02 234561', '2016-03-22', 4.70,  890, 'busy',    '2023-04-10', FALSE, 0),
(3, '+79169876503', 'Виктор',  'Орлов',   '77 03 345612', '2019-07-30', 4.40,  410, 'offline', '2023-06-15', FALSE, 3),
(4, '+79169876504', 'Игорь',   'Соколов', '50 04 456123', '2021-01-10', 4.95, 2100, 'online',  '2024-01-05', FALSE, 0),
(5, '+79169876505', 'Наталья', 'Зайцева', '77 05 561234', '2020-09-01', 4.60,  640, 'busy',    '2024-02-20', FALSE, 0),
(6, '+79169876506', 'Евгений', 'Лапин',   '77 06 612345', '2015-11-05', 4.05, 1500, 'offline', '2022-11-30', TRUE, 10);

-- 3. cars
INSERT INTO cars (car_id, driver_id, brand, model, year, plate_number, color, class,
                  has_child_seat_0_1, has_child_seat_1_7, has_child_seat_7_12,
                  has_conditioner, has_wheelchair_lift, has_wheelchair_ramp, wheelchair_cert_number) VALUES
(1, 1, 'Kia',        'Rio',     2021, 'А123ВС77', 'белый',       'econom',   FALSE, TRUE,  FALSE, TRUE,  FALSE, FALSE, NULL),
(2, 2, 'Toyota',     'Camry',   2022, 'В456ЕК77', 'чёрный',      'business', FALSE, FALSE, FALSE, TRUE,  FALSE, FALSE, NULL),
(3, 3, 'Skoda',      'Octavia', 2020, 'Е789КМ77', 'серый',       'comfort',  TRUE,  TRUE,  FALSE, TRUE,  FALSE, FALSE, NULL),
(4, 4, 'Hyundai',    'Solaris', 2019, 'К321МН50', 'серебристый', 'econom',   FALSE, FALSE, TRUE,  TRUE,  FALSE, FALSE, NULL),
(5, 5, 'Volkswagen', 'Caddy',   2023, 'М654НО77', 'синий',       'minivan',  TRUE,  TRUE,  TRUE,  TRUE,  FALSE, FALSE, NULL),
(6, 6, 'Lada',       'Vesta',   2018, 'О987ПР77', 'красный',     'econom',   FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, NULL);

-- 4. tariffs
INSERT INTO tariffs (tariff_id, name, car_class, base_fee, per_km_rate, per_minute_rate, min_price, commission_rate, waiting_fee_per_min, free_waiting_min, valid_from, valid_to) VALUES
(1, 'Эконом',   'econom',       149.00, 14.00,  8.00, 199.00, 15.00,  8.00, 3, '2026-01-01', NULL),
(2, 'Комфорт',  'comfort',      249.00, 22.00, 10.00, 349.00, 15.00, 10.00, 3, '2026-01-01', NULL),
(3, 'Комфорт+', 'comfort_plus', 399.00, 30.00, 12.00, 499.00, 16.00, 12.00, 2, '2026-01-01', NULL),
(4, 'Бизнес',   'business',     649.00, 45.00, 15.00, 899.00, 18.00, 15.00, 5, '2026-01-01', NULL),
(5, 'Минивэн',  'minivan',      349.00, 25.00, 10.00, 499.00, 15.00, 10.00, 5, '2026-01-01', NULL),
(6, 'Курьер',   'courier',      129.00, 12.00,  6.00, 179.00, 14.00,  5.00, 2, '2026-01-01', NULL);

-- 5. services
INSERT INTO services (service_id, name, description, is_paid, price) VALUES
(1, 'Детское кресло (0-1 год)',  'Установка детского кресла для возраста 0-1 год',  TRUE,  300.00),
(2, 'Детское кресло (1-7 лет)',  'Установка детского кресла для возраста 1-7 лет',  TRUE,  250.00),
(3, 'Детское кресло (7-12 лет)', 'Установка детского кресла для возраста 7-12 лет', TRUE,  200.00),
(4, 'Перевозка животного',       'Перевозка питомца в переноске',                   TRUE,  350.00),
(5, 'Кондиционер',               'Кондиционер в салоне автомобиля',                 FALSE, NULL),
(6, 'Wi-Fi в салоне',            'Бесплатный Wi-Fi во время поездки',               FALSE, NULL);

-- 6. orders
INSERT INTO orders (order_id, client_id, driver_id, car_id, tariff_id, payment_type, status,
                    pickup_address, pickup_lat, pickup_lon,
                    destination_address, dest_lat, dest_lon,
                    estimated_cost, final_cost, actual_distance_km, actual_duration_min,
                    waiting_cost, commission_amount, driver_payout,
                    is_scheduled, scheduled_time, created_ts, completed_ts) VALUES
(1, 1, 1, 1, 1, 'card', 'completed',
    'ул. Тверская, 1, Москва',     55.761500, 37.609300,
    'ул. Новый Арбат, 10, Москва', 55.752000, 37.594000,
    450.00, 480.00, 12.30, 28, 24.00, 72.00, 384.00,
    FALSE, NULL, '2026-12-01 09:15:00+03', '2026-12-01 09:47:00+03'),
(2, 2, 2, 2, 4, 'card', 'completed',
    'Кутузовский пр-т, 32, Москва', 55.740100, 37.531900,
    'Шереметьево, терминал C',      56.000000, 37.414600,
    1200.00, 1250.00, 25.40, 45, NULL, 225.00, 1025.00,
    FALSE, NULL, '2026-12-03 07:30:00+03', '2026-12-03 08:22:00+03'),
(3, 3, 3, 3, 2, 'cash', 'completed',
    'Ленинский пр-т, 15, Москва',  55.720300, 37.588100,
    'ул. Арбат, 24, Москва',       55.749400, 37.590500,
    600.00, 620.00, 15.00, 32, NULL, 93.00, 527.00,
    FALSE, NULL, '2026-12-05 18:40:00+03', '2026-12-05 19:16:00+03'),
(4, 4, 1, 1, 1, 'card', 'cancelled',
    'ТТК Северный, 5, Москва',     55.791500, 37.546800,
    'Парк Сокольники, Москва',     55.794200, 37.679300,
    380.00, NULL, NULL, NULL, NULL, NULL, NULL,
    FALSE, NULL, '2026-12-08 12:05:00+03', NULL),
(5, 5, 4, 4, 1, 'corporate', 'riding',
    'Пресненская наб., 12, Москва', 55.757300, 37.552200,
    'ул. Ленинская Слобода, 19',    55.713500, 37.639900,
    520.00, NULL, NULL, NULL, NULL, NULL, NULL,
    FALSE, NULL, '2026-12-19 10:30:00+03', NULL),
(6, 2, 5, 5, 5, 'card', 'completed',
    'ул. Профсоюзная, 41, Москва', 55.665100, 37.562300,
    'Внуково, терминал A',         55.597000, 37.268800,
    950.00, 980.00, 22.00, 40, 20.00, 147.00, 813.00,
    FALSE, NULL, '2026-12-12 14:20:00+03', '2026-12-12 15:08:00+03'),
(7, 1, NULL, NULL, 3, 'card', 'searching',
    'ул. Пятницкая, 25, Москва',   55.735500, 37.630700,
    'Кутузовский пр-т, 12, Москва',55.742600, 37.528700,
    700.00, NULL, NULL, NULL, NULL, NULL, NULL,
    TRUE, '2026-12-25 09:00:00+03', '2026-12-19 21:15:00+03', NULL),
(8, 3, 2, 2, 2, 'card', 'created',
    'ул. Мясницкая, 13, Москва',   55.764100, 37.635300,
    'Депо, Москва',                55.764900, 37.601100,
    550.00, NULL, NULL, NULL, NULL, NULL, NULL,
    FALSE, NULL, '2026-12-19 22:50:00+03', NULL);

-- 7. order_services
INSERT INTO order_services (order_service_id, order_id, service_id, price_at_order_time) VALUES
(1, 1, 2, 250.00),
(2, 1, 5,   0.00),
(3, 2, 1, 300.00),
(4, 5, 6,   0.00),
(5, 6, 4, 350.00);

-- 8. payments
INSERT INTO payments (payment_id, order_id, amount, payment_type, status, provider, provider_tx_id, paid_ts) VALUES
(1, 1,  480.00, 'card',      'paid',    'yookassa', 'TX-2026-000001', '2026-12-01 09:47:00+03'),
(2, 2, 1250.00, 'card',      'paid',    'sberbank', 'TX-2026-000002', '2026-12-03 08:22:00+03'),
(3, 3,  620.00, 'cash',      'paid',    'sberbank', 'TX-2026-000003', '2026-12-05 19:16:00+03'),
(4, 4,  380.00, 'card',      'failed',  'tinkoff',  'TX-2026-000004', NULL),
(5, 5,  520.00, 'corporate', 'pending', 'sberbank', 'TX-2026-000005', NULL),
(6, 6,  980.00, 'card',      'paid',    'yookassa', 'TX-2026-000006', '2026-12-12 15:08:00+03');

-- 9. ratings
INSERT INTO ratings (rating_id, order_id, rater_type, rater_client_id, rater_driver_id, target_client_id, target_driver_id, rating, comment, created_ts) VALUES
(1, 1, 'CLIENT', 1,    NULL, NULL, 1, 5, 'Быстрая подача, чистый салон',             '2026-12-01 10:00:00+03'),
(2, 2, 'CLIENT', 2,    NULL, NULL, 2, 4, 'Водитель вежливый, но немного задержался', '2026-12-03 09:00:00+03'),
(3, 3, 'CLIENT', 3,    NULL, NULL, 3, 3, 'Долго искал адрес подачи',                 '2026-12-05 20:00:00+03'),
(4, 6, 'CLIENT', 2,    NULL, NULL, 5, 5, 'Отличная поездка с детьми',                '2026-12-12 16:00:00+03'),
(5, 1, 'DRIVER', NULL, 1,    1,    NULL, 5, 'Адекватный пассажир',                   '2026-12-01 10:05:00+03'),
(6, 2, 'DRIVER', NULL, 2,    2,    NULL, 5, NULL,                                    '2026-12-03 09:05:00+03');

-- 10. complaints
INSERT INTO complaints (complaint_id, order_id, complainant_client_id, complainant_driver_id, target_client_id, target_driver_id, category, description, status, priority, resolution, created_ts, resolved_ts) VALUES
(1, 3, 3, NULL, NULL, 3, 'route_deviation', 'Водитель поехал не по маршруту, стоимость выросла', 'in_progress', 'high',   NULL, '2026-12-05 20:30:00+03', NULL),
(2, 4, 4, NULL, NULL, 1, 'late_arrival',    'Водитель приехал на 15 минут позже',                'resolved',    'medium', 'Водителю объявлено замечание, клиенту начислен промокод', '2026-12-08 12:40:00+03', '2026-12-10 11:00:00+03'),
(3, 2, NULL, 2, 2, NULL, 'dirty_interior', 'Пассажир оставил мусор в салоне',                    'new',        'low',    NULL, '2026-12-03 10:00:00+03', NULL),
(4, 6, 2, NULL, NULL, 5, 'dirty_interior', 'В салоне был запах табака',                          'resolved',   'medium', 'Проведена уборка салона, водителю вынесено предупреждение', '2026-12-12 17:00:00+03', '2026-12-13 09:30:00+03'),
(5, 5, 5, NULL, NULL, 4, 'overcharge',     'Итоговая сумма выше согласованной при оформлении',   'new',        'high',   NULL, '2026-12-19 11:00:00+03', NULL);

-- Синхронизация счётчиков BIGSERIAL
SELECT setval(pg_get_serial_sequence('clients',        'client_id'),        (SELECT MAX(client_id)        FROM clients));
SELECT setval(pg_get_serial_sequence('drivers',        'driver_id'),        (SELECT MAX(driver_id)        FROM drivers));
SELECT setval(pg_get_serial_sequence('cars',           'car_id'),           (SELECT MAX(car_id)           FROM cars));
SELECT setval(pg_get_serial_sequence('tariffs',        'tariff_id'),        (SELECT MAX(tariff_id)        FROM tariffs));
SELECT setval(pg_get_serial_sequence('services',       'service_id'),       (SELECT MAX(service_id)       FROM services));
SELECT setval(pg_get_serial_sequence('orders',         'order_id'),         (SELECT MAX(order_id)         FROM orders));
SELECT setval(pg_get_serial_sequence('order_services', 'order_service_id'), (SELECT MAX(order_service_id) FROM order_services));
SELECT setval(pg_get_serial_sequence('payments',       'payment_id'),       (SELECT MAX(payment_id)       FROM payments));
SELECT setval(pg_get_serial_sequence('ratings',        'rating_id'),        (SELECT MAX(rating_id)        FROM ratings));
SELECT setval(pg_get_serial_sequence('complaints',     'complaint_id'),     (SELECT MAX(complaint_id)     FROM complaints));

-- Контроль: сколько строк легло в каждую таблицу
SELECT 'clients' AS таблица, COUNT(*) AS строк FROM clients
UNION ALL SELECT 'drivers',        COUNT(*) FROM drivers
UNION ALL SELECT 'cars',           COUNT(*) FROM cars
UNION ALL SELECT 'tariffs',        COUNT(*) FROM tariffs
UNION ALL SELECT 'services',       COUNT(*) FROM services
UNION ALL SELECT 'orders',         COUNT(*) FROM orders
UNION ALL SELECT 'order_services', COUNT(*) FROM order_services
UNION ALL SELECT 'payments',       COUNT(*) FROM payments
UNION ALL SELECT 'ratings',        COUNT(*) FROM ratings
UNION ALL SELECT 'complaints',     COUNT(*) FROM complaints
ORDER BY 1;
