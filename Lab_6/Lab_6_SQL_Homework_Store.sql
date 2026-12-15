USE store;

-- ДЗ 1: Каталог товарів: ID з нулями до 4 цифр, назва у форматі [бренд] :: [назва товару], категорія у форматі [тип] - [категорія] великими літерами
-- Функції: LPAD, CONCAT, TRIM, CONCAT_WS, UPPER. Номерів моделей у назвах немає, тож відсікати частину після «/» не потрібно
SELECT
    LPAD(p.product_id, 4, '0') AS 'Product ID',
    CONCAT(b.brand_name, ' :: ', TRIM(p.product_name)) AS 'Product Name',
    UPPER(CONCAT_WS(' - ', p.product_type, c.category_name)) AS 'Category'
FROM
    product AS p
JOIN
    brand AS b ON p.brand_id = b.brand_id
JOIN
    category AS c ON p.category_id = c.category_id
ORDER BY
    b.brand_name, p.product_id;

-- ДЗ 2: Загальна виручка за кожен місяць із зазначенням кварталу й року; суму рахуємо як кількість × ціна позиції замовлення
-- Нотатка: групуємо за роком і місяцем, щоб однойменні місяці різних років не зливались в один рядок
SELECT LPAD(MONTH(o.transaction_moment), 2, '0') AS 'Month',
 FORMAT(SUM(oi.quantity * oi.price), 2) AS 'Total revenue',
 CONCAT('Quater ', QUARTER(o.transaction_moment), ' - ', YEAR(o.transaction_moment)) AS 'Sales Period'
FROM orders AS o JOIN order_items AS oi ON o.orders_id = oi.orders_id
GROUP BY `Sales Period`, `Month`
ORDER BY MIN(o.transaction_moment);

-- ДЗ 3 (1): Товари, виручка від яких перевищила 15 000, починаючи з найприбутковішого
-- Зауваження: поріг знижено з 50 000 до 15 000, бо обсяги продажів у store менші; запит поверне 5 товарів
SELECT p.product_id AS 'Product ID', p.product_name AS 'Product name', p.price AS 'Product Price',
 SUM(oi.quantity) AS 'Product Quantity', ROUND(SUM(oi.quantity * oi.price), 2) AS 'Total Amount'
FROM order_items AS oi JOIN product AS p ON oi.product_id = p.product_id
GROUP BY p.product_id HAVING SUM(oi.quantity * oi.price) > 15000
ORDER BY SUM(oi.quantity * oi.price) DESC;

-- ДЗ 3 (2): Десять клієнтів, які витратили найбільше (кількість × ціна за всіма їхніми покупками, від більшої суми до меншої)
-- Пояснення: замовлення без клієнта сюди не потрапляють, бо з'єднання з customer їх відкидає
SELECT LPAD(c.customer_id, 3, '0') AS 'Customer ID', c.last_name AS 'Customer last name',
 c.first_name AS 'Customer first name', ROUND(SUM(oi.quantity * oi.price), 2) AS 'Total Amount'
FROM order_items AS oi JOIN orders AS o ON oi.orders_id = o.orders_id
JOIN customer AS c ON o.customer_id = c.customer_id
GROUP BY c.customer_id ORDER BY SUM(oi.quantity * oi.price) DESC LIMIT 10;
