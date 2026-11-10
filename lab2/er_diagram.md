# Отчет по лабораторной 2


## Схема процесса

```mermaid
erDiagram
    direction LR
    %% ===== Справочные и базовые сущности =====
    CITIES["Города"] {
        int city_id PK
        varchar name
    }
    ZONES["Зоны обслуживания"] {
        int zone_id PK
        int city_id FK
        varchar name
    }
    DISTRICTS["Районы"] {
        int district_id PK
        int city_id FK
        varchar name
    }
    TARIFFS["Тарифы"] {
        int tariff_id PK
        varchar car_class
        datetime valid_from
        decimal base_fare
        decimal per_km
        decimal per_minute
        decimal minimum_fare
    }
    COEFFICIENTS["Коэффициенты"] {
        int coefficient_id PK
        int tariff_id FK "NULL, если глобальный"
        varchar code
        decimal value
    }
    SERVICES["Услуги"] {
        int service_id PK
        varchar name
        decimal price
    }
    CANCELLATION_REASONS["Причины отмены"] {
        int cancellation_reason_id PK
        varchar code
        varchar name
    }
    REFUSAL_REASONS["Причины отказа водителя"] {
        int refusal_reason_id PK
        varchar code
        varchar name
    }
    OPERATORS["Операторы"] {
        int operator_id PK
        varchar phone
        varchar email
        varchar full_name
    }
 
    %% ===== Участники и основной процесс =====
    CLIENTS["Клиенты"] {
        int client_id PK
        varchar phone
        varchar first_name
        varchar last_name
        decimal rating
    }
    DRIVERS["Водители"] {
        int driver_id PK
        varchar phone
        varchar license_number
        decimal rating
        int penalty_points
    }
    CARS["Автомобили"] {
        int car_id PK
        int driver_id FK
        varchar plate_number
        varchar model
        varchar car_class
    }
    ORDERS["Заказы"] {
        int order_id PK
        int client_id FK
        int driver_id FK "NULL до назначения"
        int car_id FK "NULL до назначения"
        int tariff_id FK
        int zone_id FK "NULL, если не определена"
        varchar status
        varchar pickup_address
        varchar dropoff_address
        decimal final_price
    }
 
    %% ===== Слабые и журнальные сущности =====
    ORDER_SERVICES["Услуги в заказе"] {
        int order_service_id PK
        int order_id FK
        int service_id FK
        decimal price_at_order_time
    }
    PAYMENTS["Платежи"] {
        int payment_id PK
        int order_id FK
        varchar provider_tx_id
        decimal amount
        varchar status
    }
    RATINGS["Рейтинги и отзывы"] {
        int rating_id PK
        int order_id FK
        int client_id FK
        int driver_id FK
        int score
        text comment
    }
    COMPLAINTS["Жалобы"] {
        int complaint_id PK
        int order_id FK
        int client_id FK
        int driver_id FK "NULL, если не о водителе"
        int operator_id FK "NULL до назначения"
        text description
    }
    ORDER_STATUS_HISTORY["История статусов заказа"] {
        int history_id PK
        int order_id FK
        varchar status
        datetime changed_at
        int cancellation_reason_id FK "NULL вне отмены"
        int operator_id FK "NULL при автосмене"
    }
    DRIVER_REFUSALS["Отказы водителей"] {
        int refusal_id PK
        int order_id FK
        int driver_id FK
        int refusal_reason_id FK
        int attempt_num
    }
    ORDER_CHANGES["Изменения параметров заказа"] {
        int change_id PK
        int order_id FK
        varchar field_name
        varchar old_value
        varchar new_value
        datetime changed_at
    }
    OPERATOR_LOG["Журнал оператора"] {
        int log_id PK
        int order_id FK "NULL для действий вне заказа"
        int operator_id FK
        varchar action
        datetime logged_at
    }
 
    %% Сплошная линия (--) = идентифицирующая связь, пунктир (..) = неидентифицирующая
    CLIENTS              ||..o{ ORDERS                 : "создаёт"
    DRIVERS              |o..o{ ORDERS                 : "назначается"
    CARS                 |o..o{ ORDERS                 : "закрепляется"
    TARIFFS              ||..o{ ORDERS                 : "рассчитывается по"
    ZONES                |o..o{ ORDERS                 : "определяется по адресу"
    TARIFFS              |o..o{ COEFFICIENTS           : "уточняется"
    ORDERS               ||--o{ ORDER_SERVICES         : "включает"
    SERVICES             ||..o{ ORDER_SERVICES         : "применяется в"
    ORDERS               ||..o{ PAYMENTS               : "оплачивается"
    ORDERS               ||--o{ RATINGS                : "оценивается"
    CLIENTS              ||..o{ RATINGS                : "выставляет или получает"
    DRIVERS              ||..o{ RATINGS                : "выставляет или получает"
    ORDERS               ||--o{ COMPLAINTS             : "содержит"
    CLIENTS              ||..o{ COMPLAINTS             : "подаёт"
    DRIVERS              |o..o{ COMPLAINTS             : "адресат"
    OPERATORS            |o..o{ COMPLAINTS             : "обрабатывает"
    ORDERS               ||--o{ ORDER_STATUS_HISTORY   : "меняется"
    CANCELLATION_REASONS |o..o{ ORDER_STATUS_HISTORY   : "объясняет отмену"
    OPERATORS            |o..o{ ORDER_STATUS_HISTORY   : "меняет вручную"
    ORDERS               ||--o{ DRIVER_REFUSALS        : "отклоняется"
    DRIVERS              ||..o{ DRIVER_REFUSALS        : "отказывается"
    REFUSAL_REASONS      ||..o{ DRIVER_REFUSALS        : "классифицирует"
    ORDERS               ||--o{ ORDER_CHANGES          : "редактируется"
    ORDERS               |o..o{ OPERATOR_LOG           : "фигурирует"
    OPERATORS            ||..o{ OPERATOR_LOG           : "выполняет"
    CITIES               ||..o{ ZONES                  : "содержит"
    CITIES               ||..o{ DISTRICTS              : "содержит"
    DRIVERS              ||..o{ CARS                   : "владеет"
```
