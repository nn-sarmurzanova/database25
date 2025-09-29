-- Laboratory Work #3 - DML Operations

CREATE DATABASE IF NOT EXISTS advanced_lab;
USE advanced_lab;


CREATE TABLE IF NOT EXISTS employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    department VARCHAR(50),
    salary INT,
    hire_date DATE,
    status VARCHAR(20) DEFAULT 'Active'
);


CREATE TABLE IF NOT EXISTS departments (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE,
    budget INT,
    manager_id INT,
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id) ON DELETE SET NULL
);


ALTER TABLE employees
ADD COLUMN dept_id INT,
ADD CONSTRAINT fk_department
FOREIGN KEY (dept_id) REFERENCES departments(dept_id) ON DELETE SET NULL;



CREATE TABLE IF NOT EXISTS projects (
    project_id INT AUTO_INCREMENT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    dept_id INT,
    start_date DATE,
    end_date DATE,
    budget INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id) ON DELETE CASCADE
);



INSERT INTO departments (dept_name, budget) VALUES
('HR', 100000),
('IT', 500000),
('Sales', 300000),
('Marketing', 250000),
('Finance', 400000);



INSERT INTO employees (first_name, last_name, department, salary, hire_date, status, dept_id) VALUES
('John', 'Doe', 'IT', 60000, '2019-03-15', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'IT')),
('Jane', 'Smith', 'HR', 55000, '2020-01-10', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'HR')),
('Peter', 'Jones', 'Sales', 70000, '2018-06-20', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'Sales')),
('Mary', 'Brown', 'IT', 85000, '2017-11-01', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'IT')),
('David', 'Lee', 'Marketing', 62000, '2021-02-28', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'Marketing')),
('Sarah', 'Davis', 'Finance', 90000, '2016-09-01', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'Finance')),
('Michael', 'Wilson', 'IT', 75000, '2020-07-01', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'IT')),
('Emily', 'Clark', 'HR', 58000, '2021-04-01', 'Inactive', (SELECT dept_id FROM departments WHERE dept_name = 'HR')),
('Chris', 'Martinez', 'Sales', 68000, '2019-12-12', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'Sales')),
('Anna', 'Garcia', 'Marketing', 72000, '2018-08-01', 'Active', (SELECT dept_id FROM departments WHERE dept_name = 'Marketing'));


UPDATE departments SET manager_id = (SELECT emp_id FROM employees WHERE first_name = 'Mary' AND last_name = 'Brown') WHERE dept_name = 'IT';

UPDATE departments SET manager_id = (SELECT emp_id FROM employees WHERE first_name = 'Jane' AND last_name = 'Smith') WHERE dept_name = 'HR';
UPDATE departments SET manager_id = (SELECT emp_id FROM employees WHERE first_name = 'Peter' AND last_name = 'Jones') WHERE dept_name = 'Sales';
UPDATE departments SET manager_id = (SELECT emp_id FROM employees WHERE first_name = 'Anna' AND last_name = 'Garcia') WHERE dept_name = 'Marketing';
UPDATE departments SET manager_id = (SELECT emp_id FROM employees WHERE first_name = 'Sarah' AND last_name = 'Davis') WHERE dept_name = 'Finance';


INSERT INTO projects (project_name, dept_id, start_date, end_date, budget) VALUES
('Website Redesign', (SELECT dept_id FROM departments WHERE dept_name = 'IT'), '2022-01-01', '2022-06-30', 150000),
('HR System Upgrade', (SELECT dept_id FROM departments WHERE dept_name = 'HR'), '2022-03-01', '2022-09-30', 80000),
('New Product Launch', (SELECT dept_id FROM departments WHERE dept_name = 'Sales'), '2022-02-15', '2022-08-15', 200000),
('Marketing Campaign Q3', (SELECT dept_id FROM departments WHERE dept_name = 'Marketing'), '2022-07-01', '2022-09-30', 120000),
('Financial Audit 2022', (SELECT dept_id FROM departments WHERE dept_name = 'Finance'), '2022-05-01', '2022-11-30', 100000),
('Mobile App Development', (SELECT dept_id FROM departments WHERE dept_name = 'IT'), '2023-01-01', '2023-12-31', 300000);



-- 2. INSERT with column specification

INSERT INTO employees (first_name, last_name, dept_id)
VALUES ('New', 'Employee', (SELECT dept_id FROM departments WHERE dept_name = 'HR'));


-- 3. INSERT with DEFAULT values

INSERT INTO employees (first_name, last_name, dept_id, salary, hire_date)
VALUES ('Default', 'User', (SELECT dept_id FROM departments WHERE dept_name = 'IT'), 50000, CURDATE());


-- 4. INSERT multiple rows in single statement

INSERT INTO departments (dept_name, budget) VALUES
('Research', 200000),
('Operations', 350000),
('Customer Service', 180000);


-- 5. INSERT with expressions

INSERT INTO employees (first_name, last_name, dept_id, salary, hire_date)
VALUES ('Calc', 'Salary', (SELECT dept_id FROM departments WHERE dept_name = 'Sales'), 50000 * 1.1, CURDATE());


-- 6. INSERT from SELECT (subquery)

CREATE TEMPORARY TABLE temp_employees AS
SELECT emp_id, first_name, last_name, department, salary, hire_date, status, dept_id
FROM employees
WHERE 1 = 0; 

INSERT INTO temp_employees (emp_id, first_name, last_name, department, salary, hire_date, status, dept_id)
SELECT emp_id, first_name, last_name, 'IT' AS department, salary, hire_date, status, dept_id
FROM employees
WHERE department = 'IT';


-- 7. UPDATE with arithmetic expressions

UPDATE employees
SET salary = salary * 1.1;


-- 8. UPDATE with WHERE clause and multiple conditions

UPDATE employees
SET status = 'Senior'
WHERE salary > 60000 AND hire_date < '2020-01-01';


-- 9. UPDATE using CASE expression

UPDATE employees
SET department = CASE
    WHEN salary > 80000 THEN 'Management'
    WHEN salary BETWEEN 50000 AND 80000 THEN 'Senior'
    ELSE 'Junior'
END;


-- 10. UPDATE with DEFAULT

UPDATE employees
SET department = NULL, dept_id = NULL
WHERE status = 'Inactive';
-- COMMENT: Устанавливаем отдел и ID отдела в NULL для сотрудников со статусом 'Inactive', так как столбцы не имеют предопределенного значения по умолчанию.

-- 11. Update with subquery

UPDATE departments d
SET budget = (
    SELECT AVG(e.salary) * 1.20
    FROM employees e
    WHERE e.dept_id = d.dept_id
);


UPDATE employees
SET salary = salary * 1.15,
    status = 'Promoted'
WHERE dept_id = (SELECT dept_id FROM departments WHERE dept_name = 'Sales');


-- 13. DELETE with simple WHERE condition

INSERT INTO employees (first_name, last_name, dept_id, salary, hire_date, status) VALUES
('Former', 'Employee', (SELECT dept_id FROM departments WHERE dept_name = 'HR'), 45000, '2021-01-01', 'Terminated');

DELETE FROM employees
WHERE status = 'Terminated';
-- 14. DELETE with complex WHERE clause

INSERT INTO employees (first_name, last_name, department, salary, hire_date, status) VALUES
('Temp', 'Delete', NULL, 35000, '2023-06-15', 'Active');

DELETE FROM employees
WHERE salary < 40000
  AND hire_date > '2023-01-01'
  AND dept_id IS NULL; -- Using dept_id for NULL check

-- 15. DELETE with subquery


DELETE FROM departments
WHERE dept_id NOT IN (SELECT DISTINCT dept_id FROM employees WHERE dept_id IS NOT NULL);

-- 16. DELETE with RETURNING clause



SELECT * FROM projects WHERE end_date < '2023-01-01'; -- First, view what will be deleted
DELETE FROM projects
WHERE end_date < '2023-01-01';


-- 17. INSERT with NULL values

INSERT INTO employees (first_name, last_name, department, salary, hire_date, status, dept_id)
VALUES ('Null', 'Worker', NULL, NULL, CURDATE(), 'Active', NULL);


-- 18. UPDATE NULL handling

UPDATE employees
SET department = 'Unassigned',
    dept_id = (SELECT dept_id FROM departments WHERE dept_name = 'Operations' LIMIT 1) -- Assign to a real dept_id if possible, otherwise keep NULL
WHERE dept_id IS NULL AND department IS NULL;


-- 19. DELETE with NULL conditions

DELETE FROM employees
WHERE salary IS NULL OR dept_id IS NULL;

-- 20. INSERT with RETURNING

INSERT INTO employees (first_name, last_name, dept_id, salary, hire_date, status)
VALUES ('Return', 'Employee', (SELECT dept_id FROM departments WHERE dept_name = 'Finance'), 70000, CURDATE(), 'Active');
SELECT emp_id, CONCAT(first_name, ' ', last_name) AS full_name
FROM employees
WHERE first_name = 'Return' AND last_name = 'Employee'
ORDER BY emp_id DESC LIMIT 1; -- Get the last inserted one

-- 21. UPDATE with RETURNING

SELECT emp_id, salary AS old_salary
FROM employees
WHERE dept_id = (SELECT dept_id FROM departments WHERE dept_name = 'IT');


UPDATE employees
SET salary = salary + 5000
WHERE dept_id = (SELECT dept_id FROM departments WHERE dept_name = 'IT');


SELECT emp_id, salary AS new_salary
FROM employees
WHERE dept_id = (SELECT dept_id FROM departments WHERE dept_name = 'IT');

-- 22. DELETE with RETURNING all columns

SELECT * FROM employees WHERE hire_date < '2020-01-01'; -- First, view what will be deleted
DELETE FROM employees
WHERE hire_date < '2020-01-01';

-- 23. Conditional INSERT (WHERE NOT EXISTS)

INSERT INTO employees (first_name, last_name, dept_id, salary, hire_date, status)
SELECT 'Unique', 'Person', (SELECT dept_id FROM departments WHERE dept_name = 'Marketing'), 60000, CURDATE(), 'Active'
WHERE NOT EXISTS (
    SELECT 1 FROM employees
    WHERE first_name = 'Unique' AND last_name = 'Person'
);


-- 24. UPDATE with JOIN logic using subqueries

UPDATE employees e
SET salary = e.salary * (
    CASE
        WHEN (SELECT budget FROM departments d WHERE d.dept_id = e.dept_id) > 100000 THEN 1.10
        ELSE 1.05
    END
);

-- 25. Bulk operations

INSERT INTO employees (first_name, last_name, dept_id, salary, hire_date, status) VALUES
('Bulk1', 'User', (SELECT dept_id FROM departments WHERE dept_name = 'IT'), 50000, CURDATE(), 'Active'),
('Bulk2', 'User', (SELECT dept_id FROM departments WHERE dept_name = 'IT'), 52000, CURDATE(), 'Active'),
('Bulk3', 'User', (SELECT dept_id FROM departments WHERE dept_name = 'HR'), 48000, CURDATE(), 'Active'),
('Bulk4', 'User', (SELECT dept_id FROM departments WHERE dept_name = 'Sales'), 55000, CURDATE(), 'Active'),
('Bulk5', 'User', (SELECT dept_id FROM departments WHERE dept_name = 'Marketing'), 51000, CURDATE(), 'Active');

UPDATE employees
SET salary = salary * 1.10
WHERE first_name LIKE 'Bulk%' AND last_name = 'User';


-- 26. Data migration simulation

CREATE TABLE IF NOT EXISTS employee_archive LIKE employees;

INSERT INTO employee_archive
SELECT * FROM employees WHERE status = 'Inactive';

DELETE FROM employees WHERE status = 'Inactive';


-- 27. Complex business logic

UPDATE projects p
SET end_date = DATE_ADD(p.end_date, INTERVAL 30 DAY) 
WHERE p.budget > 50000
  AND p.dept_id IN (
      SELECT d.dept_id
      FROM departments d
      JOIN employees e ON d.dept_id = e.dept_id
      GROUP BY d.dept_id
      HAVING COUNT(e.emp_id) > 3
  );

DROP TEMPORARY TABLE IF EXISTS temp_employees;