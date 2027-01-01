CREATE TABLE employees_raw (
    employee_id TEXT,
    employee_name TEXT,
    department_id TEXT,
    gender TEXT,
    job_level TEXT,
    hire_date TEXT,
    exit_date TEXT,
    salary TEXT,
    work_location TEXT
)
select * from employees_raw



CREATE TABLE attendance_monthly_raw(
	employee_id TEXT,
    month TEXT,
    scheduled_days TEXT,
    absent_days TEXT,
    late_days TEXT
)
SELECT * FROM attendance_monthly_raw


CREATE TABLE engagement_survey_raw (
    survey_id TEXT,
    employee_id TEXT,
    survey_date TEXT,
    job_satisfaction TEXT,
    career_growth_score TEXT,
    overtime TEXT
);
SELECT * FROM engagement_survey_raw


CREATE TABLE departments_raw (
    department_id TEXT,
    department_name TEXT,
    business_unit TEXT
);
SELECT * FROM departments_raw