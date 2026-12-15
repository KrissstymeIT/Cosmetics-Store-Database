USE store;

-- ДЗ 1 (спосіб 1): замовлені товари з клієнтами та часом транзакції; equijoin: таблиці через кому у FROM, зв'язки в WHERE
SELECT
    orders.orders_id AS 'Orders ID',
    product.product_name AS 'Product name',
    category.category_name AS 'Product category',
    orders.transaction_moment AS 'Transaction moment',
    customer.last_name AS 'Customer last name',
    customer.first_name AS 'Customer first name'
FROM
    order_items,
    orders,
    product,
    category,
    customer
WHERE
    order_items.orders_id = orders.orders_id
    AND order_items.product_id = product.product_id
    AND product.category_id = category.category_id
    AND orders.customer_id = customer.customer_id
ORDER BY
    orders.orders_id;

-- ДЗ 1 (спосіб 2): те саме через INNER JOIN ... ON, кожну умову з'єднання записано окремо
SELECT
    orders.orders_id AS 'Orders ID',
    product.product_name AS 'Product name',
    category.category_name AS 'Product category',
    orders.transaction_moment AS 'Transaction moment',
    customer.last_name AS 'Customer last name',
    customer.first_name AS 'Customer first name'
FROM
    order_items
JOIN
    orders ON order_items.orders_id = orders.orders_id
JOIN
    product ON order_items.product_id = product.product_id
JOIN
    category ON product.category_id = category.category_id
JOIN
    customer ON orders.customer_id = customer.customer_id
ORDER BY
    orders.orders_id;

-- ДЗ 1 (спосіб 3): через JOIN ... USING; запис коротший, бо стовпці зв'язку мають однакові назви
SELECT
    orders.orders_id AS 'Orders ID',
    product.product_name AS 'Product name',
    category.category_name AS 'Product category',
    orders.transaction_moment AS 'Transaction moment',
    customer.last_name AS 'Customer last name',
    customer.first_name AS 'Customer first name'
FROM
    order_items
JOIN
    orders USING (orders_id)
JOIN
    product USING (product_id)
JOIN
    category USING (category_id)
JOIN
    customer USING (customer_id)
ORDER BY
    orders.orders_id;

-- ДЗ 1 (спосіб 4): через NATURAL JOIN; MySQL сам бере однойменні стовпці. У product та order_items є однойменне price, тому з product беремо підзапит лише з потрібними стовпцями, щоб з'єднання йшло тільки за product_id
SELECT
    orders.orders_id AS 'Orders ID',
    product.product_name AS 'Product name',
    category.category_name AS 'Product category',
    orders.transaction_moment AS 'Transaction moment',
    customer.last_name AS 'Customer last name',
    customer.first_name AS 'Customer first name'
FROM
    order_items
NATURAL JOIN
    orders
NATURAL JOIN
    (SELECT product_id, product_name, category_id FROM product) AS product
NATURAL JOIN
    category
NATURAL JOIN
    customer
ORDER BY
    orders.orders_id;

-- ДЗ 1 (спосіб 5): LEFT JOIN для customer; показує всі замовлення, зокрема від неавторизованих клієнтів (там клієнт = NULL)
SELECT
    orders.orders_id AS 'Orders ID',
    product.product_name AS 'Product name',
    category.category_name AS 'Product category',
    orders.transaction_moment AS 'Transaction moment',
    customer.last_name AS 'Customer last name',
    customer.first_name AS 'Customer first name'
FROM
    order_items
JOIN
    orders ON order_items.orders_id = orders.orders_id
JOIN
    product ON order_items.product_id = product.product_id
JOIN
    category ON product.category_id = category.category_id
LEFT JOIN
    customer ON orders.customer_id = customer.customer_id
ORDER BY
    orders.orders_id;

-- ДЗ 2: працівники магазину у Львові і товари, які вони продали з 2025-07-01 по 2025-10-01 (з'єднано сім таблиць)
SELECT
    orders.orders_id AS 'Orders ID',
    employee.last_name AS 'Employee last name',
    employee.first_name AS 'Employee first name',
    store.city AS 'Store city',
    product.product_name AS 'Product name',
    category.category_name AS 'Product category',
    orders.transaction_moment AS 'Transaction moment',
    customer.last_name AS 'Customer last name',
    customer.first_name AS 'Customer first name'
FROM
    order_items
JOIN
    orders ON order_items.orders_id = orders.orders_id
JOIN
    product ON order_items.product_id = product.product_id
JOIN
    category ON product.category_id = category.category_id
JOIN
    employee ON orders.employee_id = employee.employee_id
JOIN
    store ON employee.store_id = store.store_id
LEFT JOIN
    customer ON orders.customer_id = customer.customer_id
WHERE
    store.city = 'Львів'
    AND orders.transaction_moment BETWEEN '2025-07-01' AND '2025-10-01'
ORDER BY
    orders.orders_id;

-- ДЗ 3: усі клієнти, клієнти без замовлень і замовлення без клієнтів; FULL JOIN у MySQL немає, тому LEFT JOIN + UNION + RIGHT JOIN
SELECT
    c.customer_id AS 'Customer ID',
    c.last_name AS 'Last Name',
    c.first_name AS 'First Name',
    o.orders_id AS 'Orders ID',
    o.transaction_moment AS 'Transaction Moment'
FROM
    customer AS c
LEFT JOIN
    orders AS o ON c.customer_id = o.customer_id
UNION
SELECT
    c.customer_id AS 'Customer ID',
    c.last_name AS 'Last Name',
    c.first_name AS 'First Name',
    o.orders_id AS 'Orders ID',
    o.transaction_moment AS 'Transaction Moment'
FROM
    customer AS c
RIGHT JOIN
    orders AS o ON c.customer_id = o.customer_id
ORDER BY
    `Orders ID`;
