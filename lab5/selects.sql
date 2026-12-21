-- =====================================================
-- Задание 2.3. Запросы SELECT. Бизнес-процессы такси-сервиса
-- =====================================================

-- -----------------------------------------------------
-- 1. Список активных (не заблокированных) клиентов,
-- отсортированный по рейтингу. Фильтрация WHERE + LIKE
-- по префиксу телефона московского пула номеров (пункт 8)
-- -----------------------------------------------------
SELECT client_id, first_name, last_name, phone, rating, registration_date
FROM clients
WHERE is_blocked = FALSE
  AND phone LIKE '+7916%'
ORDER BY rating DESC;

-- -----------------------------------------------------
-- 2. Водители на линии и их автомобили (JOIN двух таблиц,
-- пункт 5). Бизнес-процесс: подбор ближайших свободных машин
-- -----------------------------------------------------
SELECT d.driver_id, d.first_name, d.last_name, d.status,
       c.brand, c.model, c.plate_number, c.class
FROM drivers d
JOIN cars c ON c.driver_id = d.driver_id
WHERE d.status = 'online';

-- -----------------------------------------------------
-- 3. Завершённые поездки с клиентом, водителем и тарифом
-- (JOIN трёх и более таблиц, пункт 6). Бизнес-процесс:
-- история поездок
-- -----------------------------------------------------
SELECT o.order_id,
       c.first_name || ' ' || c.last_name AS client_name,
       d.last_name AS driver_name,
       t.name AS tariff,
       o.final_cost, o.actual_distance_km, o.actual_duration_min
FROM orders o
JOIN clients c ON c.client_id = o.client_id
JOIN drivers d ON d.driver_id = o.driver_id
JOIN tariffs t ON t.tariff_id = o.tariff_id
WHERE o.status = 'completed'
ORDER BY o.order_id;

-- -----------------------------------------------------
-- 4. Статистика заказов по статусам (агрегация COUNT/AVG,
-- пункт 3). Бизнес-процесс: мониторинг загрузки сервиса
-- -----------------------------------------------------
SELECT status, COUNT(*) AS orders_count,
       ROUND(AVG(final_cost), 2) AS avg_cost
FROM orders
GROUP BY status
ORDER BY orders_count DESC;

-- -----------------------------------------------------
-- 5. Расходы клиентов по завершённым поездкам
-- (GROUP BY + HAVING, пункт 4). Бизнес-процесс:
-- сегментация клиентов по суммарным тратам
-- -----------------------------------------------------
SELECT c.client_id, c.first_name, c.last_name,
       COUNT(o.order_id) AS rides,
       SUM(o.final_cost) AS total_spent
FROM clients c
JOIN orders o ON o.client_id = c.client_id
WHERE o.status = 'completed'
GROUP BY c.client_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 0
ORDER BY total_spent DESC;

-- -----------------------------------------------------
-- 6. Доход сервиса по тарифам (агрегация SUM комиссии,
-- пункты 3 и 6). Бизнес-процесс: аналитика по тарифным
-- линейкам
-- -----------------------------------------------------
SELECT t.name AS tariff,
       COUNT(o.order_id) AS orders_count,
       SUM(o.commission_amount) AS total_commission
FROM orders o
JOIN tariffs t ON t.tariff_id = o.tariff_id
WHERE o.status = 'completed'
GROUP BY t.name
ORDER BY total_commission DESC;

-- -----------------------------------------------------
-- 7. Платные доп. услуги по заказам (JOIN трёх таблиц,
-- пункт 6). Бизнес-процесс: учёт доп. выручки
-- -----------------------------------------------------
SELECT o.order_id, s.name AS service, os.price_at_order_time
FROM order_services os
JOIN services s ON s.service_id = os.service_id
JOIN orders o ON o.order_id = os.order_id
WHERE s.is_paid = TRUE
ORDER BY os.price_at_order_time DESC;

-- -----------------------------------------------------
-- 8. Клиенты без завершённых поездок (DISTINCT + LEFT JOIN,
-- пункт 9). Бизнес-процесс: поиск клиентов для реактивации
-- -----------------------------------------------------
SELECT DISTINCT c.client_id, c.first_name, c.last_name
FROM clients c
LEFT JOIN orders o ON o.client_id = c.client_id AND o.status = 'completed'
WHERE o.order_id IS NULL;

-- -----------------------------------------------------
-- 9. Заказы дороже среднего по сервису (подзапрос в WHERE,
-- пункт 7). Бизнес-процесс: выявление дорогих поездок
-- -----------------------------------------------------
SELECT o.order_id, o.final_cost,
       (SELECT ROUND(AVG(final_cost), 2) FROM orders WHERE status = 'completed') AS avg_cost
FROM orders o
WHERE o.final_cost > (SELECT AVG(final_cost) FROM orders WHERE status = 'completed')
ORDER BY o.final_cost DESC;

-- -----------------------------------------------------
-- 10. Сводка по жалобам с CASE и COALESCE (сложная логика,
-- пункт 10). Бизнес-процесс: панель поддержки — сколько
-- жалоб каждой категории в каждом статусе и какое последнее
-- решение принято
-- -----------------------------------------------------
SELECT category,
       COUNT(*) AS total,
       SUM(CASE WHEN status = 'resolved'    THEN 1 ELSE 0 END) AS resolved,
       SUM(CASE WHEN status = 'in_progress' THEN 1 ELSE 0 END) AS in_progress,
       SUM(CASE WHEN status = 'new'         THEN 1 ELSE 0 END) AS new_cnt,
       COALESCE(MAX(resolution), 'решений ещё нет') AS last_resolution
FROM complaints
GROUP BY category
ORDER BY total DESC;










