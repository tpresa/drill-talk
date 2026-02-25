-- =============================================================
-- Apache Drill SQL Examples
-- =============================================================
-- Apache Drill allows you to query files directly without
-- creating tables or defining schemas (schema-on-read).
-- =============================================================

-- -------------------------------------------------------------
-- 1. BASIC QUERIES ON JSON FILES
-- -------------------------------------------------------------

-- Query all employees
SELECT * FROM dfs.`/path/to/data/employees.json`;

-- Select specific columns
SELECT name, department, salary
FROM dfs.`/path/to/data/employees.json`;

-- Filter with WHERE clause
SELECT name, salary
FROM dfs.`/path/to/data/employees.json`
WHERE department = 'Engineering';

-- Order results
SELECT name, salary
FROM dfs.`/path/to/data/employees.json`
ORDER BY salary DESC;

-- -------------------------------------------------------------
-- 2. AGGREGATIONS
-- -------------------------------------------------------------

-- Count employees per department
SELECT department, COUNT(*) as employee_count
FROM dfs.`/path/to/data/employees.json`
GROUP BY department;

-- Average salary by department
SELECT department,
       AVG(salary) as avg_salary,
       MIN(salary) as min_salary,
       MAX(salary) as max_salary
FROM dfs.`/path/to/data/employees.json`
GROUP BY department;

-- -------------------------------------------------------------
-- 3. QUERYING CSV FILES
-- -------------------------------------------------------------

-- Query CSV file (Drill auto-detects headers)
SELECT * FROM dfs.`/path/to/data/sales.csv`;

-- Calculate total revenue per customer
SELECT customer,
       SUM(CAST(quantity AS INT) * CAST(price AS DOUBLE)) as total_revenue
FROM dfs.`/path/to/data/sales.csv`
GROUP BY customer
ORDER BY total_revenue DESC;

-- Filter by date range
SELECT * FROM dfs.`/path/to/data/sales.csv`
WHERE order_date >= '2024-01-17';

-- -------------------------------------------------------------
-- 4. WORKING WITH NESTED JSON
-- -------------------------------------------------------------

-- Access nested fields using dot notation
SELECT user_id,
       username,
       profile.first_name as first_name,
       profile.last_name as last_name,
       profile.age as age
FROM dfs.`/path/to/data/nested_data.json`;

-- Flatten nested arrays with FLATTEN()
SELECT user_id,
       username,
       FLATTEN(orders) as order_info
FROM dfs.`/path/to/data/nested_data.json`;

-- Query flattened array elements
SELECT t.user_id,
       t.username,
       t.order_item.order_id as order_id,
       t.order_item.total as total
FROM (
    SELECT user_id, username, FLATTEN(orders) as order_item
    FROM dfs.`/path/to/data/nested_data.json`
) t;

-- -------------------------------------------------------------
-- 5. WORKING WITH ARRAYS
-- -------------------------------------------------------------

-- Check array length
SELECT name,
       REPEATED_COUNT(skills) as skill_count
FROM dfs.`/path/to/data/employees.json`;

-- Check if array contains a value
SELECT name, skills
FROM dfs.`/path/to/data/employees.json`
WHERE 'Python' IN (FLATTEN(skills));

-- -------------------------------------------------------------
-- 6. JOINING DATA FROM DIFFERENT SOURCES
-- -------------------------------------------------------------

-- Join JSON and CSV files
SELECT e.name, e.department, s.product, s.quantity
FROM dfs.`/path/to/data/employees.json` e
JOIN dfs.`/path/to/data/sales.csv` s
ON e.department = 'Sales';

-- -------------------------------------------------------------
-- 7. QUERYING DIRECTORIES (MULTIPLE FILES)
-- -------------------------------------------------------------

-- Query all JSON files in a directory
SELECT * FROM dfs.`/path/to/data/*.json`;

-- Query with directory/file metadata
SELECT dir0, dir1, filename, *
FROM dfs.`/path/to/logs/`;

-- -------------------------------------------------------------
-- 8. USEFUL FUNCTIONS
-- -------------------------------------------------------------

-- String functions
SELECT name,
       UPPER(name) as upper_name,
       LENGTH(name) as name_length,
       SUBSTR(name, 1, 5) as short_name
FROM dfs.`/path/to/data/employees.json`;

-- Date functions (on CSV data)
SELECT order_id,
       order_date,
       EXTRACT(YEAR FROM CAST(order_date AS DATE)) as year,
       EXTRACT(MONTH FROM CAST(order_date AS DATE)) as month
FROM dfs.`/path/to/data/sales.csv`;

-- Conditional logic
SELECT name,
       salary,
       CASE
           WHEN salary >= 100000 THEN 'Senior'
           WHEN salary >= 70000 THEN 'Mid-level'
           ELSE 'Junior'
       END as level
FROM dfs.`/path/to/data/employees.json`;

-- -------------------------------------------------------------
-- 9. SYSTEM QUERIES
-- -------------------------------------------------------------

-- Show available storage plugins
SHOW DATABASES;

-- Show schemas in a plugin
SHOW SCHEMAS;

-- Describe file structure
DESCRIBE dfs.`/path/to/data/employees.json`;

-- -------------------------------------------------------------
-- 10. CREATING VIEWS (Optional)
-- -------------------------------------------------------------

-- Create a view for complex queries
CREATE VIEW dfs.tmp.engineering_team AS
SELECT name, salary, skills
FROM dfs.`/path/to/data/employees.json`
WHERE department = 'Engineering';

-- Query the view
SELECT * FROM dfs.tmp.engineering_team;

-- Drop the view
DROP VIEW dfs.tmp.engineering_team;
