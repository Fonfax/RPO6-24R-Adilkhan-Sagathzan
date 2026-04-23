DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS cards;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS clients;

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    registration_date DATE NOT NULL
);

CREATE TABLE cards (
    card_id SERIAL PRIMARY KEY,
    client_id INT REFERENCES clients(client_id),
    card_type VARCHAR(20) NOT NULL,
    cashback_category VARCHAR(30) NOT NULL,
    card_status VARCHAR(20) NOT NULL
);

CREATE TABLE merchants (
    merchant_id SERIAL PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    category VARCHAR(30) NOT NULL,
    city VARCHAR(50) NOT NULL
);

CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    card_id INT REFERENCES cards(card_id),
    merchant_id INT REFERENCES merchants(merchant_id),
    transaction_date TIMESTAMP NOT NULL,
    amount NUMERIC(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    is_fraud BOOLEAN NOT NULL,
    cashback_amount NUMERIC(10,2) NOT NULL
);

-- Базовые данные: клиенты
INSERT INTO clients (full_name, city, registration_date) VALUES
('Adilkhan Nurbek', 'Almaty', '2023-01-15'),
('Aruzhan Saparova', 'Astana', '2023-03-22'),
('Dias Tulegen', 'Shymkent', '2023-05-10'),
('Dana Karimova', 'Almaty', '2023-07-01'),
('Nurlan Bekov', 'Astana', '2023-09-17'),
('Kamila Askar', 'Karaganda', '2024-01-12'),
('Timur Abay', 'Almaty', '2024-02-25'),
('Aigerim Zhan', 'Shymkent', '2024-03-18'),
('Madi Serik', 'Astana', '2024-04-08'),
('Alina Kim', 'Almaty', '2024-05-11');

-- Базовые данные: карты
INSERT INTO cards (client_id, card_type, cashback_category, card_status) VALUES
(1, 'Debit', 'Food', 'Active'),
(2, 'Credit', 'Travel', 'Active'),
(3, 'Debit', 'Tech', 'Blocked'),
(4, 'Debit', 'Food', 'Active'),
(5, 'Credit', 'Clothes', 'Active'),
(6, 'Debit', 'Travel', 'Active'),
(7, 'Debit', 'Tech', 'Active'),
(8, 'Credit', 'Food', 'Active'),
(9, 'Debit', 'Clothes', 'Blocked'),
(10, 'Credit', 'Travel', 'Active');

-- Базовые данные: торговые точки
INSERT INTO merchants (merchant_name, category, city) VALUES
('Magnum', 'Food', 'Almaty'),
('Technodom', 'Tech', 'Almaty'),
('Air Astana', 'Travel', 'Astana'),
('Zara', 'Clothes', 'Almaty'),
('Small', 'Food', 'Astana'),
('Sulpak', 'Tech', 'Shymkent'),
('Booking', 'Travel', 'Online'),
('H&M', 'Clothes', 'Almaty');

-- Генерация 1000 транзакций
DO $$
DECLARE
    i INT;
    rand_card INT;
    rand_merchant INT;
    rand_amount NUMERIC;
    rand_status TEXT;
    rand_fraud BOOLEAN;
    rand_cashback NUMERIC;
BEGIN
    FOR i IN 1..1000 LOOP
        rand_card := floor(random() * 10 + 1)::INT;
        rand_merchant := floor(random() * 8 + 1)::INT;
        rand_amount := round((random() * 200000 + 1000)::numeric, 2);
        rand_status := (ARRAY['Success', 'Failed', 'Pending'])[floor(random() * 3 + 1)];
        rand_fraud := (random() < 0.05);
        rand_cashback := round((rand_amount * (random() * 0.1))::numeric, 2);

        INSERT INTO transactions (
            card_id,
            merchant_id,
            transaction_date,
            amount,
            status,
            is_fraud,
            cashback_amount
        )
        VALUES (
            rand_card,
            rand_merchant,
            NOW() - (random() * 365 || ' days')::interval,
            rand_amount,
            rand_status,
            rand_fraud,
            rand_cashback
        );
    END LOOP;
END $$;