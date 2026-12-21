-- =====================================================
-- Задание 2.4. Операторы UPDATE. Бизнес-процессы такси-сервиса
-- =====================================================

-- -----------------------------------------------------
-- 1. Блокировка клиента (модерация пользователя за нарушения)
-- -----------------------------------------------------
UPDATE clients
SET is_blocked = TRUE
WHERE client_id = 2;

SELECT client_id, first_name, last_name, is_blocked
FROM clients
WHERE client_id = 2;

-- -----------------------------------------------------
-- 2. Пересчёт рейтингов водителей по клиентским оценкам
-- (только у тех, у кого оценки есть — WHERE EXISTS)
-- -----------------------------------------------------
UPDATE drivers d
SET rating = (
    SELECT ROUND(AVG(r.rating), 2)
    FROM ratings r
    WHERE r.target_driver_id = d.driver_id
      AND r.rater_type = 'CLIENT'
)
WHERE EXISTS (
    SELECT 1
    FROM ratings r
    WHERE r.target_driver_id = d.driver_id
      AND r.rater_type = 'CLIENT'
);

SELECT driver_id, first_name, last_name, rating, total_rides
FROM drivers
ORDER BY driver_id;

-- -----------------------------------------------------
-- 3. Начисление штрафных баллов водителю 3 (было 3, станет 5)
-- -----------------------------------------------------
UPDATE drivers
SET penalty_points = penalty_points + 2
WHERE driver_id = 3;

SELECT driver_id, first_name, last_name, penalty_points
FROM drivers
ORDER BY driver_id;

-- -----------------------------------------------------
-- 4. Завершение поездки: заказ 5 закрывается, заполняются
-- итоговые поля (пробег, время, стоимость, время завершения)
-- -----------------------------------------------------
UPDATE orders
SET status              = 'completed',
    final_cost          = 545.00,
    actual_distance_km  = 14.80,
    actual_duration_min = 36,
    completed_ts        = '2026-12-19 11:12:00+03'
WHERE order_id = 5;

SELECT order_id, status, final_cost, actual_distance_km,
       actual_duration_min, completed_ts
FROM orders
WHERE order_id = 5;

-- -----------------------------------------------------
-- 5. Обработка жалобы 1: перевод в статус «в работе»
-- -----------------------------------------------------
UPDATE complaints
SET status   = 'in_progress',
    priority = 'high'
WHERE complaint_id = 1;

SELECT complaint_id, category, status, priority
FROM complaints
WHERE complaint_id = 1;













