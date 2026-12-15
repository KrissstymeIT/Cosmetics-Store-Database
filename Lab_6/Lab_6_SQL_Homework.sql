USE company;

-- ДЗ 1: Перелік товарів у зручному вигляді: ідентифікатор доповнено нулями до 4 цифр, назву зібрано з виробника та назви без коду моделі,
-- а тип і категорію об'єднано в один рядок великими літерами. Функції: LPAD, CONCAT, SUBSTRING_INDEX, TRIM, CONCAT_WS, UPPER
SELECT
    LPAD(product_id, 4, '0') AS 'Product ID',
    CONCAT(manufacture, ' :: ', TRIM(SUBSTRING_INDEX(product_name, '/', 1))) AS 'Product Name',
    UPPER(CONCAT_WS(' - ', product_type, category)) AS 'Category'
FROM
    product
ORDER BY
    manufacture;

-- ДЗ 2: Загальна виручка за кожен місяць із зазначенням кварталу та року продажу; суму рахуємо як кількість × ціна
-- Зауваження: у результаті 14 рядків (з 09.2022 по 10.2023), бо місяці розрізняємо ще й за роком. У прикладі з презентації їх 12: схоже, там враховано
-- лише номер місяця, тому однойменні місяці двох років (вересень і жовтень) об'єдналися. Так, 333 797,15 — це 174 529,11 + 159 268,04,
-- а 149 080,19 — це 136 726,11 + 12 354,08. Суми за решту місяців однакові.
SELECT LPAD(MONTH(i.transaction_moment), 2, '0') AS 'Month',
 FORMAT(SUM(o.quantity * p.price), 2) AS 'Total revenue',
 CONCAT('Quater ', QUARTER(i.transaction_moment), ' - ', YEAR(i.transaction_moment)) AS 'Sales Period'
FROM orders AS o JOIN product AS p ON o.product_id = p.product_id
JOIN invoice AS i ON o.invoice_id = i.invoice_id
GROUP BY `Sales Period`, `Month`
ORDER BY MIN(i.transaction_moment);

-- ДЗ 3 (1): Товари, виручка від яких перевищила 50 000, починаючи з найприбутковішого
-- Нотатка: у моїй вибірці 14 позицій, а на скріні показано лише 10 (за порядком ID). Суми для цих 10 товарів збігаються з моїми.
SELECT p.product_id AS 'Product ID', p.product_name AS 'Product name', p.price AS 'Product Price',
 SUM(o.quantity) AS 'Product Quantity', ROUND(SUM(o.quantity * p.price), 2) AS 'Total Amount'
FROM orders AS o JOIN product AS p ON o.product_id = p.product_id
GROUP BY p.product_id HAVING SUM(o.quantity * p.price) > 50000
ORDER BY SUM(o.quantity * p.price) DESC;

-- ДЗ 3 (2): Десять клієнтів, які витратили найбільше (кількість × ціна за всіма їхніми покупками, від більшої суми до меншої)
-- Пояснення: ТОП-10 не збігається зі скріном. Однаковий лише клієнт 021 Leshchenko Serhij, але й у нього суми різні:
-- 82 215,63 на скріні проти 48 989,70 у цій базі. Решта клієнтів теж інші, ймовірно, презентацію робили на іншій версії даних.
SELECT LPAD(c.customer_id, 3, '0') AS 'Customer ID', c.last_name AS 'Customer last name',
 c.first_name AS 'Customer first name', ROUND(SUM(o.quantity * p.price), 2) AS 'Total Amount'
FROM orders AS o JOIN product AS p ON o.product_id = p.product_id
JOIN invoice AS i ON o.invoice_id = i.invoice_id
JOIN customer AS c ON i.customer_id = c.customer_id
GROUP BY c.customer_id ORDER BY SUM(o.quantity * p.price) DESC LIMIT 10;
