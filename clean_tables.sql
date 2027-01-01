-- Employee table
select * from employees_raw
--Cleaning Employee Table
--1. Remove Duplicate
with remove_duplicate as(
	select ctid,employee_id,employee_name,
	row_number()over(partition by employee_name order by employee_id) as row_num
	from employees_raw
)

delete from employees_raw
where ctid in(
	select ctid
	from remove_duplicate
	where row_num>1
)

--2. Missing values
select 
	count(*),
	count(*)-count(employee_id) as missing_employee_id,
	count(*)-count(employee_name) as missing_employee_name
from employees_raw

--3. Incorrect employee_id
--Check null
select employee_id
from employees_raw
where employee_id is null

--4. Check duplicates
select employee_id,count(*)
from employees_raw
group by employee_id
having count(*)>1

--5. Remove space
update employees_raw
set
	employee_id=trim(employee_id),
	employee_name=trim(employee_name),
	department_id=trim(department_id),
	gender=trim(gender),
	job_level=trim(job_level),
	work_location=trim(work_location)

--6. Capticalized
update employees_raw
set
	employee_name=initcap(employee_name),
	gender=initcap(gender),
	job_level=initcap(job_level),
	work_location=initcap(work_location)

-- Date column
SELECT *
FROM employees_raw
WHERE hire_date !~ '^\d{4}-\d{2}-\d{2}$';

update employees_raw
set hire_date=Null
where hire_date='not-a-date'

alter table employees_raw
alter column hire_date type date
USING hire_date::date

alter table employees_raw
alter column exit_date type date
using exit_date::date

SELECT *
FROM employees_raw
WHERE salary !~ '^[0-9]+$';

update employees_raw
set salary=Null
where salary='not disclosed'

update employees_raw
set salary=5200
where salary='-5200'

update employees_raw
set salary=REPLACE(REPLACE(TRIM(salary), '$', ''),',', '')
where employee_id='E0013'

alter table employees_raw
alter column salary type numeric(12,2)
USING NULLIF(TRIM(salary), '')::NUMERIC(12,2);







-- 										ATTENDANCE TABLE
select * from attendance_monthly_raw
--Cleaning Attendance Table
--1. Trim
update attendance_monthly_raw
set
	employee_id=trim(employee_id)

--2. Update twenty
UPDATE attendance_monthly_raw
SET absent_days = '20'
WHERE LOWER(TRIM(absent_days)) = 'twenty';

--3. Is Null
select 
count(*)filter(where employee_id is null) as null_emp_id,
count(*)filter(where month is null) as null_month,
count(*)filter(where scheduled_days is null) as null_scheduled_days,
count(*)filter(where absent_days is null) as null_absent_days,
count(*)filter(where late_days is null) as null_late_days
from attendance_monthly_raw;

--4. Absent days greater  then scheduled days
SELECT *
FROM attendance_monthly_raw
WHERE absent_days > scheduled_days;

--5. Late days should not be -1
select  *
from attendance_monthly_raw
where late_days='-1'

--6. Upate late_days
update attendance_monthly_raw
set late_days=1
where late_days=-1

--7. Alter datatype all columns
alter table attendance_monthly_raw
alter column late_days type integer
USING late_days::integer

alter table attendance_monthly_raw
alter column absent_days type integer
using absent_days::integer

alter table attendance_monthly_raw
alter column scheduled_days type integer
using scheduled_days::integer

SELECT *
FROM attendance_monthly_raw
WHERE month !~ '^[0-9]{4}-(0[1-9]|1[0-2])$';

update attendance_monthly_raw
set month='2025-01'
where month='2024-13'

ALTER TABLE attendance_monthly_raw
ALTER COLUMN month TYPE DATE
USING (month || '-01')::DATE;









-- 											SURVEY TABLE
select * from engagement_survey_raw

--1. Count repeating survey_id
select survey_id,employee_id,count(*)
from engagement_survey_raw
group by survey_id,employee_id
having count(*)>1

select* 
from engagement_survey_raw
where employee_id='E0001'

--2. Remove duplicate
with survey_dup as(
	select ctid,survey_id,
	row_number()over(partition by survey_id order by employee_id) as row_num
	from engagement_survey_raw
)

delete from engagement_survey_raw
where ctid in(
	select ctid from survey_dup
	where row_num>1
)
--ctid is a PostgreSQL system column that identifies the physical location of a row.
--Why use it?
--Because survey_id is repeated, so it cannot uniquely identify the particular row you want to delete.
--ctid allows you to target the exact duplicate row.

--3. Change datatypes
alter table engagement_survey_raw
alter column survey_date type date
USING survey_date::date

alter table engagement_survey_raw
alter column job_satisfaction type integer
USING job_satisfaction::integer

alter table engagement_survey_raw
rename column career_growth_score to career_growth

alter table engagement_survey_raw
alter column career_growth type integer
USING career_growth::integer






--Department
select * from departments_raw
update departments_raw
set 
	department_id=trim(department_id),
	department_name=trim(department_name),
	business_unit=trim(business_unit)