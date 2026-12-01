USE store;

-- Task 4.1: Виводиться повна інформація про всіх зареєстрованих клієнтів магазину косметики. Отриманий список відсортовано за прізвищем в алфавітному порядку.
SELECT *
FROM customer
ORDER BY last_name ASC;
 
-- Task 4.2: Вибираються унікальні типи косметичних засобів із таблиці товарів без повторень. Результат впорядковано за алфавітом.
SELECT DISTINCT product_type
FROM product
ORDER BY product_type ASC;

-- Task 4.3: Отримується коротка інформація (назва, ID бренду та категорії, тип засобу й ціна) про товари певного бренду. Список відсортовано за назвою продукту в алфавітному порядку.
SELECT
    product_name,
    brand_id,
    category_id,
    product_type,
    price
FROM
    product
WHERE
    brand_id = 1
ORDER BY
    product_name ASC;

-- Task 4.4: Виводяться основні дані про клієнток магазину 1990–2000 років народження. Отриманий перелік відсортовано за прізвищем в алфавітному порядку.
SELECT
    first_name,
    last_name,
    gender,
    birth_date,
    phone_number
FROM
    customer
WHERE
    gender = 'F'
    AND birth_date BETWEEN '1990-01-01' AND '2000-12-31'
ORDER BY
    last_name ASC;

-- Task 4.5: Відбираються всі креми об'ємом 50 мл, які зараз є в наявності на складі магазину. Фільтрація відбувається одночасно за типом засобу, кількістю та об'ємом.
SELECT *
FROM product
WHERE
    product_type = 'Крем'
    AND amount > 0
    AND volume_ml = 50;

-- Task 4.6: Знаходяться наявні на складі креми або сироватки, випущені в об'ємі 30 мл або 50 мл. Комбінація умов за типом продукту та об'ємом об'єднана в дужки.
SELECT *
FROM product
WHERE
    amount > 0
    AND (product_type = 'Крем' OR product_type = 'Сироватка')
    AND (volume_ml = 30 OR volume_ml = 50);

-- Task 4.7: Виводяться всі замовлення, які були оформлені неавторизованими покупцями без картки клієнта. Для пошуку порожніх значень у полі customer_id застосовано оператор IS NULL. Для цього в таблиці orders дозволено NULL у полі customer_id та додано тестові замовлення без клієнта.
ALTER TABLE orders MODIFY customer_id int NULL;

INSERT INTO orders (employee_id, customer_id, payment_type, transaction_moment)
VALUES
    (1, NULL, 'Готівка', '2024-03-10 12:15:00'),
    (2, NULL, 'Картка', '2024-03-11 16:40:00');

SELECT *
FROM orders
WHERE
    customer_id IS NULL;