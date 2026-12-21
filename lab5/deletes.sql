-- =====================================================
-- Задание 2.5. Операторы DELETE и ссылочная целостность
-- =====================================================

-- -----------------------------------------------------
-- Блок 1. Удаление клиента с заказами — правило RESTRICT
-- fk_orders_client (orders.client_id -> clients.client_id, ON DELETE RESTRICT)
-- СУБД отклоняет удаление: на клиента есть ссылки в orders
-- -----------------------------------------------------
DELETE FROM clients WHERE client_id = 1;

-- Проверка: запись не удалена, клиент на месте
SELECT client_id, first_name, last_name
FROM clients
WHERE client_id = 1;

-- -----------------------------------------------------
-- Блок 2. Каскадное удаление — правило CASCADE
-- fk_order_services_order (order_services.order_id -> orders.order_id,
-- ON DELETE CASCADE): вместе с заказом удаляются все его
-- дополнительные услуги в таблице-связке order_services
-- -----------------------------------------------------

-- Состояние ДО
SELECT * FROM order_services ORDER BY order_id;
SELECT order_id, status FROM orders ORDER BY order_id;

DELETE FROM orders WHERE order_id = 4;

-- Состояние ПОСЛЕ: строк с order_id = 4 в order_services нет
SELECT * FROM orders ORDER BY order_id;
SELECT * FROM order_services ORDER BY order_id;

-- -----------------------------------------------------
-- Блок 2б. Каскадное удаление с реальным эффектом — заказ 6
-- У заказа 6 есть связанная строка в order_services (перевозка
-- животного), платёж со статусом pending и две оценки в ratings.
-- Все внешние ключи на orders имеют ON DELETE CASCADE, поэтому
-- при удалении заказа все связанные записи исчезнут автоматически
-- -----------------------------------------------------

-- Состояние ДО: у заказа 6 есть услуга, платёж и две оценки
SELECT * FROM order_services WHERE order_id = 6;
SELECT * FROM payments WHERE order_id = 6;
SELECT * FROM ratings WHERE order_id = 6;

-- Каскадное удаление заказа 6
DELETE FROM orders WHERE order_id = 6;

-- Состояние ПОСЛЕ: заказа и всех связанных записей нет
SELECT * FROM orders WHERE order_id = 6;
SELECT * FROM order_services WHERE order_id = 6;
SELECT * FROM payments WHERE order_id = 6;
SELECT * FROM ratings WHERE order_id = 6;

-- -----------------------------------------------------
-- Блок 3. Обнуление ссылки — правило SET NULL
-- fk_orders_car (orders.car_id -> cars.car_id, ON DELETE SET NULL):
-- при удалении автомобиля заказы не удаляются, а теряют ссылку на него
-- -----------------------------------------------------

-- Состояние ДО
SELECT order_id, car_id, status FROM orders ORDER BY order_id;
SELECT car_id, brand, model, plate_number FROM cars ORDER BY car_id;

DELETE FROM cars WHERE car_id = 2;

-- Состояние ПОСЛЕ: car_id в заказах стал NULL, заказ сохранён
SELECT order_id, car_id, status FROM orders ORDER BY order_id;
SELECT car_id, brand, model, plate_number FROM cars ORDER BY car_id;





