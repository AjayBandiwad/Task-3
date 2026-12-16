# Task-3
Task 3 – SQL for Data Analysis (Elevate Labs Data Analyst Internship)
Objective: Use SQL to extract and analyse data from a database.
Tool: SQLite (3.39+ needed for `RIGHT JOIN`) · Language: SQL (+ small Python helpers to build the DBs and capture screenshots)
I used two datasets so the same concepts are practised on different business problems:
#	Dataset	Tables	Business questions
1	E-commerce	`customers`, `products`, `orders`, `order_items` (200 / 40 / 1,500 / 3,743 rows)	revenue, ARPU, top customers, monthly trend, never-sold products
2	HR / Employees	`departments`, `employees`, `projects`, `assignments` (7 / 60 / 10 / 92 rows)	payroll, top earners, manager hierarchy, project hours, compensation with NULLs
Both datasets are synthetic (generated with a fixed random seed by `scripts/generate_data.py`) and contain
deliberate NULLs, customers with no orders, products never sold, an empty department and unassigned employees,
so LEFT / RIGHT joins and NULL handling give meaningful output.
Folder structure
```
├── README.md
├── scripts/            generate_data.py · build_db.py · run_queries.py
├── data/               CSV files for both datasets
├── ecommerce/          schema.sql · ecommerce_queries.sql · ecommerce_output.txt · ecommerce.db · screenshots/ (18)
└── hr/                 schema.sql · hr_queries.sql · hr_output.txt · hr.db · screenshots/ (20)
```
How to run
Option A – DB Browser for SQLite (GUI): open `ecommerce/ecommerce.db` (or `hr/hr.db`) → Execute SQL → paste/open the `*_queries.sql` file → run each query → screenshot.
Option B – command line:
```bash
python scripts/build_db.py            # rebuild both .db files from schema + CSV
sqlite3 ecommerce/ecommerce.db < ecommerce/ecommerce_queries.sql
python scripts/run_queries.py         # re-create all screenshots + output.txt
```
Hints from the task sheet → where they are covered
Hint	Covered in (Ecommerce / HR)
a. SELECT, WHERE, ORDER BY, GROUP BY	Q01–Q03 / Q01–Q03
b. JOINS (INNER, LEFT, RIGHT) (+ self join)	Q04–Q06 / Q04–Q07
c. Subqueries (WHERE, FROM, correlated, IN)	Q08–Q09 / Q08–Q10
d. Aggregates (SUM, AVG, COUNT, MIN, MAX)	Q03, Q07, Q10 / Q03, Q11
e. Views	Q13–Q14 (`v_order_totals`) / Q15–Q16 (`v_dept_summary`)
f. Indexes + `EXPLAIN QUERY PLAN`	Q15–Q18 / Q17–Q20
Bonus: NULL handling, CTE, window function, date functions	Q11–Q12, Q14, Q10 / Q12–Q14
Key results (Ecommerce)
Total delivered revenue ≈ ₹90.5 lakh from 177 paying customers → ARPU ≈ ₹51,113 (≈ ₹45,235 across all 200 customers).
Electronics is the top revenue category; Books has the lowest average line value.
18 customers never ordered and 3 products (all in Sports) were never sold.
Adding an index on `orders(customer_id)` changed the plan from `SCAN orders` to `SEARCH orders USING INDEX`.
Interview questions – short answers
WHERE vs HAVING – `WHERE` filters individual rows before grouping and cannot use aggregates; `HAVING` filters groups after `GROUP BY` and can use `SUM/AVG/COUNT`. (Ecommerce Q02, HR Q02)
Types of joins – `INNER` (only matching rows), `LEFT` (all left rows + matches), `RIGHT` (all right rows + matches), `FULL OUTER` (all rows from both), `CROSS` (every combination), `SELF` (table joined to itself). (Q04–Q06, HR Q07)
Average revenue per user – `SUM(revenue) / COUNT(DISTINCT customer_id)`; decide whether the denominator is paying users or all users. (Ecommerce Q07)
Subqueries – a query nested inside another (in `WHERE`, `FROM` or `SELECT`); correlated subqueries refer to the outer query and run per row. (Ecommerce Q08–Q09, HR Q08–Q10)
Optimising a query – select only needed columns, filter early, index columns used in `WHERE/JOIN/ORDER BY`, avoid functions on indexed columns, avoid `SELECT *`, check `EXPLAIN` plans. (Ecommerce Q15–Q18)
View – a saved `SELECT` that behaves like a virtual table; it simplifies complex queries, reuses logic and can restrict access to columns. (Ecommerce Q13–Q14, HR Q15–Q16)
Handling NULLs – test with `IS NULL / IS NOT NULL` (never `= NULL`), replace with `COALESCE` / `IFNULL`, remember `COUNT(col)` skips NULLs and `x + NULL = NULL`. (Ecommerce Q11–Q12, HR Q12–Q13)
Screenshots
Every query has a screenshot in `ecommerce/screenshots/` and `hr/screenshots/` (file names start with the query number).
