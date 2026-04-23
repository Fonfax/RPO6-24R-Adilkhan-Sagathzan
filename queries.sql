-- =========================================
-- 1-5. Простые SELECT с WHERE
-- =========================================

-- 1. Показать все транзакции
SELECT * FROM transactions;

-- 2. Показать транзакции с суммой больше 100000
SELECT * FROM transactions
WHERE amount > 100000;

-- 3. Показать неуспешные транзакции
SELECT * FROM transactions
WHERE status = 'Failed';

-- 4. Показать подозрительные транзакции
SELECT * FROM transactions
WHERE is_fraud = TRUE;

-- 5. Показать транзакции за последние 30 дней
SELECT * FROM transactions
WHERE transaction_date::date >= CURRENT_DATE - INTERVAL '30 days';


-- =========================================
-- 6-10. GROUP BY и HAVING
-- =========================================

-- 6. Количество транзакций по статусам
SELECT status, COUNT(*) AS total_count
FROM transactions
GROUP BY status;

-- 7. Количество обычных и мошеннических операций
SELECT is_fraud, COUNT(*) AS fraud_count
FROM transactions
GROUP BY is_fraud;

-- 8. Общая сумма транзакций по городам клиентов
SELECT c.city, SUM(t.amount) AS total_amount
FROM transactions t
JOIN cards cd ON t.card_id = cd.card_id
JOIN clients c ON cd.client_id = c.client_id
GROUP BY c.city;

-- 9. Средняя сумма транзакции по категориям магазинов
SELECT m.category, AVG(t.amount) AS avg_amount
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.category;

-- 10. Категории, где операций больше 100
SELECT m.category, COUNT(*) AS operations_count
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
GROUP BY m.category
HAVING COUNT(*) > 100;


-- =========================================
-- 11-20. JOIN-запросы
-- =========================================

-- 11. Транзакция, клиент и сумма
SELECT t.transaction_id, c.full_name, t.amount
FROM transactions t
JOIN cards cd ON t.card_id = cd.card_id
JOIN clients c ON cd.client_id = c.client_id;

-- 12. Транзакция, торговая точка и сумма
SELECT t.transaction_id, m.merchant_name, t.amount
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id;

-- 13. Клиенты и их карты
SELECT c.full_name, cd.card_type, cd.card_status
FROM clients c
JOIN cards cd ON c.client_id = cd.client_id;

-- 14. Клиент, категория магазина и сумма транзакции
SELECT c.full_name, m.category, t.amount
FROM transactions t
JOIN cards cd ON t.card_id = cd.card_id
JOIN clients c ON cd.client_id = c.client_id
JOIN merchants m ON t.merchant_id = m.merchant_id;

-- 15. Количество транзакций по городам клиентов
SELECT c.city, COUNT(t.transaction_id) AS transaction_count
FROM clients c
JOIN cards cd ON c.client_id = cd.client_id
JOIN transactions t ON cd.card_id = t.card_id
GROUP BY c.city;

-- 16. Сумма кэшбека по городам торговых точек
SELECT m.city, SUM(t.cashback_amount) AS total_cashback
FROM merchants m
JOIN transactions t ON m.merchant_id = t.merchant_id
GROUP BY m.city;

-- 17. Все подозрительные операции с именами клиентов
SELECT c.full_name, t.amount, t.is_fraud
FROM clients c
JOIN cards cd ON c.client_id = cd.client_id
JOIN transactions t ON cd.card_id = t.card_id
WHERE t.is_fraud = TRUE;

-- 18. Количество failed-операций по торговым точкам
SELECT m.merchant_name, COUNT(*) AS failed_ops
FROM merchants m
JOIN transactions t ON m.merchant_id = t.merchant_id
WHERE t.status = 'Failed'
GROUP BY m.merchant_name;

-- 19. Сумма кэшбека по cashback-категориям карт
SELECT cd.cashback_category, SUM(t.cashback_amount) AS total_cashback
FROM cards cd
JOIN transactions t ON cd.card_id = t.card_id
GROUP BY cd.cashback_category;

-- 20. Полная информация по транзакции
SELECT c.full_name, cd.card_type, m.merchant_name, t.amount, t.transaction_date
FROM transactions t
JOIN cards cd ON t.card_id = cd.card_id
JOIN clients c ON cd.client_id = c.client_id
JOIN merchants m ON t.merchant_id = m.merchant_id;


-- =========================================
-- 21-25. Оконные функции
-- =========================================

-- 21. Нумерация транзакций по сумме
SELECT
    transaction_id,
    amount,
    ROW_NUMBER() OVER (ORDER BY amount DESC) AS rn
FROM transactions;

-- 22. Ранг транзакций по сумме
SELECT
    transaction_id,
    amount,
    RANK() OVER (ORDER BY amount DESC) AS amount_rank
FROM transactions;

-- 23. Накопительная сумма транзакций
SELECT
    transaction_id,
    transaction_date::date AS day,
    amount,
    SUM(amount) OVER (ORDER BY transaction_date) AS cumulative_amount
FROM transactions;

-- 24. Средняя сумма операции по карте
SELECT
    transaction_id,
    card_id,
    amount,
    AVG(amount) OVER (PARTITION BY card_id) AS avg_by_card
FROM transactions;

-- 25. Максимальная сумма операции по торговой точке
SELECT
    transaction_id,
    merchant_id,
    amount,
    MAX(amount) OVER (PARTITION BY merchant_id) AS max_in_merchant
FROM transactions;


-- =========================================
-- 26-30. Подзапросы и CTE
-- =========================================

-- 26. Транзакции выше средней суммы
SELECT *
FROM transactions
WHERE amount > (
    SELECT AVG(amount) FROM transactions
);

-- 27. Транзакции с кэшбеком выше среднего
SELECT *
FROM transactions
WHERE cashback_amount > (
    SELECT AVG(cashback_amount) FROM transactions
);

-- 28. CTE: клиенты с мошенническими операциями
WITH fraud_clients AS (
    SELECT cd.client_id, COUNT(*) AS fraud_ops
    FROM transactions t
    JOIN cards cd ON t.card_id = cd.card_id
    WHERE t.is_fraud = TRUE
    GROUP BY cd.client_id
)
SELECT * FROM fraud_clients;

-- 29. CTE: суммы транзакций по месяцам
WITH monthly_totals AS (
    SELECT date_trunc('month', transaction_date) AS month, SUM(amount) AS total_amount
    FROM transactions
    GROUP BY date_trunc('month', transaction_date)
)
SELECT * FROM monthly_totals
ORDER BY month;

-- 30. Клиенты, у которых были подозрительные операции
SELECT c.full_name
FROM clients c
WHERE c.client_id IN (
    SELECT cd.client_id
    FROM cards cd
    JOIN transactions t ON cd.card_id = t.card_id
    WHERE t.is_fraud = TRUE
);