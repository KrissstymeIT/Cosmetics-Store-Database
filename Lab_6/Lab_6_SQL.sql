USE company;

-- 6.1: ID працівника (з нулями до 5 символів), повне ім'я та згенерований email; рядкові функції LPAD, CONCAT_WS, CONCAT, LOWER
SELECT
    LPAD(employee_id,5,'0') as 'Employee ID',
    CONCAT_WS(" ",last_name, first_name) as 'Full name',
    -- CONCAT_WS(" ",last_name, first_name, position) as 'Full name with Position',
    CONCAT(LOWER(first_name),".",LOWER(last_name),"@company.com" ) as 'email'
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
    bonus IS NOT NULL;

-- 6.3 (звіт 2): Найнижча й найвища ставка, середня премія на працівника з премією та на всю компанію; MIN, MAX, AVG, SUM, COUNT
SELECT
    MIN(rate) 'Lowest salary',
    MAX(rate) 'Highest salary',
    FORMAT(AVG(bonus),2)
    AS 'Average Bonus by Employee',
    FORMAT(SUM(bonus) / COUNT(*),2)
    AS 'Average Bonus by Company'
FROM employee;

-- 6.4 (1): Кількість офісів і кількість міст, де є представництва; COUNT(*), COUNT(DISTINCT)
SELECT
    COUNT(*) AS
    'Count of Offices',
    COUNT(DISTINCT city) AS
    'Count of representative
    offices of cities'
FROM department;

-- 6.4 (2): Кількість працівників за посадами; GROUP BY position
SELECT
    position As
    'Position',
    COUNT(*) AS
    'Count Employee
    by Position'
FROM employee
GROUP BY position;

-- 6.4 (3): Кількість працівників у кожному відділі; GROUP BY department_id
SELECT
    department_id AS
    'Department id',
    COUNT(*) AS
    'Count of employees
    by Department'
FROM employee
GROUP BY department_id;

-- 6.4 (4): Кількість працівників за посадами в кожному відділі; GROUP BY за двома стовпцями
SELECT
    department_id AS
    'Department id',
    position As
    'Position',
    COUNT(*) AS
    'Count of employees
    by Position
    for each Departmenn'
FROM employee
GROUP BY department_id, position
ORDER BY COUNT(*) DESC;

-- 6.5 (1): Посади у відділах, де працює понад 1 співробітник; GROUP BY + HAVING COUNT(*) > 1
SELECT
    department_id,
    position,
    COUNT(*) AS 'Count Employee'
FROM
    employee
GROUP BY
    department_id, position
HAVING
    COUNT(*) > 1;

-- 6.5 (2): Відділи та посади зі Львова, де працює лише один співробітник; WHERE + GROUP BY + HAVING COUNT(*) = 1
SELECT
    d.department_name,
    position,
    COUNT(*) 'Count Employee by Position'
FROM
    employee e
JOIN
    department d
ON
    e.department_id = d.department_id
WHERE
    city = 'LVIV'
GROUP BY
    position, d.department_id
HAVING
    COUNT(*) = 1
ORDER BY d.department_name;

-- 6.5 (3): Відділи, співробітники та їхні посади, що здійснили понад 10 продажів; JOIN + GROUP BY + HAVING COUNT(invoice_id) > 10
SELECT
    d.department_name,
    last_name,
    first_name,
    position,
    COUNT(invoice_id) 'Employee by Sales'
FROM
    department d
JOIN
    employee e
ON
    d.department_id = e.department_id
JOIN
    invoice i
ON
    e.employee_id = i.employee_id
GROUP BY
    i.employee_id
HAVING
    COUNT(invoice_id) > 10
ORDER BY COUNT(invoice_id) DESC;
