select *
from employee;
select  *
from department;

-- 1.Display all employees with a unique row number based on their salary in descending order.

select emp_id,emp_name,salary, 
row_number() over( order by salary desc) as rn
from employee;

-- 2.Rank all employees based on salary from highest to lowest. If employees have the same salary, assign the same rank.

select emp_id,emp_name,salary,
rank() over( order by salary desc) as rnk
from employee;

-- 3. DENSE_RANK() – Display employees with their dense salary ranking within the entire company.

select emp_id,emp_name,salary,
dense_rank() over( order by salary ) as rnk
from employee;

-- 4. PARTITION BY – Find the salary ranking of employees separately within each department using DENSE_RANK().
select emp_id,emp_name,department_id, salary,
dense_rank() over(partition by department_id order by salary ) as rnk
from employee;

-- 5. Top 3 Employees – Find the top 3 highest-paid employees from each department.
with top3 as(
select emp_id,emp_name,department_id, salary,
dense_rank() over(partition by department_id order by salary desc ) as rnk
from employee)
select *
from top3
where rnk <=3;

-- 6. Department Average – Display employee name, department ID, salary and average salary of their department using AVG() OVER().
select emp_name,department_id, salary,
avg(salary) over(partition by department_id ) as Avg_salary
from employee;

-- 7. Salary Comparison – Display employees whose salary is greater than their respective department's average salary.
select emp_name, salary
from 
(select *,
avg(salary) over(partition by department_id ) as Avg_salary
from employee) t
where salary > Avg_salary;

-- 8. LAG() – Display each employee's salary along with the previous employee's salary within the same department, ordered by joining date.

select emp_id, emp_name,department_id, joining_date, salary,
lag(salary) over(partition by department_id order by joining_date) as previous_emp_salary
from employee;

-- 9. LEAD() – Display employee name, salary and the next employee's salary within the same department, ordered by salary.

select emp_id, emp_name,department_id,salary,
lead(salary) over(partition by department_id order by salary) as next_emp_salary
from employee;

-- 10. Running Total – Calculate the cumulative salary of employees department-wise, ordered by employee ID.
select  emp_id,emp_name,department_id,salary,
sum(salary) over(partition by department_id order by emp_id) as cumulative_salary
from employee;

-- 2. CTE – Common Table Expression 


-- 1. Create a CTE to display all employees whose salary is greater than ₹60,000.

with emp_salary as 
(select *
from employee
where salary > 60000 )
select emp_id, emp_name, salary
from emp_salary;

-- 2. Create a CTE to calculate the average salary of all employees. Display employees whose salary is greater than the company average.
with company_avg as
(
select avg(salary) as avg_salary
from employee 
)
select *
from employee
where salary > (select avg_salary from company_avg);

-- 3. Create a CTE to find the total number of employees in each department.

with total_no_of_emp as
(
select department_id,count(emp_id) as total_number_of_employee
from employee
group by department_id
)
select *
from total_no_of_emp;

-- 4. Create a CTE to calculate the average salary of each department. Display only departments whose average salary is greater than ₹65,000.
with dept_avg_salary as
(select department_id, avg(salary) as avg_salary
from employee
group by department_id) 
select department_id, avg_salary
from dept_avg_salary 
where avg_salary > 65000;

-- 5. Create a CTE to find employees who joined after 1 January 2022.
with emp_joined as
(select *
from employee
where joining_date > '2022-01-01')
select emp_id, emp_name, joining_date
from emp_joined
order by joining_date asc;

-- 6. Create a CTE to find the highest-paid employee in each department.
with highest_paid_emp as
(
select emp_id,emp_name,department_id, salary,
row_number() over(partition by department_id order by salary desc , emp_id asc) as highest_emp
from employee
)
select *
from highest_paid_emp
where highest_emp = 1;

-- 7. Create a CTE to calculate the number of active and inactive employees in each department.
with active_and_inactive as (
select department_id, employment_status, count(*)  as no_of_customers
from employee
group by department_id, employment_status
)
select *
from active_and_inactive
order by department_id , employment_status;

-- 8. Create a CTE to identify departments having more than 15 employees and an average salary greater than ₹60,000.
with depart as 
(select department_id, count(*) as emp_count , avg(salary) as avg_salary
from employee 
group by department_id
having count(*)  > 15 and avg(salary) > 60000)
select *
from depart;
