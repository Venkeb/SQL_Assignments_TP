-- HARD   Q36–Q50 · 15 questions
-- Q36.  Rank employees by salary within each department. Equal salaries must share rank with no gaps.
select employee_id, employee_name, salary, 
dense_rank() over(partition by department_id order by salary) as rnk
from employees;

-- Q37.  For every customer, show each order and a running total of order values ordered by order_date.
with cte1 as
(select  o.customer_id as customer_id,o.order_id as order_id, o.order_date as order_date, sum(oi.quantity * oi.unit_price) as order_value
from order_items as oi
join orders as o
on o.order_id = oi.order_id
group by order_id,customer_id,order_date)
select *, 
sum(order_value) over(partition by customer_id order by order_date ) as running_total 
from cte1;

-- Q39.  Find the top 3 highest-revenue products in each category.
select *
from
(select product_id,product_name,category, price,
row_number() over(partition by category order by price desc) as rn
from products) t
where rn <= 3;

-- Q40.  For each customer, calculate the number of days between consecutive orders.
with cte1 as
(select customer_id,order_id, order_date, 
lag(order_date) over(partition by customer_id order by order_date ) as previous_date
from orders)
select *,
datediff(order_date, previous_date) as days
from cte1;

-- Q41.  For each employee, show the salary difference from the previous employee in salary order within the department.
select employee_id, employee_name,department_id, salary , 
lag(salary) over(partition by department_id order by salary) as previous_salary, 
salary -lag(salary) over(partition by department_id order by salary)  as difference
from employees;

-- Q42.  Calculate a 3-order moving average of order value for each customer.
with cte1 as
(select o.customer_id as customer_id,o.order_date as order_date, sum(oi.quantity * oi.unit_price) as order_value
from orders as o
join order_items as oi
on o.order_id = oi.order_id
group by customer_id, order_date)
select *,
avg(order_value) over(partition by customer_id order by order_date rows between 2 preceding and current row)  as moving_avg
from cte1;

-- Q45.  Using multiple CTEs, calculate monthly revenue and month-over-month percentage change.
with cte1 as
(select o.order_date as order_date, sum(oi.quantity * oi.unit_price) as revenue
from orders as o
join order_items as oi
on oi.order_id = o.order_id
group by o.order_date),
cte2 as
(select *, lag(revenue) over(order by order_date) as prevoius_revenue
from cte1)
select *, round((revenue - prevoius_revenue) / (prevoius_revenue) * 100,2) as M_O_M_Percent
from cte2;

-- Q46.  Find the most recent order for each customer and return only that order.
select *
from
(select customer_id,order_id, order_date,
row_number() over(partition by customer_id order by order_date desc) as rn
from orders) t
where rn =1;
