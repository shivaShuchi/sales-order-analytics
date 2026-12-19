 -- SUBQUERY
-- Find orders above the average order value
select order_id, total_amount
from orders
where total_amount >
(
select avg(total_amount)
from orders
);

-- Find customers who have placed at least one order
select name 
from customers
where customer_id in 
(
select customer_id 
from orders
);

-- Find products priced above the average product price
select product_name, price
from products
where price >
(
select avg(price) 
from products
);


-- CTE
-- Calculate total revenue for each customer
with customer_revenue as 
(
select c.customer_id, name, sum(total_amount) as total_revenue
from customers c
inner join orders o
on c.customer_id = o.customer_id
group by c.customer_id, name
)
select *
from customer_revenue;

-- Find customers with total revenue above 50000
select *
from customer_revenue
where total_revenue > 50000;

-- Calculate completed-order revenue for each month
with monthly_revenue as
(
select extract(year from order_date) as year,
extract(month from order_date) as month,
sum(total_amount) as revenue
from orders
where status = 'COMPLETED'
group by year, month
order by year, month
)
select * 
from monthly_revenue;


-- CASE EXPRESSION
-- Categorize orders based on order value
select 
    order_id,
    total_amount,
    case
        when total_amount >= 50000 then 'high value'
        when total_amount >= 20000 then 'medium value'
        else 'low value'
    end as order_category
from orders;


-- WINDOW FUNCTION
-- Rank customers based on revenue
select 
    c.name,
    sum(o.total_amount) as revenue,
    rank() over (order by sum(o.total_amount) desc) as revenue_rank
from customers c
inner join orders o
on c.customer_id = o.customer_id
group by c.name;


-- RUNNING TOTAL
-- Calculate cumulative revenue
select 
    order_date,
    total_amount,
    sum(total_amount) over (order by order_date) as running_revenue
from orders
order by order_date;


-- MONTH-OVER-MONTH ANALYSIS
-- Compare revenue with the previous month
with monthly_revenue as (
    select
        extract(month from order_date) as month,
        sum(total_amount) as revenue
    from orders
    group by extract(month from order_date)
)
select
    month,
    revenue,
    lag(revenue) over (order by month) as previous_month_revenue
from monthly_revenue
order by month;
