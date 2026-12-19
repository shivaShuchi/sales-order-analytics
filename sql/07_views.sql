 -- VIEWS
 -- create a reusable view for order details
create or replace view order_details_view as
select order_id, name, city, order_date, status, total_amount
from orders o
inner join customers c
on o.customer_id = c.customer_id;

select * 
from order_details_view;

-- retrieve completed orders from the view
select * 
from order_details_view
where status = 'COMPLETED';

-- create a reusable view for product sales
create view product_sales_view as
select product_name, category, sum(quantity) as quantity_sold, sum(quantity * unit_price) as revenue
from products p
inner join order_items oi
on p.product_id = oi.product_id
group by product_name, category;

select * from product_sales_view;

-- create a customer summary including customers without orders
create or replace view customer_order_summary as
select c.customer_id, name, count(o.order_id) as total_orders, coalesce(sum(total_amount),0) as total_revenue
from customers c
left join orders o
on c.customer_id = o.customer_id
group by c.customer_id;

select * from customer_order_summary;

-- create a materialized view for monthly completed-order revenue
create materialized view monthly_revenue_summary as
select extract(year from order_date) as year,
extract(month from order_date) as month,
sum(total_amount) as monthly_revenue
from orders
where status = 'COMPLETED'
group by year, month;

select * from monthly_revenue_summary;

refresh materialized view monthly_revenue_summary;

create materialized view product_sales_summary as
select product_name, category, sum(quantity) as quantity_sold, sum(quantity * unit_price) as revenue
from products p
inner join order_items oi
on p.product_id = oi.product_id
group by product_name, category;

select * from product_sales_summary;
