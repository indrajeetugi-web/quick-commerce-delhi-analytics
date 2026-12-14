-- Q11 Which platform most often has the item in stock?
SELECT pr.category, pl.platform_name,
       ROUND(100*AVG(ps.is_available),1) AS availability_pct
FROM price_snapshots AS ps
JOIN platforms pl ON ps.platform_id = pl.platform_id
JOIN products pr ON ps.product_id = pr.product_id
GROUP BY pr.category, pl.platform_name
ORDER BY pr.category, availability_pct DESC;

-- Q12 Discount strategy: how often and how deep does each platform discount?
SELECT pl.platform_name, pr.category,
       ROUND(100.0*SUM(CASE WHEN ps.discount_pct > 0 THEN 1 ELSE 0 END)/COUNT(*),1) AS pct_listings_discounted,
       ROUND(AVG(ps.discount_pct),1) AS avg_discount_pct
FROM price_snapshots AS ps
JOIN platforms pl ON ps.platform_id = pl.platform_id
JOIN products pr ON ps.product_id = pr.product_id
WHERE ps.is_available = 1
GROUP BY pl.platform_name, pr.category
ORDER BY pl.platform_name, avg_discount_pct DESC;

-- Q13 [I] Hourly demand profile with cumulative share of the day
SELECT order_hour, COUNT(*) AS orders,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),1) AS pct_of_total,
       ROUND(100.0*SUM(COUNT(*)) OVER (ORDER BY order_hour)/SUM(COUNT(*)) OVER (),1) AS cumulative_pct
FROM v_orders
GROUP BY order_hour
ORDER BY order_hour;

-- Q14 Running total of orders over the month
SELECT order_date, COUNT(*) AS daily_orders,
       SUM(COUNT(*)) OVER (ORDER BY order_date) AS running_total
FROM v_orders
GROUP BY order_date
ORDER BY order_date;

-- Q29 Order value bands: where do orders fall and how does lateness change?
SELECT value_band, COUNT(*) AS orders,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),1) AS pct_of_orders,
       ROUND(AVG(delivery_time_min),1) AS avg_mins,
       ROUND(100*AVG(is_late),1) AS late_pct
FROM (SELECT delivery_time_min, is_late,
             CASE WHEN order_value < 200 THEN '1. under 200'
                  WHEN order_value < 500 THEN '2. 200-499'
                  WHEN order_value < 1000 THEN '3. 500-999'
                  ELSE '4. 1000 and above' END AS value_band
      FROM v_orders) t
GROUP BY value_band
ORDER BY value_band;