select 
	c.customer_name,
	o.order_id,
	o.order_date,
	c.city,
	o.sales_channel
from customers c inner join orders o on c.customer_id=o.customer_id where o.order_status='Delivered' order by o.order_date, o. order_id;
select 
	o.order_id,
	o.order_date,
	c.customer_name,
	p.product_name,
	oi.quantity,
	oi.unit_price
from customers c inner join orders o on c.customer_id=o.customer_id inner join order_items oi on o.order_id=oi.order_id inner join products p on oi.product_id=p.product_id where o.order_status='Delivered';
select 
	c.customer_id,
	c.customer_name,
	count(o.order_id) as delivered_order_count
from customers c 
left join orders o 
	on c.customer_id=o.customer_id 
	and o.order_status='Delivered'

group by c.customer_id 
order by delivered_order_count desc,
c.customer_id asc;


select 
	c.customer_name,
	o.order_id,
	round(sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)),2) as order_total
from customers c 
inner join orders o
	on c.customer_id=o.customer_id 
	and o.order_status='Delivered'
inner join order_items oi
	on o.order_id=oi.order_id
group by
	o.order_id, c.customer_name 
order by 
	order_total desc,
	o.order_id asc;
	
	
select 
	p.product_id,
	p.product_name,
	round(sum(oi.unit_price*oi.quantity*(1-discount_pct)),2) as
	total_revenue
from orders o 
inner join order_items oi
	on o.order_id=oi.order_id
	and o.order_status='Delivered'
inner join products p
	on oi.product_id=p.product_id
group by 
	p.product_id, p.product_name
order by 
	total_revenue desc,
	p.product_id asc;
	
select 
	o.sales_channel,
	count(distinct(c.customer_id)) as distinct_customer_count
from orders o 
inner join customers c
	on o.customer_id=c.customer_id
	and o.order_status='Delivered'
group by 
	o.sales_channel
order by 
	distinct_customer_count desc,
	o.sales_channel asc;
	
select
	c.customer_id,
	c.customer_name,
	round(sum(oi.quantity*oi.unit_price*(1-discount_pct)),2) as total_revenue
from customers c
inner join orders o
	on c.customer_id=o.customer_id 
	and o.order_status='Delivered'
inner join order_items oi
	on o.order_id=oi.order_id
group by 
	c.customer_id,c.customer_name
order by
	total_revenue desc,
	c.customer_id asc;
	


select
	ca.category_name,
	sum(oi.quantity) as total_quantity_sold
from orders o 
inner join order_items oi
	on o.order_id=oi.order_id
	and o.order_status='Delivered'
inner join products p
	on oi.product_id=p.product_id
inner join categories ca
	on p.category_id=ca.category_id
group by 
	ca.category_id, ca.category_name
order by 
	total_quantity_sold desc,
	ca.category_name asc;
	
	
with order_total as (	
	select 
		o.order_id,
		o.sales_channel,
		sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)) as order_total
	from orders o
	inner join order_items oi
		on o.order_id=oi.order_id
		and o.order_status='Delivered'
	group by
		o.order_id, o.sales_channel
)
select 
	sales_channel,
	round(avg(order_total),2) as avg_order_total
from order_total
group by 
	sales_channel
order by
	avg_order_total desc,
	sales_channel asc;
	
	
select 
	c.customer_id,
	c.customer_name,
	count(distinct(order_id)) as delivered_order_count
from customers c
inner join orders o
	on c.customer_id=o.customer_id
	and o.order_status='Delivered'
group by
	c.customer_id, c.customer_name
having 
	count(distinct(order_id)) > 1
order by 
	delivered_order_count desc,
	c.customer_id asc;
	
with product_sales as (	
	select 
		ca.category_name,
		p.product_id,
		p.product_name,
		sum(oi.quantity) as total_quantity_sold
	from orders o
	inner join order_items oi
		on o.order_id=oi.order_id
		and o.order_status='Delivered'
	inner join products p
		on oi.product_id=p.product_id
	inner join categories ca
		on p.category_id=ca.category_id
	group by 
		ca.category_id, ca.category_name, p.product_id, p.product_name
),
ranked_products as (
	select 
		category_name,
		product_id,
		product_name,
		total_quantity_sold,
		ROW_NUMBER() over (
			PARTITION by category_name
			order by total_quantity_sold desc, product_id asc
		) as rn
	from product_sales 
)
select 
	category_name,
	product_id,
	product_name,
	total_quantity_sold
from ranked_products
where
	rn=1
order by 
	category_name asc;
	

with first_step as(
	select
		c.customer_id,
		c.customer_name,
		o.order_date as most_recent_delivered_order_date
	from customers c
	inner join orders o
		 on c.customer_id=o.customer_id
		 and o.order_status='Delivered'
	group by 
		c.customer_id, c.customer_name, o.order_id
), 
rank_rows as (
	select
		customer_id,
		customer_name,
		most_recent_delivered_order_date,
		row_number() over (
			partition by customer_id
			order by 
				most_recent_delivered_order_date desc
		) as rn
	from first_step
)
select 
	customer_id,
	customer_name,
	most_recent_delivered_order_date
from rank_rows 
where 
	rn=1
order by 
	most_recent_delivered_order_date desc,
	customer_id asc;


with first_step as (
	select 
		c.customer_id,
		c.customer_name,
		o.sales_channel,
		count(o.order_id) as order_count_per_channel
	from customers c
	inner join orders o 
		on c.customer_id=o.customer_id
		and o.order_status='Delivered'
	group by 
		c.customer_id, c.customer_name, o.sales_channel
),
second_step as (
	select 
		customer_id,
		customer_name,
		count(sales_channel) as distinct_sales_channel_count
	from first_step
	group by
		customer_id, customer_name
)
select 
	customer_id,
	customer_name,
	distinct_sales_channel_count
from second_step
where 
	distinct_sales_channel_count>1
order by
	distinct_sales_channel_count desc,
	customer_id asc;
	


select
	c.customer_id,
	c.customer_name,
	round(avg(oi.discount_pct),2) as avg_discount_pct
from customers c 
inner join orders o 
	on c.customer_id=o.customer_id
	and o.order_status='Delivered'
inner join order_items oi 
	on o.order_id=oi.order_id
group by
	c.customer_id, c.customer_name
order by
	avg_discount_pct desc,
	c.customer_id asc;
	
with first_step as (	
	select 
		o.order_id,
		c.customer_name,
		round(sum(oi.unit_price*oi.quantity*(1-oi.discount_pct)),2) as order_total
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id
		and o.order_status='Delivered'
	inner join order_items oi
		on o.order_id=oi.order_id
	group by 
		o.order_id, c.customer_name
),
second_step as (
	select 
		order_id,
		customer_name,
		order_total, 
		avg(order_total) over() as avg_order_total
	from first_step
)
select 
	order_id,
	customer_name,
	order_total 
from second_step
where order_total > avg_order_total
order by 
	order_total desc,
	order_id asc;
	
with first_step as (	
	select
		o.sales_channel,
		count(distinct(o.order_id)) as delivered_order_count,
		count(
			distinct( 
				case 
					when r.order_item_id is not null 
					then o.order_id 
				end
			)
		) as returned_order_count
	from orders o 
	inner join order_items oi 
		on o.order_id=oi.order_id 
		and o.order_status='Delivered'
	left join returns r 
		on oi.order_item_id=r.order_item_id
	group by 
		o.sales_channel
)
select 
	sales_channel,
	delivered_order_count,
	returned_order_count,
	round((returned_order_count*100.0/delivered_order_count),2) as returned_order_pct
from first_step
order by 
	returned_order_pct desc,
	sales_channel asc;
	
select 
	c.customer_id,
	c.customer_name,
	min(o.order_date) as first_delivered_order_date,
	max(o.order_date) as most_recent_delivered_order_date
	
from customers c 
inner join orders o 
	on c.customer_id=o.customer_id
	and o.order_status='Delivered'
group by 
	c.customer_id, c.customer_name
order by 
	c.customer_id asc;
	
with first_step as (	
	select 
		c.customer_id,
		c.customer_name,
		sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)) as total_revenue 
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id 
		and o.order_status='Delivered'
	inner join order_items oi 
		on o.order_id=oi.order_id 
	group by 
		c.customer_id, c.customer_name
)
select 
	customer_id,
	customer_name,
	round(total_revenue,2) as total_revenue
from first_step
where
	total_revenue = (
		select max(total_revenue) from first_step
	)
order by 
	customer_id asc;
	
WITH first_step AS (
    SELECT
        p.product_id,
        p.product_name,
        SUM(oi.quantity) AS total_qty_sold,
        COALESCE(SUM(r.return_qty), 0) AS total_qty_returned
    FROM products p
    INNER JOIN order_items oi
        ON oi.product_id = p.product_id
    INNER JOIN orders o
        ON oi.order_id = o.order_id
       AND o.order_status = 'Delivered'
    LEFT JOIN returns r
        ON oi.order_item_id = r.order_item_id
    GROUP BY p.product_id, p.product_name
)
	
SELECT
    product_id,
    product_name,
    total_qty_sold,
    total_qty_returned,
    ROUND(total_qty_returned * 100.0 / total_qty_sold, 2) AS return_rate_pct
FROM first_step
ORDER BY return_rate_pct DESC, product_id ASC;
	


select 
	date_trunc('month',o.order_date)::date as order_month,
	round(sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)),2) as monthly_revenue
from orders o 
inner join order_items oi 
	on o.order_id=oi.order_id
	and o.order_status='Delivered'
group by 
	date_trunc('month',o.order_date)
order by 
	order_month asc;
	
	
with first_step as (
	select
		c.customer_id,
		c.customer_name,
		min(o.order_date) as first_delivered_order_date,
		max(o.order_date) as most_recent_delivered_order_date
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id
		and o.order_status='Delivered'
	group by 
		c.customer_id, c.customer_name
)
select
	customer_id,
	customer_name,
	first_delivered_order_date,
	most_recent_delivered_order_date,
	(most_recent_delivered_order_date-first_delivered_order_date) as days_between_first_and_last_order
from first_step 
order by 
	days_between_first_and_last_order desc,
	customer_id asc;
	
	
with first_step as (
	select
		o.order_id,
		c.customer_name,
		sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)) as 
		order_total 
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id 
		and o.order_status='Delivered'
	inner join order_items oi
		on o.order_id=oi.order_id
	group by 
		o.order_id, c.customer_name	
),
second_step as (
	select 
		order_id,
		customer_name,
		order_total,
		dense_rank() over (
			
			order by order_total desc
		) as rn 
	from first_step
)
select 
	order_id,
	customer_name,
	round(order_total,2) as order_total
from second_step 
where rn=2
order by 
	order_id asc;
		
	
with first_step as (
	select 
		c.customer_id,
		c.customer_name,
		o.sales_channel,
		sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)) as total_revenue
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id 
		and o.order_status='Delivered'
	inner join order_items oi 
		on o.order_id=oi.order_id 
	group by 
		o.sales_channel, c.customer_id, c.customer_name
),
second_step as (
	select 
		customer_id,
		customer_name, 
		sales_channel,
		total_revenue,
		dense_rank() over (
			partition by sales_channel
			order by total_revenue desc
		) as rn 
	from first_step 
)
select 
	customer_id,
	customer_name, 
	sales_channel,
	round(total_revenue,2) as total_revenue
from second_step
where 
	rn=1
order by 
	sales_channel asc,
	customer_id asc;
	
	
	
select 
	c.customer_id,
	c.customer_name,
	round(avg(o.order_date-c.signup_date),2) as avg_days_from_signup_to_order
from customers c 
inner join orders o 
	on c.customer_id=o.customer_id 
	and o.order_status='Delivered'
group by 
	c.customer_id, c.customer_name
order by 
	avg_days_from_signup_to_order desc,
	c.customer_id asc;



select 
	c.customer_id,
	c.customer_name,
	count(distinct(p.category_id)) as distinct_category_count
from customers c 
inner join orders o 
	on c.customer_id=o.customer_id
	and o.order_status='Delivered'
inner join order_items oi 
	on o.order_id=oi.order_id 
inner join products p 
	on oi.product_id=p.product_id 
group by 
	c.customer_id, c.customer_name
having 
	count(distinct(p.category_id)) > 1
order by 
	distinct_category_count desc,
	c.customer_id asc;
	
with first_step as (	
	select 
		ca.category_id,
		ca.category_name,
		sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)) as total_revenue 
	from categories ca 
	left join products p 
		on ca.category_id=p.category_id 
	inner join order_items oi 
		on oi.product_id=p.product_id 
	inner join orders o 
		on oi.order_id=o.order_id 
		and o.order_status='Delivered'
	group by 
		ca.category_id, ca.category_name 
),
second_step as (
	select 
		category_id,
		category_name,
		total_revenue,
		total_revenue*100.0/(select sum(total_revenue) from first_step) as revenue_share_pct
	from first_step 
)
select 
	
	category_name,
	round(total_revenue,2) as total_revenue,
	round(revenue_share_pct,2) as revenue_share_pct
from second_step 
order by 
	revenue_share_pct desc,
	category_name asc;
	
	
with first_step as (	
	select 
		c.customer_id,
		c.customer_name,
		count(distinct o.order_id) as delivered_order_count,
		sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)) as total_revenue 
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id 
		and o.order_status='Delivered'
	inner join order_items oi 
		on o.order_id=oi.order_id 
	group by 
		c.customer_id, c. customer_name 
)
select 
	customer_id,
	customer_name,
	delivered_order_count,
	round(total_revenue,2) as total_revenue
from first_step 
order by 
	total_revenue desc,
	customer_id asc;
	
	
with first_step as (
	select 
		c.customer_id,
		c.customer_name,
		o.order_id,
		o.order_date,
		row_number() over (
			partition by c.customer_id
			order by o.order_date desc, o.order_id asc
		) as rn 
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id 
		and o.order_status='Delivered'
	
)
select 
	customer_id,
	customer_name,
	order_id,
	order_date 
from first_step 
where 
	rn=1
order by 
	customer_id asc;
	
	
with first_step as (	
select 
	o.sales_channel,
	o.order_id,
	sum(oi.quantity) as total_quantity_per_order
from orders o 
inner join order_items oi 
	on o.order_id=oi.order_id 
	and o.order_status='Delivered'
group by 	
	o.sales_channel,
	o.order_id
)
select 
	sales_channel,
	round(avg(total_quantity_per_order),2) as avg_items_per_order
from first_step 
group by 
	sales_channel
order by 
	avg_items_per_order desc,
	sales_channel asc; --total then average
	
	
with first_step as (
	select 
		c.customer_id,
		c.customer_name,
		sum(oi.quantity*oi.unit_price*(1-oi.discount_pct)) as total_revenue 
	from customers c 
	inner join orders o 
		on c.customer_id=o.customer_id
		and o.order_status='Delivered'
	inner join order_items oi 
		on o.order_id=oi.order_id 
	group by 
		c.customer_id, c.customer_name 
),
second_step as (
	select 
		customer_id,
		customer_name,
		total_revenue,
		avg(total_revenue) over() as overall_avg_revenue
	from first_step 
) 
select 
	customer_id,
	customer_name,
	total_revenue
from second_step
where 
	total_revenue>overall_avg_revenue
order by 
	total_revenue desc,
	customer_id asc;