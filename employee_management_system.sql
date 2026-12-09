-- ============================================================================
-- Scenario: Employee Management System (PostgreSQL Assessment)
-- Database: employee_management_db
-- ============================================================================
-- Note: Run the following command once before executing this script in pgAdmin
-- or psql if the database does not already exist:
--   CREATE DATABASE employee_management_db;
-- Then connect to employee_management_db and run this entire script.
-- ============================================================================

-- Clean up existing tables if re-running the script
DROP TABLE IF EXISTS Employees CASCADE;
DROP TABLE IF EXISTS Departments CASCADE;

-- ============================================================================
-- Q1. Table Creation (DDL)
-- ============================================================================

-- 1. Create Departments table first (referenced by Employees)
CREATE TABLE Departments (
    dept_id   SERIAL PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);

-- 2. Create Employees table with constraints and Foreign Key to Departments
CREATE TABLE Employees (
    emp_id       SERIAL PRIMARY KEY,
    emp_name     VARCHAR(100) NOT NULL,
    email        VARCHAR(150) NOT NULL UNIQUE,
    salary       NUMERIC(10, 2) NOT NULL CHECK (salary > 0),
    dept_id      INTEGER NOT NULL,
    joining_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_employees_department
        FOREIGN KEY (dept_id)
        REFERENCES Departments(dept_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ============================================================================
-- Data Insertion (DML)
-- ============================================================================

-- 3. Insert 10 departments
INSERT INTO Departments (dept_name) VALUES
    ('IT'),
    ('Human Resources'),
    ('Finance'),
    ('Marketing'),
    ('Sales'),
    ('Operations'),
    ('Customer Support'),
    ('Research & Development'),
    ('Legal'),
    ('Administration');

-- 4. Insert 16 employees belonging to different departments
INSERT INTO Employees (emp_name, email, salary, dept_id, joining_date) VALUES
    ('Aarav Sharma',    'aarav.sharma@company.com',    75000.00, 1, '2022-03-15'), -- IT
    ('Priya Nair',      'priya.nair@company.com',      68000.00, 1, '2023-01-10'), -- IT
    ('Rohan Verma',     'rohan.verma@company.com',     52000.00, 1, '2023-07-22'), -- IT
    ('Sneha Iyer',      'sneha.iyer@company.com',      45000.00, 2, '2021-11-05'), -- Human Resources
    ('Vikram Patel',    'vikram.patel@company.com',    38000.00, 2, '2024-02-18'), -- Human Resources
    ('Ananya Gupta',    'ananya.gupta@company.com',    62000.00, 3, '2022-06-01'), -- Finance
    ('Karan Malhotra',  'karan.malhotra@company.com',  58000.00, 3, '2023-04-12'), -- Finance
    ('Meera Joshi',     'meera.joshi@company.com',     41000.00, 3, '2024-01-25'), -- Finance
    ('Siddharth Rao',   'siddharth.rao@company.com',   47000.00, 4, '2022-09-14'), -- Marketing
    ('Neha Kulkarni',   'neha.kulkarni@company.com',   36000.00, 4, '2024-03-08'), -- Marketing
    ('Arjun Reddy',     'arjun.reddy@company.com',     54000.00, 5, '2021-08-19'), -- Sales
    ('Divya Menon',     'divya.menon@company.com',     49000.00, 5, '2023-05-30'), -- Sales
    ('Rahul Das',       'rahul.das@company.com',       34000.00, 5, '2024-06-11'), -- Sales
    ('Pooja Singh',     'pooja.singh@company.com',     39500.00, 6, '2023-10-03'), -- Operations
    ('Nikhil Kapoor',   'nikhil.kapoor@company.com',   82000.00, 8, '2020-12-01'), -- Research & Development
    ('Kavya Krishnan',  'kavya.krishnan@company.com',  32000.00, 7, '2024-04-20'); -- Customer Support

-- ============================================================================
-- Section 1 – PostgreSQL SQL Queries
-- ============================================================================

-- Q1.1: Retrieve all employee records from the Employees table.
SELECT *
FROM Employees
ORDER BY emp_id;

-- Q1.2: Retrieve employees whose salary is greater than 40,000.
SELECT emp_id, emp_name, email, salary, dept_id, joining_date
FROM Employees
WHERE salary > 40000
ORDER BY salary DESC;

-- Q1.3: Display employees ordered by salary in descending order.
SELECT emp_id, emp_name, salary, dept_id
FROM Employees
ORDER BY salary DESC;

-- Q1.4: Find the total number of employees in the organization.
SELECT COUNT(*) AS total_employees
FROM Employees;

-- Q1.5: Calculate the average salary of employees.
SELECT ROUND(AVG(salary), 2) AS average_salary
FROM Employees;

-- Q1.6: Display the total number of employees in each department using GROUP BY.
SELECT d.dept_id,
       d.dept_name,
       COUNT(e.emp_id) AS employee_count
FROM Departments d
LEFT JOIN Employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY employee_count DESC, d.dept_id;

-- Q1.7: Retrieve employee names along with their department names using an INNER JOIN.
SELECT e.emp_id,
       e.emp_name,
       d.dept_name,
       e.salary
FROM Employees e
INNER JOIN Departments d ON e.dept_id = d.dept_id
ORDER BY e.emp_id;

-- ============================================================================
-- Section 2 – Practical SQL & Analysis
-- ============================================================================

-- Q2.1: Increase the salary of all employees in the IT department by 10%.
UPDATE Employees
SET salary = ROUND(salary * 1.10, 2)
WHERE dept_id = (
    SELECT dept_id
    FROM Departments
    WHERE dept_name = 'IT'
);

-- Verify updated salaries for IT department employees
SELECT e.emp_id, e.emp_name, d.dept_name, e.salary
FROM Employees e
INNER JOIN Departments d ON e.dept_id = d.dept_id
WHERE d.dept_name = 'IT'
ORDER BY e.emp_id;

-- Q2.2: Retrieve departments having more than 2 employees using GROUP BY and HAVING.
SELECT d.dept_id,
       d.dept_name,
       COUNT(e.emp_id) AS employee_count
FROM Departments d
INNER JOIN Employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
HAVING COUNT(e.emp_id) > 2
ORDER BY employee_count DESC, d.dept_name;

-- Q2.3: Find the employee receiving the highest salary using an SQL query.
SELECT e.emp_id,
       e.emp_name,
       e.email,
       e.salary,
       d.dept_name
FROM Employees e
INNER JOIN Departments d ON e.dept_id = d.dept_id
WHERE e.salary = (SELECT MAX(salary) FROM Employees);

-- ============================================================================
-- Section 3 – Indexing Concepts & Queries
-- ============================================================================

-- Q3.1: What is an Index in a database? Why is indexing important?
-- Answer:
--   An index is a separate, sorted data structure (most commonly a B-tree in
--   PostgreSQL) associated with a table that stores a copy of selected column
--   values along with pointers (CTIDs) to the corresponding rows on disk.
--   Indexing is important because it allows the database engine to locate
--   matching rows quickly without scanning the entire table (sequential scan),
--   dramatically speeding up SELECT queries, WHERE filters, JOINs, and ORDER BY
--   operations on large datasets.

-- Q3.2: Explain the difference between a Primary Key Index and a normal Index.
-- Answer:
--   - Primary Key Index: Automatically created by PostgreSQL when a PRIMARY KEY
--     constraint is defined. It enforces both uniqueness (no duplicate values)
--     and NOT NULL on the key column(s). A table can have only one primary key.
--   - Normal (Secondary) Index: Created explicitly with CREATE INDEX to speed up
--     lookups on non-key columns. Unless declared UNIQUE, it allows duplicate
--     values and NULLs, and a table can have multiple normal indexes.

-- Q3.3: Create an index on the salary column of the Employees table using PostgreSQL.
CREATE INDEX idx_employees_salary
ON Employees (salary);

-- Q3.4: Write a query to view the indexes created on the Employees table.
-- Also, explain how an index can improve SELECT query performance and affect
-- INSERT/UPDATE operations.
SELECT indexname,
       indexdef
FROM pg_indexes
WHERE tablename = 'employees'
ORDER BY indexname;

-- Explanation (Q3.4):
--   - SELECT performance: With idx_employees_salary, queries filtering, sorting,
--     or finding MIN/MAX on `salary` (e.g., WHERE salary > 40000, ORDER BY salary)
--     can use an Index Scan or Index-Only Scan instead of a full table scan,
--     reducing disk I/O and execution time from O(N) to O(log N).
--   - INSERT / UPDATE / DELETE overhead: Whenever a row is inserted, deleted,
--     or its indexed column (`salary`) is updated, PostgreSQL must also update
--     the index structure to keep it synchronized with the table data. This adds
--     extra CPU and disk write overhead to write operations and consumes
--     additional storage space.
