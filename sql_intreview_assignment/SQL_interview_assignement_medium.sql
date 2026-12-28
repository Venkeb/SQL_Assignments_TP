-- MEDIUM   Q16–Q35 · 20 questions

-- Q16.  Show customer name, order_id and order_date. Include customers who have never placed an order.

select c.customer_name, o.order_id, o.order_date
from customers as c
left join orders as o
on c.customer_id = o.customer_id
where o.order_id is null;

-- Q17.  For each order item, display customer name, product name, quantity and unit_price.
select c.customer_name, p.product_name, oi.quantity , oi.unit_price
from order_items as oi
join products as p
on p.product_id = oi.product_id
join orders as o
on oi.order_id = o.order_id
join customers as c
on o.customer_id = c.customer_id;

-- Q18.  Find customers who have placed more than 3 orders.

select c.customer_id, c.customer_name, count(o.order_id) as total_orders
from customers as c
join orders as o
on c.customer_id = o.customer_id
group by c.customer_id 
having count(o.order_id) > 3;

-- Q19.  Find products that have never been ordered.
select p.product_name
from products as p
left join order_items as o
on p.product_id = o.product_id
where o.order_id is null;

-- Q20.  Show total amount spent by each customer, highest spending first.

select c.customer_id, sum(oi.quantity * oi.unit_price) as total_amount
from customers as c
join orders as o
on c.customer_id = o.customer_id
join order_items as oi
on oi.order_id = o.order_id
group by c.customer_id
order by total_amount desc;

-- Q21.  Find employees who earn more than the average salary of all employees.

select employee_id, employee_name, salary
from employees
where salary > (select avg(salary) from employees);

-- Q22.  Find the second-highest product price without using LIMIT or OFFSET.
select max(price) as second_highest
from products 
where price  < (select max(price)
from products );
-- Q23.  List customers who have placed at least one order using EXISTS.
select c.customer_id, c.customer_name
from customers as c
where exists (
select *
from orders as o
where c.customer_id= o.customer_id
);

-- Q24.  Find orders whose total value is greater than the average order value.
select order_id, sum(quantity * unit_price) as total_value
from order_items
group by order_id
having sum(quantity * unit_price) > (select avg(quantity * unit_price)
from order_items);

-- Q25.  For each category, find the product(s) with the highest price.
select p.product_id, p.product_name, p.category, p.price
from products as p
where p.price = (select max(pc.price)
from products as pc
where pc.category =p.category);

-- Q26.  Show monthly sales totals in YYYY-MM format.
select date_format(o.order_date, '%Y-%M') as monthly , sum(oi.quantity * oi.unit_price) as total_sales
from orders as o
join order_items as oi
on o.order_id = oi.order_id
group by monthly;

-- Q27.  Find customers who ordered products from the Electronics category.

select distinct c.customer_id,  c.customer_name
from customers as c, orders as o, order_items as oi, products as p
where c.customer_id= o.customer_id and  o.order_id = oi.order_id and oi.product_id = p.product_id
and p.category = 'Electronics';

-- Q28.  Display each employee with their manager's name.
select e.employee_name as employee_name , m.employee_name as manager_name
from employees as e
left join employees as m
on e.manager_id =m.employee_id;

-- Q30.  Find customers whose total spending is higher than average customer spending.
with total_spend as
(select c.customer_id,c.customer_name, sum(oi.quantity * oi.unit_price) as total_spending
from customers as c
join orders as o
on c.customer_id = o.customer_id
join order_items as oi
on oi.order_id = o.order_id
group by c.customer_id )
select *
from total_spend
where total_spending > (select avg(total_spending)
from total_spend);

-- Q31.  Calculate each order's total value and return only orders above 10,000.

select order_id, sum(quantity * unit_price) as total_value
from order_items
group by order_id
having sum(quantity * unit_price) > 10000;

-- Q32.  Find the latest order date for each customer, including customers with no orders.

select c.customer_id , c.customer_name, max(o.order_date) as latest_order_date
from orders as o
left join customers as c
on o.customer_id = c.customer_id
group by c.customer_id, c.customer_name;

-- Q33.  Find products priced above the average price of their own category.
select *
from products as p
where price > (select avg(price)
from products as pc
where p.category = pc.category);

-- Q34.  Show every department and its employee count, including departments with zero employees.

select d.department_name , count(e.employee_id) as emp_count
from employees as e
left join departments as d
on e.department_id = d.department_id
group by d.department_name;

-- Q35.  Find customers who have ordered from at least 3 different product categories.

select c.customer_id, c.customer_name,count( distinct  p.category)
from customers as c
join orders as o
on c.customer_id = o.customer_id
join order_items as oi
on oi.order_id = o.order_id
join products as p
on p.product_id = oi.product_id
group by c.customer_id, c.customer_name
having  count( distinct  p.category) =3;


