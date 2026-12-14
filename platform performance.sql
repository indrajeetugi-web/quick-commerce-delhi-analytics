-- QUICK COMMERCE DELHI (SYNTHETIC DATA) - ANALYSIS QUERIES

-- SETUP: de-duplicated orders view (run once)
CREATE VIEW v_orders AS
SELECT DISTINCT * FROM orders;

-- PLATFORM PERFORMANCE

-- Q1 Which platform is fastest, most reliable and best rated?
select p.platform_name,
	   count(*) as orders,
       round(avg(delivery_time_min),2) as avg_mins,
       round(avg(customer_rating),2) as avg_rating,
       round(avg(order_value),2) as AOV
	from v_orders as o
join platforms as p on o.platform_id = p.platform_id
group by p.platform_name
order by avg_mins;
       
-- Q2 Does delivery slow down in the 6-9 PM rush, and for whom?
select platform_name, period, round(avg(delivery_time_min),1) as avg_mins,
       round(100*avg(is_late),1) as late_pct, count(*) as orders
from (select p.platform_name, o.delivery_time_min, o.is_late,
             case when o.order_hour between 18 and 21 then 'Peak' else 'Off-peak' end as period
      from v_orders o join platforms p on o.platform_id = p.platform_id) t
group by platform_name, period
order by platform_name, period;

-- Q3 Weekday vs weekend: average daily orders and basket value per platform
select p.platform_name,
	   case when is_weekend = 1 then 'Weekend' else 'Weekday' end as dat_type,
	   round(1.0*count(*)/count(distinct o.order_date),2) as avg_orders_per_day,
       round(avg(o.order_value),2) as AOV,
       round(avg(o.delivery_time_min),2) as avg_mins
from v_orders as o join platforms as p on o.platform_id = p.platform_id
group by  p.platform_name, o.is_weekend
order by  p.platform_name, o.is_weekend;

-- Q4 Who is fastest in each zone of Delhi? (rank within zone)
select zone, platform_name, avg_mins,
       rank() over (partition by zone order by avg_mins) as speed_rank
from (select l.zone, p.platform_name, round(avg(o.delivery_time_min),1) as avg_mins
      from v_orders o
      join platforms p on o.platform_id = p.platform_id
      join localities l on o.locality_id = l.locality_id
      group by l.zone, p.platform_name) t
order by zone, speed_rank;

-- Q5 Market share of each platform inside each zone
select zone, platform_name, orders,
       round(100.0*orders/SUM(orders) over (partition by zone),1) as zone_share_pct
from (select l.zone, p.platform_name, count(*) as orders
      from v_orders o
      join platforms p on o.platform_id = p.platform_id
      join localities l on o.locality_id = l.locality_id
      group by l.zone, p.platform_name) t
order by zone, zone_share_pct desc;