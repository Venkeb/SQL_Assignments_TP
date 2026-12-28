show tables;
-- EASY   Q1–Q15 · 15 questions

-- Q1.  List all customers from Chennai.

select *
from customers
where city = 'chennai';

-- Q2.  Display active products with product name, category and price, sorted by price descending.
select product_name, category, price
from products
where is_active =1
order by price desc;

-- Q3.  Count the total number of orders.

select count(*) as total_num_of_orders
from orders;

-- Q4.  Find all orders whose status is 'Cancelled'.
select *
from orders
where status = 'cancelled';

-- Q5.  Display the distinct cities of customers.
select distinct city
from customers;

-- Q6.  Find products priced between 500 and 5,000 inclusive.
select*
from products
where price between 500 and 5000 ;

-- Q7.  List customers who have not provided an email address.
select *
from customers
where email is null;

-- Q8.  Find customers whose names start with 'A'.
select *
from customers
where customer_name like 'a%';

-- Q9.  Display the 10 most recent orders.

select *
from orders
order by order_date desc
limit 10;

-- Q10.  Show each order_id and its calculated line value (quantity × unit_price) for every order item.
select o.order_id, (oi.quantity * oi.unit_price) as line_value
from orders as o
join order_items as oi
on o.order_id = oi.order_id;

-- Q11.  Count customers in each city.

select city, count(*) as total_customers
from customers
group by city;

-- Q12.  Show the average product price for each category, rounded to 2 decimals.

select category, round(avg(price),2) as avg_product_price
from products
group by category;

-- Q13.  List employees whose manager_id is NULL.

select *
from employees
where manager_id is null;

-- Q14.  Find orders placed during 2025.

select *
from orders
where year(order_date) = '2025';

-- Q15.  Display each order with the customer's name and order date.

select c.customer_name , o.order_date
from customers as c
inner join orders as o
on c.customer_id = o.customer_id;

