-- SECTION 1: EASY (Q1–Q15)
-- Beginner Level
-- 15 Questions
-- Q1. List all users who are on the Pro plan.
select *
from users
where plan = 'pro';
-- Q2. Show the model_name and provider of every LLM-type model, sorted by context_window from largest to smallest.
select model_name, provider ,model_type
from models
where model_type = 'LLM'
order by context_window desc;

-- Q3. How many API requests are there in total?
select count(*) as total
from api_requests;

-- Q4. Find all API requests whose status is 'error'.
select *
from api_requests
where status = 'error';

-- Q5. Show the distinct list of countries our users come from.

select distinct country
from users;

-- Q6. Find models whose cost_per_1k_tokens is between 0.001 and 0.01 (inclusive).

select *
from models
where cost_per_1k_tokens between 0.001 and 0.01;

-- Q7. List datasets that have more than 100,000 rows.
select *
from datasets
where rows_count >= 100000;

-- Q8. Find users whose email address ends with @gmail.com.
select *
from users
where email like '%@gmail.com';

-- 9. Display the 5 slowest API requests (highest latency_ms).
select *
from api_requests
order by latency_ms desc
limit 5;

-- Q10. For each request, show request_id and a computed column total_tokens = prompt_tokens + completion_tokens.
select request_id, prompt_tokens + completion_tokens as total_tokens
from api_requests;

-- Q11. Count the number of users on each plan.
select plan, count(*) as number_of_users
from users
group by plan;

-- Q12. What is the average rating across all feedback? Round the result to 2 decimal places.
select round(avg(rating),2) as avg_rating
from feedback;

-- Q13. List experiments where accuracy is NULL. Why can't you use accuracy = NULL?

select *
from experiments
where accuracy is null;
-- we cannot use accuracy = null because null is unknown value.

-- Q14. Find models released in the year 2024.

select *
from models 
where year(release_date) = '2024';

-- Q15. Find users who signed up in the last 90 days, treating 2025-06-30 as today's date.
select *
from users
where signup_date >= date_sub('2025-06-30',interval 90 day)
and signup_date <= '2025-06-30'