-- =====================================================================
-- TASK 3 : SQL FOR DATA ANALYSIS   |   Dataset 2 : HR / EMPLOYEES
-- Tool   : SQLite (works in DB Browser for SQLite / sqlite3 CLI)
-- Tables : departments, employees, projects, assignments
-- =====================================================================

-- ### Q01 SELECT + WHERE + ORDER BY : well-paid employees hired after 2022
SELECT emp_id, emp_name, job_title, salary, hire_date
FROM employees
WHERE salary > 70000 AND hire_date >= '2022-01-01'
ORDER BY salary DESC
LIMIT 10;

-- ### Q02 WHERE vs HAVING : departments with average salary above 60,000
-- WHERE removes unassigned employees first; HAVING filters the grouped result.
SELECT dept_id, COUNT(*) AS headcount, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE dept_id IS NOT NULL
GROUP BY dept_id
HAVING AVG(salary) > 60000
ORDER BY avg_salary DESC;

-- ### Q03 GROUP BY + SUM / AVG / MIN / MAX : salary statistics per department
SELECT d.dept_name,
       COUNT(e.emp_id)      AS headcount,
       SUM(e.salary)        AS total_payroll,
       ROUND(AVG(e.salary)) AS avg_salary,
       MIN(e.salary)        AS min_salary,
       MAX(e.salary)        AS max_salary
FROM employees e
INNER JOIN departments d ON d.dept_id = e.dept_id
GROUP BY d.dept_name
ORDER BY total_payroll DESC;

-- ### Q04 INNER JOIN : employees with their department and location
SELECT e.emp_id, e.emp_name, e.job_title, d.dept_name, d.location
FROM employees e
INNER JOIN departments d ON d.dept_id = e.dept_id
ORDER BY d.dept_name, e.emp_name
LIMIT 12;

-- ### Q05 LEFT JOIN : employees who are not assigned to any department
SELECT e.emp_id, e.emp_name, e.job_title, COALESCE(d.dept_name, 'Unassigned') AS dept_name
FROM employees e
LEFT JOIN departments d ON d.dept_id = e.dept_id
WHERE d.dept_id IS NULL;

-- ### Q06 RIGHT JOIN : departments that have no employees
SELECT d.dept_id, d.dept_name, d.location
FROM employees e
RIGHT JOIN departments d ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;

-- ### Q07 SELF JOIN : each employee with their manager's name
SELECT e.emp_name AS employee, e.job_title, m.emp_name AS manager
FROM employees e
LEFT JOIN employees m ON m.emp_id = e.manager_id
ORDER BY e.emp_id
LIMIT 10;

-- ### Q08 Subquery in WHERE : employees earning more than the company average
SELECT emp_name, job_title, salary,
       (SELECT ROUND(AVG(salary)) FROM employees) AS company_avg
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY salary DESC
LIMIT 10;

-- ### Q09 Correlated subquery : highest paid employee in each department
SELECT d.dept_name, e.emp_name, e.salary
FROM employees e
INNER JOIN departments d ON d.dept_id = e.dept_id
WHERE e.salary = (SELECT MAX(e2.salary) FROM employees e2 WHERE e2.dept_id = e.dept_id)
ORDER BY e.salary DESC;

-- ### Q10 Subquery with IN : employees working on at least one Engineering project
SELECT e.emp_id, e.emp_name, e.job_title
FROM employees e
WHERE e.emp_id IN (
      SELECT a.emp_id
      FROM assignments a
      WHERE a.project_id IN (SELECT project_id FROM projects WHERE dept_id = 1)
)
ORDER BY e.emp_id
LIMIT 10;

-- ### Q11 Multi-table JOIN + SUM : total hours per project
SELECT p.project_name, d.dept_name,
       COUNT(DISTINCT a.emp_id) AS people,
       SUM(a.hours_worked)      AS total_hours
FROM projects p
INNER JOIN departments d ON d.dept_id = p.dept_id
LEFT JOIN  assignments a ON a.project_id = p.project_id
GROUP BY p.project_name, d.dept_name
ORDER BY total_hours DESC;

-- ### Q12 NULL handling : total compensation with COALESCE
-- salary + NULL = NULL, so wrap nullable columns in COALESCE / IFNULL.
SELECT emp_name, salary, commission,
       salary + commission                  AS wrong_total_null_issue,
       salary + COALESCE(commission, 0)     AS total_compensation
FROM employees
WHERE dept_id = 2
ORDER BY emp_id
LIMIT 10;

-- ### Q13 NULL handling : counting NULL vs NOT NULL values
SELECT COUNT(*)                                         AS total_employees,
       COUNT(commission)                                AS with_commission,
       SUM(CASE WHEN commission IS NULL THEN 1 ELSE 0 END) AS without_commission,
       SUM(CASE WHEN dept_id    IS NULL THEN 1 ELSE 0 END) AS no_department
FROM employees;

-- ### Q14 Window function : salary rank inside each department
SELECT d.dept_name, e.emp_name, e.salary,
       RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS dept_rank
FROM employees e
INNER JOIN departments d ON d.dept_id = e.dept_id
ORDER BY d.dept_name, dept_rank
LIMIT 12;

-- ### Q15 CREATE VIEW : department summary
CREATE VIEW v_dept_summary AS
SELECT d.dept_id, d.dept_name, d.location,
       COUNT(e.emp_id)                    AS headcount,
       COALESCE(ROUND(AVG(e.salary)), 0)  AS avg_salary,
       COALESCE(SUM(e.salary), 0)         AS total_payroll
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name, d.location;

-- ### Q16 Using the view : departments ordered by payroll
SELECT * FROM v_dept_summary ORDER BY total_payroll DESC;

-- ### Q17 Optimization BEFORE index : full table SCAN on assignments
EXPLAIN QUERY PLAN
SELECT * FROM assignments WHERE emp_id = 10;

-- ### Q18 Create indexes on foreign-key / filter columns
CREATE INDEX idx_assign_emp ON assignments(emp_id);

-- ### Q19 Create index on employees(dept_id)
CREATE INDEX idx_emp_dept ON employees(dept_id);

-- ### Q20 Optimization AFTER index : plan now uses the index
EXPLAIN QUERY PLAN
SELECT * FROM assignments WHERE emp_id = 10;
