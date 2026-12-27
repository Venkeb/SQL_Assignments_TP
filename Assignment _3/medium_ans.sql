-- SECTION 2: MEDIUM (Q16–Q35)

-- Q16. For each model, show model_name, the number of API requests, and the average latency_ms.

select m.model_name, count(a.request_id) as total_request , avg(a.latency_ms)
from models as m
join api_requests as a
on m.model_id = a.model_id
group by m.model_name;

-- Q17. Find users who have never made an API request. Solve this problem in two ways:
-- left join
select u.user_id,u.name, u.plan,u.country, ap.request_id
from users as u
left join api_requests as ap
on u.user_id = ap.user_id
where ap.request_id is null;
-- not exists
select *
from users as us
where not exists
(select *
from api_requests as api
where api.user_id = us.user_id);

-- Q18. Show the total tokens (prompt + completion) used by each user. Return only users who used more than 5,000 tokens.
select user_id, sum(prompt_tokens + completion_tokens) as total_tokens
from api_requests
group by user_id
having sum(prompt_tokens + completion_tokens) > 5000;

-- Q19. Calculate the error rate (%) for each model, where:
select model_id, round(sum(case when status like 'erro%' then 1 else 0 end )
/ count(*) * 100,2)as error_rate_perc
from api_requests 
group by model_id;

-- Q20. Calculate the total spend per user using the following formula:
with cost_request as 
(
select user_id, ((api.prompt_tokens + api.completion_tokens)/ 1000) * m.cost_per_1k_tokens as cost_of_request
from api_requests as api
join models m
on api.model_id = m.model_id
)
select user_id, sum(cost_of_request) as total_spend
from cost_request
group by user_id
order by total_spend desc;

-- Q21. For each provider, show the number of models and the average context_window.

select  provider , count(*) as number_of_models, avg(context_window) as avg
from models
group by provider;

-- Q22. List every experiment with the user's name, model_name, and dataset name.

select e.experiment_id, u.name, m.model_name, d.dataset_id
from experiments as e, users as u , models as m , datasets as d
where e.user_id = u.user_id and e.model_id = m.model_id 
and e.dataset_id = d.dataset_id;

-- Q23. Which model has the highest average feedback rating?

select m.model_name, avg(f.rating) as avg_rating
from feedback as f
join api_requests as api
on f.request_id = api.request_id
join models as m
on api.model_id = m.model_id
group by m.model_name
order by avg_rating desc;

-- Q24. Show the number of API requests per month in YYYY-MM format.

select  date_format(request_ts, '%Y-%m') as req_month , count(*) as api_request
from api_requests
group by date_format(request_ts, '%Y-%m') ;

-- Q25. Find users who have used 2 or more distinct models through the API.

select user_id, count(distinct model_id)  as models
from api_requests
group by user_id
having count(distinct model_id) >= 2;

-- Q26. Find datasets that have never been used in any experiment

select *
from datasets as d
left join experiments as e
on d.dataset_id = e.dataset_id
where e.experiment_id is null;

-- Q27. Categorize each API request based on its latency:
-- •	Fast: Less than 500 ms
-- •	Moderate: 500–1500 ms
-- •	Slow: Greater than 1500 ms
-- Count the number of requests in each category.

select request_id, 
case when latency_ms < 500 then 'Fast'
	 when latency_ms between 500 and 1500 then 'Moderate'
     else 'slow'
end as category     
from api_requests
group by request_id ;

-- Q28. Find the second-highest f1_score among completed experiments without using LIMIT or OFFSET.
select *
from 
(select experiment_id, f1_score ,
row_number() over( order by  f1_score desc) as rn
from experiments) t
where rn = 2;
-- Q29. For each country, show the number of users and the number of API requests. Countries with zero requests must also appear.


select u.country, count(u.user_id )as num_of_users, count(api.request_id) as num_ofrequests
from users as u
left join api_requests as api
on u.user_id = api.user_id
group by u.country;

-- Q30. Find 'bad responses': requests with a feedback rating of 2 or below.
-- Display:
-- •	model_name
-- •	prompt_tokens
-- •	latency_ms
-- •	comment

select m.model_name, api.prompt_tokens, api.latency_ms, f.comment
from feedback as f
join api_requests as api
on f.request_id = api.request_id
join models as m
on api.model_id = m.model_id
where f.rating <= 2;

-- Q31. Find users whose total spend is higher than the average spend per user.
with spend as
(
select api.user_id,  sum(((api.prompt_tokens + api.completion_tokens)/ 1000) * m.cost_per_1k_tokens )as total_spend
from api_requests as api
join models as m
on api.model_id = m.model_id
group by api.user_id
)
select *
from spend
where total_spend > ( select avg(total_spend) from spend);

-- Q32. Perform a data quality check by finding email addresses that appear more than once in the users table. Display the email address and the number of occurrences.
select user_id, email, count(*) as num_of_occurs
from users
group by user_id, email 
having count(*) > 1;

-- Q33. For each user who made API requests, show their most recent request time and the number of days since that request.
-- Assume today is 2025-06-30.
select user_id, date(max(request_ts)) as most_recent_request, 
datediff('2025-06-30',max(request_ts)) as num_of_days
from api_requests
group by user_id;

-- Q34. Calculate what percentage of all API requests came from each plan type (Free, Pro, Enterprise).
select u.plan, round(count(api.request_id) * 100/ (select count(*) from api_requests),2) as percetage
from users as u
join api_requests as api
on u.user_id = api.user_id 
group by u.plan;



