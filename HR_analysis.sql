select * from employees_raw

select * from attendance_monthly_raw

select * from engagement_survey_raw

select * from departments_raw

--Q1. What is the total number of employees, active employees and exited employees?
--Why HR needs this: To understand the company's current workforce strength and employee exits.
select count(distinct employee_id),
	count
	(
		distinct case
			when exit_date is null then employee_id
		end
	) as active_emp,
	count
	(
		distinct case
			when exit_date is not null then employee_id
		end
	) As exit_emp
from employees_raw


--Q2. Which department has the highest and lowest number of employees?
--Why HR needs this: To understand workforce distribution and identify departments that may need additional hiring.
select d.department_name,count(e.department_id) no_of_emp
from departments_raw d
join employees_raw e
on d.department_id=e.department_id
group by d.department_name
order by no_of_emp desc


--Q3. What is the average salary by department and job level?
--Why HR needs this: To understand salary distribution and identify differences in compensation across departments and seniority levels.
select d.department_name,e.job_level,round(avg(e.salary),2) as avg_salary
from departments_raw d
join employees_raw e
on d.department_id=e.department_id
group by d.department_name,e.job_level
order by d.department_name,avg_salary desc


--Q4. Which employees are earning below their department's average salary?
--Why HR needs this: To identify employees whose salaries may need further compensation review.
WITH dept_salary AS (
    SELECT
        department_id,
        AVG(salary::NUMERIC) AS avg_salary
    FROM employees_raw
    GROUP BY department_id
)

SELECT
    e.employee_id,
    e.employee_name,
    d.department_name,
    e.salary,
    ROUND(ds.avg_salary, 2) AS department_avg_salary
FROM employees_raw e
JOIN departments_raw d
    ON e.department_id = d.department_id
JOIN dept_salary ds
    ON e.department_id = ds.department_id
WHERE e.salary::NUMERIC < ds.avg_salary
ORDER BY d.department_name;


--Q5. Which employees have the highest absenteeism?
--Why HR needs this: To identify employees with frequent absences who may need attendance support or further investigation.
select e.employee_name,e.employee_id,sum(a.absent_days) as sum_absent_days
from employees_raw e
join attendance_monthly_raw a
on e.employee_id=a.employee_id
group by e.employee_name,e.employee_id
order by sum_absent_days desc
limit 5

--Q6. Which department has the highest absenteeism rate?
--Why HR needs this: To identify departments experiencing attendance-related problems.
select d.department_name,sum(absent_days) as sum_absent_days,sum(scheduled_days) as sum_scheduled_days,
ROUND(SUM(a.absent_days::NUMERIC) * 100.0 /NULLIF(SUM(a.scheduled_days::NUMERIC), 0),2) AS absenteeism_rate
from employees_raw e
join attendance_monthly_raw a
on e.employee_id=a.employee_id
join departments_raw d
on e.department_id= d.department_id
group by d.department_name
order by absenteeism_rate desc

--Q7. Which month has the highest absenteeism?
--Why HR needs this: To identify months with attendance challenges and plan workforce availability.
select 
extract(month from month) as only_months, sum(absent_days) as sum_absent_days
from attendance_monthly_raw
group by extract(month from month)
order by sum_absent_days desc
limit 2

--Q8. Which employees have frequent late arrivals?
--Why HR needs this: To understand punctuality patterns.
select a.employee_id,e.employee_name,sum(a.late_days) as sum_late_days
from attendance_monthly_raw a
join employees_raw e
on a.employee_id=e.employee_id
group by a.employee_id,e.employee_name
order by sum_late_days desc

--Q9. What is the average job satisfaction and career growth score?
--Why HR needs this: To understand overall employee engagement.
select round(avg(job_satisfaction),2) as avg_job_satisfaction,round(avg(career_growth),2) as avg_career_growth
from engagement_survey_raw

--Q10. Which department has the lowest job satisfaction?
--Why HR needs this: To identify departments where employee engagement initiatives may be needed.
SELECT d.department_name,round(avg(en.job_satisfaction),2) as avg_job_satisfaction
from employees_raw e
join engagement_survey_raw en
on e.employee_id=en.employee_id
join departments_raw d
on d.department_id=e.department_id
group by department_name
order by avg_job_satisfaction asc
limit 1

--Q11. Does overtime affect employee satisfaction?
--Why HR needs this: To investigate whether employees working overtime report different satisfaction levels.
select count(distinct employee_id),round(avg(job_satisfaction),2),overtime
from engagement_survey_raw
group by overtime

--Q12. Which employees have both low job satisfaction and low career growth scores?
--Why HR needs this: To identify employees who may benefit from career development discussions.
select distinct employee_id,job_satisfaction,career_growth
from engagement_survey_raw
where job_satisfaction<=2 and career_growth<=2

--Q13. What is the average tenure of employees who have left?
--Why HR needs this: To understand how long employees typically stayed before leaving.
select round(avg((exit_date-hire_date)/365.25),2)
from employees_raw
where exit_date is not null
and hire_date is not null

--Q14. Compare the average satisfaction of active and exited employees.
--Why HR needs this: To investigate whether employee satisfaction differs between employees who stayed and those who left.
select e.employee_id,en.job_satisfaction,e.exit_date
from employees_raw e
join engagement_survey_raw en
on e.employee_id=en.employee_id
where e.exit_date is not null

--Q15. Find the top 3 highest-paid employees in each department.
--Why HR needs this: To understand salary distribution and compensation among senior or highly paid employees.
with highest_paid as(
	select e.employee_id,d.department_name,e.salary,
	dense_rank()over(partition by d.department_name order by e.salary desc ) as row_num
	from employees_raw e
	join departments_raw d
	on e.department_id=d.department_id
) 
select * from highest_paid
where row_num<=3
