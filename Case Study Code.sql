#Q1. How many customers has Foodie-Fi ever had?

select
    count(distinct customer_id) as total_customer
from
    subscriptions;

#Q2. What is the monthly distribution of trial plan start_date values for our dataset - use the start of the month as the group by value

with trial_subs as (
    select
        month(start_date) as month_number,
        monthname(start_date) as month_name,
        count(distinct customer_id) as customers
    from
        subscriptions
    where
        plan_id = 0
    group by
        month(start_date),
        monthname(start_date)
)

select
    month_name as month,
    customers as total_customers
from
    trial_subs
order by
    month_number;

#Q3. What plan start_date values occur after the year 2020 for our dataset? Show the breakdown by count of events for each plan_name
  
select
    p.plan_id,
    p.plan_name,
    count(s.start_date) as total_events
from
    plans p
    join subscriptions s
        on (p.plan_id = s.plan_id)
where
    year(s.start_date) > 2020
group by
    p.plan_id,
    p.plan_name
order by
    p.plan_id;

#Q4. What is the customer count and percentage of customers who have churned rounded to 1 decimal place?

with churn_rate as (
    select
        count(distinct s.customer_id) as total_customers,
        sum(case when p.plan_name = 'churn' then 1 else 0 end) as churned_customers
    from
        subscriptions s
        join plans p
            on (s.plan_id = p.plan_id)
)

select
    *,
    round(churned_customers / total_customers * 100.0, 1) as churn_rate
from
    churn_rate;
    
#Q5. How many customers have churned straight after their initial free trial - what percentage is this rounded to the nearest whole number?

with customer_journeys as (
    select
        customer_id,
        plan_id,
        row_number() over(partition by customer_id order by start_date) as plan_sequence
    from
        subscriptions
),
churn_stats as (
    select
        count(distinct customer_id) as total_customers,
        count(case when plan_sequence = 2 and plan_id = 4 then 1 end) as direct_churn_customers
    from
        customer_journeys
)
select
    total_customers,
    direct_churn_customers,
    round((direct_churn_customers * 100.0) / total_customers) as churn_percentage
from
    churn_stats;

#Q6. What is the number and percentage of customer plans after their initial free trial?

with ranking as (
    select
        *,
        row_number() over(partition by customer_id order by start_date) as rn
    from
        subscriptions
)

select
    p.plan_name,
    count(r.plan_id) as conversions,
    round(
        count(r.plan_id) / (
            select
                count(distinct customer_id)
            from
                subscriptions
        ) * 100.0,
        1
    ) as conversion_percentage
from
    ranking r
    join plans p
        on r.plan_id = p.plan_id
where
    rn = 2
group by
    p.plan_name;

#Q7. What is the customer count and percentage breakdown of all 5 plan_name values at 2020-12-31?

with ranking as (
    select
        *,
        row_number() over(partition by customer_id order by start_date desc) as rnk
    from
        subscriptions
    where
        start_date <= '2020-12-31'
)

select
    p.plan_name,
    count(r.customer_id) as customer_count,
    round(
        count(r.customer_id) / (
            select
                count(distinct customer_id)
            from
                ranking
        ) * 100.0,
        1
    ) as customer_percentage
from
    ranking r
    join plans p
        on r.plan_id = p.plan_id
where
    rnk = 1
group by
    p.plan_name
order by
    customer_count desc;

#Q8. How many customers have upgraded to an annual plan in 2020?

select
    count(distinct s.customer_id) as customer_with_annual_plan
from
    subscriptions s
    join plans p
        on s.plan_id = p.plan_id
where
    year(s.start_date) = 2020
    and p.plan_name = 'pro annual';
    
#Q9. How many days on average does it take for a customer to an annual plan from the day they join Foodie-Fi?

with trial_date as (
    select
        customer_id,
        start_date as trial_start_date
    from
        subscriptions
    where
        plan_id = 0
),
annual_date as (
    select
        customer_id,
        start_date as annual_start_date
    from
        subscriptions
    where
        plan_id = 3
)

select
    round(avg(datediff(a.annual_start_date, t.trial_start_date)), 0) as avg_days
from
    trial_date t
    join annual_date a
        on t.customer_id = a.customer_id;

#Q10. Can you further breakdown this average value into 30 day periods (i.e. 0-30 days, 31-60 days etc)

with trial_date as (
    select
        customer_id,
        start_date as trial_start_date
    from
        subscriptions
    where
        plan_id = 0
),
annual_date as (
    select
        customer_id,
        start_date as annual_start_date
    from
        subscriptions
    where
        plan_id = 3
),
diff as (
    select
        datediff(a.annual_start_date, t.trial_start_date) as duration,
        floor(datediff(a.annual_start_date, t.trial_start_date) / 30) as bins
    from
        trial_date t
        join annual_date a
            on t.customer_id = a.customer_id
)

select
    concat((bins * 30) + 1, '-', (bins + 1) * 30, ' days') as breakdown,
    count(duration) as customers
from
    diff
group by
    bins
order by
    bins;

#Q11. How many customers downgraded from a pro monthly to a basic monthly plan in 2020?

with next_plan as (
    select
        s.customer_id,
        s.plan_id,
        p.plan_name,
        s.start_date,
        lead(p.plan_name) over(partition by s.customer_id order by s.start_date) as lead_plan
    from
        subscriptions s
        join plans p
            on s.plan_id = p.plan_id
)

select
    count(s.customer_id) as downgraded_customers
from
    next_plan s
where
    s.plan_name = 'pro monthly'
    and s.lead_plan = 'basic monthly';


