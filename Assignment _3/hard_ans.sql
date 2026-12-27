-- Q36. Rank models by the total number of tokens processed within each provider.
-- Requirements:
-- •	Models belonging to the same provider should be ranked together.
-- •	Models with equal total tokens should receive the same rank.
-- •	Ranking should have no gaps.
with tokens as
(select model_id, prompt_tokens + completion_tokens as total_tokens
from api_requests)
select *, dense_rank() over(partition by model_id order by total_tokens desc) as rnk
from tokens;

-- Q37. For each user, display every API request along with a running total of tokens, ordered by request_ts.
with cte1 as
(select user_id, request_ts, prompt_tokens + completion_tokens as total_tokens
from api_requests )
select user_id, date(request_ts) , total_tokens,
sum(total_tokens) over(partition by user_id order by request_ts ) as running_total
from cte1;

-- Q38. For each request, calculate the average latency of the current request and the previous two requests of the same model.
-- This should be a 3-request moving average.
select model_id,request_ts ,latency_ms, avg(latency_ms) over(partition by model_id rows between 2 preceding and current row) as avg_latency
from api_requests;

-- Q39. Find the first model each user ever called through the API.
select *
from
(select user_id,model_id, row_number()  over(partition by user_id order by request_ts) as rn
from api_requests) t
where rn = 1;

-- Q40. For each user:
-- 1.	Calculate the gap in days between consecutive API requests.
-- 2.	Calculate the average gap in days for each user.
with cte1 as
(
select user_id, date(request_ts) as request_date , lag(date(request_ts)) over(partition by user_id  order by request_ts)  as previous_dates
from api_requests
),
gap_days as
(
select *, datediff(request_date, previous_dates) as days
from cte1
)
select user_id, request_date, round(avg(days) over(partition by user_id ),2) as avg_gap_days
from gap_days;

-- Q41. Find the top 2 experiments based on f1_score in each dataset domain.
with cte1 as
(
select  experiment_id,dataset_id,f1_score, dense_rank() over(partition by dataset_id order by f1_score desc) as rnk
from experiments
)
select *
from cte1
where rnk <=2;
-- Q42. Retention Analysis: Find users who made at least one API request in two consecutive months.
with monthly_request as
(select distinct user_id, date_format(date(request_ts),'%Y-%m-01') as request_month
from api_requests),
previous_data as
(select *, lag(request_month) over(partition by user_id order by request_month) as previous_month
from monthly_request),
consecutive_months as
(
select *, timestampdiff(month,previous_month,request_month) as consec_months
from previous_data
 )
select distinct user_id
from consecutive_months
where consec_months = 1;

-- Q43. Anomaly Detection: Identify API requests whose latency is more than twice the average latency of that model.
-- Display:
-- •	model_name
-- •	latency_ms
-- •	Average latency of the model
select m.model_name, api.latency_ms,
(select avg(api1.latency_ms)
from api_requests as api1
where api1.model_id = api.model_id) as avg_latency_model
from api_requests as api
join models as m
on api.model_id = m.model_id
where api.latency_ms >
2 * (select avg(api1.latency_ms)
from api_requests as api1
where api1.model_id = api.model_id);

-- Q44. Month-over-Month Growth: Display the total tokens processed per month and calculate the percentage change compared with the previous month.
with cte1 as
(select date_format(request_ts,'%Y-%m') as Month_over_month, sum(prompt_tokens + completion_tokens)  as total_tokens
from api_requests
group by Month_over_month),
cte2 as
(select *, lag(total_tokens)  over( order by Month_over_month) as previous_month_tokens
from cte1 )
select *, round((total_tokens - previous_month_tokens) / (previous_month_tokens )  * 100,2) as percent_change
from cte2;

-- Q45. Pivot the API request data for each user.
-- Display the following as separate columns:
-- •	Success request count
-- •	Error request count
-- •	Timeout request count
select user_id,
count(case when status like 'succ%' then 1 else 0 end) as success_request_count,
count(case when status like 'err%' then 1 else 0 end) as error_request_count,
count(case when status like 'ti%' then 1 else 0 end) as timeout_request_count
from api_requests
group by user_id


