-- SECTION B: DARK STORES AND COVERAGE

-- Q6 [I] How are each platform's dark stores spread across Delhi zones?
SELECT p.platform_name, l.zone, COUNT(*) AS stores,
       ROUND(AVG(d.area_sqft),0) AS avg_sqft
FROM dark_stores as d
JOIN platforms p ON d.platform_id = p.platform_id
JOIN localities l ON d.locality_id = l.locality_id
GROUP BY p.platform_name, l.zone
ORDER BY p.platform_name, stores DESC;

-- Q7 [I] Which platform's stores are most stretched? (orders per store)
WITH s AS (SELECT platform_id, COUNT(*) AS stores FROM dark_stores GROUP BY platform_id),
     o AS (SELECT platform_id, COUNT(*) AS orders FROM v_orders GROUP BY platform_id)
SELECT p.platform_name, s.stores, o.orders,
       ROUND(1.0*o.orders/s.stores,1) AS orders_per_store
FROM s JOIN o ON s.platform_id = o.platform_id
JOIN platforms p ON p.platform_id = s.platform_id
ORDER BY orders_per_store DESC;

-- Q8 Do newer or larger stores deliver faster? (by opening year)
SELECT d.opened_year, COUNT(DISTINCT d.store_id) AS stores, COUNT(*) AS orders,
       ROUND(AVG(o.delivery_time_min),1) AS avg_mins,
       ROUND(100*AVG(o.is_late),1) AS late_pct,
       ROUND(AVG(d.sku_count),0) AS avg_skus
FROM v_orders o JOIN dark_stores d ON o.store_id = d.store_id
GROUP BY d.opened_year
ORDER BY d.opened_year;

-- Q9 Does having a store in the same locality really make delivery faster?
SELECT platform_name, service_type, COUNT(*) AS orders,
       ROUND(AVG(delivery_time_min),1) AS avg_mins,
       ROUND(100*AVG(is_late),1) AS late_pct
FROM (SELECT p.platform_name, o.delivery_time_min, o.is_late,
             CASE WHEN d.locality_id = o.locality_id THEN 'Store in same locality'
                  ELSE 'Served from another locality' END AS service_type
      FROM v_orders o
      JOIN dark_stores d ON o.store_id = d.store_id
      JOIN platforms p ON o.platform_id = p.platform_id) t
GROUP BY platform_name, service_type
ORDER BY platform_name, service_type;

-- Q10 Top 10 busiest dark stores and how they perform
SELECT * FROM (
    SELECT d.store_id, p.platform_name, l.locality, COUNT(*) AS orders,
           ROUND(AVG(o.delivery_time_min),1) AS avg_mins,
           ROUND(100*AVG(o.is_late),1) AS late_pct,
           RANK() OVER (ORDER BY COUNT(*) DESC) AS busy_rank
    FROM v_orders o
    JOIN dark_stores d ON o.store_id = d.store_id
    JOIN platforms p ON d.platform_id = p.platform_id
    JOIN localities l ON d.locality_id = l.locality_id
    GROUP BY d.store_id, p.platform_name, l.locality) t
WHERE busy_rank <= 10
ORDER BY busy_rank;