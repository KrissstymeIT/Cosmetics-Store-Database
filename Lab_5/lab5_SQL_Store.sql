USE store;

-- 5.1: Вибираємо керівників мережі (посади Директор та Менеджер) і даємо стовпцям зрозумілі назви через псевдоніми AS
SELECT
    employee_id "Manager ID",
    last_name "Manager Last Name",
    first_name 'Manager First Name',
    position 'Manager Title',
    employment_date AS 'Manager Hire Date'
FROM
    employee AS Managers
WHERE
    position IN ('Директор', 'Менеджер');

-- 5.2: Працівники разом зі своїми керівниками: таблицю employee з'єднуємо саму з собою (self join)
SELECT
    e.employee_id "Employee ID",
    e.last_name "Employee Last Name",
    e.first_name 'Employee First Name',
    e.position 'Employee Title',
    e.employment_date AS 'Employee Hire Date',
    e.manager_id "Employee Manager ID",
    m.employee_id "Manager ID",
    m.last_name "Manager Last Name",
    m.first_name 'Manager First Name',
    m.position 'Manager Title',
    m.employment_date AS 'Manager Hire Date'
FROM
    employee AS e,
    employee AS m
WHERE
    e.manager_id = m.employee_id;

-- 5.3: Працівники та магазини, в яких вони працюють: equijoin, зв'язок між таблицями задано в WHERE
SELECT
    e.employee_id "Employee ID",
    e.last_name "Employee Last Name",
    e.first_name 'Employee First Name',
    e.position 'Employee Title',
    e.store_id "Employee Store ID",
    s.store_id "Store ID",
    s.store_name "Store name",
    s.city "Store city"
FROM
    employee AS e,
    store AS s
WHERE
    e.store_id = s.store_id;

-- 5.4: Працівники, які оформлювали замовлення: INNER JOIN з умовою з'єднання в ON (у store роль invoice виконує таблиця orders)
SELECT
    e.employee_id "Employee ID",
    e.last_name "Employee Last Name",
    e.first_name 'Employee First Name',
    e.position 'Employee Title',
    o.employee_id "Order Employee ID",
    o.orders_id 'Order',
    o.transaction_moment 'Transaction moment'
FROM
    employee AS e
JOIN
    orders AS o
ON
    e.employee_id = o.employee_id
ORDER BY
    o.transaction_moment;

-- 5.4 (варіант 2): той самий результат через JOIN ... USING; запис коротший, бо стовпець зв'язку в обох таблицях називається однаково
SELECT
    e.employee_id "Employee ID",
    e.last_name "Employee Last Name",
    e.first_name 'Employee First Name',
    e.position 'Employee Title',
    o.employee_id "Order Employee ID",
    o.orders_id 'Order',
    o.transaction_moment 'Transaction moment'
FROM
    employee AS e
JOIN
    orders AS o
USING (employee_id)
ORDER BY
    o.transaction_moment;

-- 5.5: Той самий результат через NATURAL JOIN: MySQL сам з'єднує таблиці за однойменними стовпцями (тут employee_id), тому умову не пишемо
SELECT
    e.employee_id "Employee ID",
    e.last_name "Employee Last Name",
    e.first_name 'Employee First Name',
    e.position 'Employee Title',
    o.employee_id "Order Employee ID",
    o.orders_id 'Order',
    o.transaction_moment 'Transaction moment'
FROM
    employee AS e
NATURAL JOIN
    orders AS o
ORDER BY
    o.transaction_moment;

-- 5.6: Працівники, їхні замовлення та клієнти (три таблиці). employee й orders з'єднано через NATURAL JOIN, а customer додано через USING (customer_id): у employee та customer однакові first_name і last_name, тож NATURAL JOIN помилково зіставив би ще й їх
SELECT
    e.employee_id "Employee ID",
    e.last_name "Employee Last Name",
    e.first_name 'Employee First Name',
    e.position 'Employee Title',
    o.employee_id "Order Employee ID",
    o.orders_id 'Order',
    o.customer_id 'Order Customer ID',
    o.transaction_moment 'Transaction moment',
    c.customer_id 'Customer ID',
    c.last_name 'Customer Last Name',
    c.first_name 'Customer First Name'
FROM
    employee AS e
NATURAL JOIN
    orders AS o
JOIN
    customer AS c
USING (customer_id)
ORDER BY
    o.transaction_moment;

-- 5.7: Замовлення неавторизованим клієнтам: LEFT JOIN зберігає всі замовлення, а WHERE customer_id IS NULL залишає лише ті, де клієнта немає
SELECT
    e.employee_id "Employee ID",
    e.last_name "Employee Last Name",
    e.first_name 'Employee First Name',
    e.position 'Employee Title',
    o.orders_id 'Order',
    o.customer_id 'Order Customer ID',
    o.transaction_moment 'Transaction moment',
    c.customer_id 'Customer ID',
    c.last_name 'Customer Last Name',
    c.first_name 'Customer First Name'
FROM
    employee AS e
NATURAL JOIN
    orders AS o
LEFT JOIN
    customer AS c
USING (customer_id)
WHERE customer_id IS NULL
ORDER BY
    o.transaction_moment;

-- 5.8: Організаційна структура мережі: RIGHT JOIN зберігає всіх працівників, навіть без магазину, а LEFT JOIN — навіть без керівника
SELECT
-- Employee as e
    e.employee_id 'Employee id',
    e.last_name 'Employee Last Name',
    e.first_name 'Employee First Name',
    e.position 'Employee position',
    e.manager_id 'Employee Manager Id',
    e.store_id 'Employee store_id',
-- Manager as m
    m.employee_id 'Manager ID',
    m.last_name 'Manager Last Name',
    m.first_name 'Manager First Name',
    m.position 'Manager position',
    m.store_id 'Manager Store Id',
-- store
    s.store_id 'Store ID',
    s.store_name 'Store Name',
    s.city 'Store City'
FROM
    store AS s
RIGHT JOIN
    employee AS e
ON
    e.store_id = s.store_id
LEFT JOIN
    employee AS m
ON e.manager_id = m.employee_id;

-- 5.9: Хто з працівників може / не може консультувати: UNION складає результати двох SELECT в одну таблицю, рядок під рядком
SELECT
    employee_id,
    first_name,
    last_name,
    position,
    'Consulting' as Responsibility
FROM
    employee
WHERE
    position LIKE '%консультант%'
UNION
SELECT
    employee_id,
    first_name,
    last_name,
    position, 'Not Consulting'
FROM
    employee
WHERE
    position NOT LIKE '%консультант%'
ORDER BY last_name;
