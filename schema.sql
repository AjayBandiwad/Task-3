-- HR database schema (SQLite)
PRAGMA foreign_keys = ON;

CREATE TABLE departments (
    dept_id    INTEGER PRIMARY KEY,
    dept_name  TEXT NOT NULL,
    location   TEXT NOT NULL
);

CREATE TABLE employees (
    emp_id      INTEGER PRIMARY KEY,
    emp_name    TEXT NOT NULL,
    dept_id     INTEGER REFERENCES departments(dept_id),   -- NULL = not yet assigned
    manager_id  INTEGER REFERENCES employees(emp_id),
    job_title   TEXT NOT NULL,
    salary      REAL NOT NULL,
    commission  REAL,                                      -- NULL for non-sales staff
    hire_date   TEXT NOT NULL
);

CREATE TABLE projects (
    project_id    INTEGER PRIMARY KEY,
    project_name  TEXT NOT NULL,
    dept_id       INTEGER NOT NULL REFERENCES departments(dept_id)
);

CREATE TABLE assignments (
    assignment_id  INTEGER PRIMARY KEY,
    emp_id         INTEGER NOT NULL REFERENCES employees(emp_id),
    project_id     INTEGER NOT NULL REFERENCES projects(project_id),
    hours_worked   INTEGER NOT NULL
);
