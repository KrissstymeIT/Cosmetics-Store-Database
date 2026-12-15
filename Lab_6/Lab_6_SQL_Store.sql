USE store;

-- 6.1: ID працівника (з нулями до 5 символів), повне ім'я та згенерований email; рядкові функції LPAD, CONCAT_WS, CONCAT, LOWER
-- Імена в базі кирилицею, тому адресу будуємо з латинського логіна user_name
SELECT
    LPAD(employee_id,5,'0') AS 'Employee ID',
    CONCAT_WS(" ",last_name, first_name) AS 'Full name',
    -- CONCAT_WS(" ",last_name, first_name, position) AS 'Full name with Position',
    CONCAT(LOWER(user_name),"@krissstyme.com") AS 'email'
FROM
    employee;

-- 6.2: Дата найму та стаж роботи кожного працівника; функції дат DATE_FORMAT, DATEDIFF, FORMAT, TIMESTAMPDIFF
SELECT
    first_name 'First name',
    last_name 'Last name',
    DATE_FORMAT(employment_date, "%d %M %Y") AS 'Date of hiring',
    -- DATEDIFF() повертає кількість днів між двома датами
    FORMAT(DATEDIFF(CURDATE(),employment_date)/365.22,1) 'Length of service',
    -- TIMESTAMPDIFF() повертає різницю двох дат у вказаних одиницях (тут у повних роках)
    TIMESTAMPDIFF(YEAR,employment_date,CURDATE()) AS 'Years of service'
FROM
    employee;

-- 6.3 (звіт 1): Скільки всього працівників і скільки з них отримали премію; COUNT(*) + UNION
-- У store премія за замовчуванням дорівнює 0, тому «отримали премію» означає bonus > 0
SELECT
    'Count of All employees'
    AS 'Bonus eligible',
    COUNT(*) 'Count of employees'
FROM employee
UNION
SELECT
    'Count of employees who received bonus'
    AS 'Bonus eligible',
    COUNT(*) 'Count of employees'
FROM
    employee
WHERE
    bonus > 0;

-- 6.3 (звіт 2): Найнижча й найвища ставка, середня премія на працівника з премією та на всю мережу; MIN, MAX, AVG, SUM, COUNT
-- NULLIF(bonus, 0) відкидає нульові премії, щоб середнє рахувалося лише по тих, хто її отримав
SELECT
    MIN(rate) 'Lowest salary',
    MAX(rate) 'Highest salary',
    FORMAT(AVG(NULLIF(bonus, 0)),2)
    AS 'Average Bonus by Employee',
    FORMAT(SUM(bonus) / COUNT(*),2)
    AS 'Average Bonus by Company'
FROM employee;

-- 6.4 (1): Кількість магазинів і кількість міст, де вони розташовані; COUNT(*), COUNT(DISTINCT)
SELECT
    COUNT(*) AS 'Count of Stores',
    COUNT(DISTINCT city) AS 'Count of cities with stores'
FROM store;

-- 6.4 (2): Кількість працівників за посадами; GROUP BY position
SELECT
    position AS 'Position',
    COUNT(*) AS 'Count Employee by Position'
FROM employee
GROUP BY position;

-- 6.4 (3): Кількість працівників у кожному магазині; GROUP BY store_id
SELECT
    store_id AS 'Store id',
    COUNT(*) AS 'Count of employees by Store'
FROM employee
GROUP BY store_id;

-- 6.4 (4): Кількість працівників за посадами в кожному магазині; GROUP BY за двома стовпцями
SELECT
    store_id AS 'Store id',
    position AS 'Position',
    COUNT(*) AS 'Count of employees by Position for each Store'
FROM employee
GROUP BY store_id, position
ORDER BY COUNT(*) DESC;

-- 6.5 (1): Посади в магазинах, де працює понад 1 співробітник; GROUP BY + HAVING COUNT(*) > 1
SELECT
    store_id,
    position,
    COUNT(*) AS 'Count Employee'
FROM
    employee
GROUP BY
    store_id, position
HAVING
    COUNT(*) > 1;

-- 6.5 (2): Магазини та посади у Львові, де працює лише один співробітник; WHERE + GROUP BY + HAVING COUNT(*) = 1
-- Назва в усіх магазинів однакова, тому до неї додано місто
SELECT
    s.store_name,
    s.city,
    position,
    COUNT(*) 'Count Employee by Position'
FROM
    employee e
JOIN
    store s
ON
    e.store_id = s.store_id
WHERE
    city = 'Львів'
GROUP BY
    position, s.store_id
HAVING
    COUNT(*) = 1
ORDER BY position;

-- 6.5 (3): Магазини, співробітники та їхні посади, що оформили понад 5 замовлень; JOIN + GROUP BY + HAVING COUNT(orders_id) > 5
-- Поріг знижено з 10 до 5, бо замовлень у store значно менше, ніж продажів у company
SELECT
    s.city,
    last_name,
    first_name,
    position,
    COUNT(orders_id) 'Employee by Sales'
FROM
    store s
JOIN
    employee e
ON
    s.store_id = e.store_id
JOIN
    orders o
ON
    e.employee_id = o.employee_id
GROUP BY
    e.employee_id
HAVING
    COUNT(orders_id) > 5
ORDER BY COUNT(orders_id) DESC;
