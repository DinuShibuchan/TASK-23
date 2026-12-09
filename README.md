# Employee Management System — PostgreSQL Assessment

This repository contains the complete PostgreSQL implementation, SQL queries, explanations, and verified pgAdmin 4 execution screenshots for the **Employee Management System** assessment.

---

## Project Structure

- [`employee_management_system.sql`](employee_management_system.sql) — Single, well-commented SQL script containing all DDL, DML, queries, and written answers.
- [`Output/`](Output/) — Verified pgAdmin 4 execution screenshots for every table creation, data insertion, and query.
- `README.md` — Documentation, explanations, and visual output gallery.

---

## Database & Schema Setup

Database name: **`employee_management_db`** (PostgreSQL 18)

### 1. `Departments` Table
| Column | Data Type | Constraints |
| :--- | :--- | :--- |
| `dept_id` | `SERIAL` | `PRIMARY KEY` |
| `dept_name` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` |

- **Screenshot:** ![Create Departments Table](Output/01_create_departments_table.png)

### 2. `Employees` Table
| Column | Data Type | Constraints |
| :--- | :--- | :--- |
| `emp_id` | `SERIAL` | `PRIMARY KEY` |
| `emp_name` | `VARCHAR(100)` | `NOT NULL` |
| `email` | `VARCHAR(150)` | `NOT NULL`, `UNIQUE` |
| `salary` | `NUMERIC(10, 2)` | `NOT NULL`, `CHECK (salary > 0)` |
| `dept_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` → `Departments(dept_id)` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`) |
| `joining_date` | `DATE` | `NOT NULL`, `DEFAULT CURRENT_DATE` |

- **Screenshot:** ![Create Employees Table](Output/02_create_employees_table.png)

### 3. Sample Data Insertion
- **10 Departments** inserted (`IT`, `Human Resources`, `Finance`, `Marketing`, `Sales`, `Operations`, `Customer Support`, `Research & Development`, `Legal`, `Administration`).
  - ![Insert 10 Departments](Output/03_insert_departments.png)
- **16 Employees** inserted across multiple departments with varied salaries and joining dates.
  - ![Insert 16 Employees](Output/04_insert_employees.png)

---

## Section 1 – PostgreSQL SQL Queries

### Q1.1: Retrieve all employee records from the `Employees` table
Returns all 16 employee rows ordered by `emp_id`.
- **Output:** ![All Employees](Output/05_q1_1_all_employees.png)

### Q1.2: Retrieve employees whose salary is greater than 40,000
Filters employees using `WHERE salary > 40000` (returns 11 rows) ordered by salary descending.
- **Output:** ![Employees with Salary > 40000](Output/06_q1_2_salary_gt_40000.png)

### Q1.3: Display employees ordered by salary in descending order
Sorts all 16 employees from highest salary (`82000.00`) to lowest (`32000.00`).
- **Output:** ![Employees Ordered by Salary DESC](Output/07_q1_3_ordered_by_salary_desc.png)

### Q1.4: Find the total number of employees in the organization
Uses `COUNT(*)` to return `total_employees = 16`.
- **Output:** ![Total Employees](Output/08_q1_4_total_employees.png)

### Q1.5: Calculate the average salary of employees
Uses `ROUND(AVG(salary), 2)` to compute the organization's initial average salary (`50781.25`).
- **Output:** ![Average Salary](Output/09_q1_5_average_salary.png)

### Q1.6: Display the total number of employees in each department using `GROUP BY`
Uses `LEFT JOIN` from `Departments` to `Employees` with `GROUP BY d.dept_id, d.dept_name` so departments with `0` employees (`Legal`, `Administration`) are also shown.
- **Output:** ![Employees per Department](Output/10_q1_6_employees_per_department.png)

### Q1.7: Retrieve employee names along with their department names using an `INNER JOIN`
Joins `Employees` and `Departments` on `dept_id` to display each employee alongside their department name.
- **Output:** ![Employees INNER JOIN Departments](Output/11_q1_7_employees_inner_join_departments.png)

---

## Section 2 – Practical SQL & Analysis

### Q2.1: Increase the salary of all employees in the `IT` department by 10%
Uses `UPDATE Employees SET salary = ROUND(salary * 1.10, 2)` filtered by a subquery matching `dept_name = 'IT'`. Updated 3 rows:
- `Aarav Sharma`: `75000.00` → `82500.00`
- `Priya Nair`: `68000.00` → `74800.00`
- `Rohan Verma`: `52000.00` → `57200.00`

- **Update Output (`UPDATE 3`):** ![Update IT Salaries](Output/12_q2_1_update_it_salary_10_percent.png)
- **Verification Output:** ![Verify IT Updated Salaries](Output/13_q2_1_verify_it_updated_salaries.png)

### Q2.2: Retrieve departments having more than 2 employees using `GROUP BY` and `HAVING`
Returns the 3 departments with more than 2 employees: `Finance` (3), `IT` (3), and `Sales` (3).
- **Output:** ![Departments with > 2 Employees](Output/14_q2_2_departments_more_than_2_employees.png)

### Q2.3: Find the employee receiving the highest salary using an SQL query
Uses `WHERE e.salary = (SELECT MAX(salary) FROM Employees)` joined with `Departments`, returning `Aarav Sharma` (`82500.00`, `IT`).
- **Output:** ![Highest Salary Employee](Output/15_q2_3_highest_salary_employee.png)

---

## Section 3 – Indexing Concepts & Queries

### 1. What is an Index in a database? Why is indexing important?
An **index** is a separate, sorted data structure (most commonly a **B-tree** in PostgreSQL) associated with a table. It stores a copy of the indexed column values along with pointers (row locations / CTIDs) to the full rows on disk.

**Why it is important:**
- Avoids full table scans (sequential scans) on large datasets.
- Dramatically speeds up `SELECT` queries, `WHERE` filtering, `JOIN` lookups, and `ORDER BY` sorting.

### 2. Difference between a Primary Key Index and a Normal Index
| Feature | Primary Key Index | Normal (Secondary) Index |
| :--- | :--- | :--- |
| **Creation** | Automatically created by PostgreSQL when a `PRIMARY KEY` constraint is defined. | Explicitly created using `CREATE INDEX`. |
| **Uniqueness** | Strictly enforces unique values (no duplicates). | Allows duplicate values unless `UNIQUE` is specified. |
| **NULL Values** | Disallows `NULL` values (`NOT NULL` is enforced). | Allows `NULL` values. |
| **Count per Table** | Only **one** primary key per table. | **Multiple** normal indexes can exist on a table. |

### 3. Create an index on the `salary` column of the `Employees` table
```sql
CREATE INDEX idx_employees_salary
ON Employees (salary);
```
- **Output:** ![Create Salary Index](Output/16_q3_3_create_salary_index.png)

### 4. View indexes on `Employees` and explain performance effects
```sql
SELECT indexname,
       indexdef
FROM pg_indexes
WHERE tablename = 'employees'
ORDER BY indexname;
```
- **Output:** ![View Employees Indexes](Output/17_q3_4_view_employees_indexes.png)
  - Lists `employees_pkey` (Primary Key on `emp_id`), `employees_email_key` (Unique constraint on `email`), and `idx_employees_salary` (B-tree index on `salary`).

**Performance Impact:**
- **`SELECT` queries (Improves):** Queries that filter (`WHERE salary > 40000`), sort (`ORDER BY salary DESC`), or compute aggregates (`MAX(salary)`) can use an **Index Scan** or **Index-Only Scan** instead of scanning every row in the table, reducing lookup time from $O(N)$ to $O(\log N)$.
- **`INSERT` / `UPDATE` operations (Adds Overhead):** Whenever a row is inserted, deleted, or its indexed `salary` column is updated, PostgreSQL must also update the B-tree index structure to keep it synchronized with the table data. This introduces extra CPU and disk write overhead on write operations and uses additional disk space.

---

## How to Run the Script

### In pgAdmin 4
1. Create the database `employee_management_db` (if it does not exist).
2. Open **Query Tool** on `employee_management_db`.
3. Open [`employee_management_system.sql`](employee_management_system.sql) and execute it (`F5`).

### In `psql` (CLI)
```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -d employee_management_db -v ON_ERROR_STOP=1 -e -f "c:\BENIEX\TASK-23\employee_management_system.sql"
```
