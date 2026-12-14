CREATE DATABASE IF NOT EXISTS quick_commerce;
USE quick_commerce;


CREATE TABLE platforms (platform_id INT PRIMARY KEY, platform_name VARCHAR(50), delivery_fee INT, handling_fee INT,
  free_delivery_above INT, price_index DECIMAL(4,2), speed_factor DECIMAL(4,2));
  
  select * from platforms;
  
CREATE TABLE localities (locality_id INT PRIMARY KEY, locality VARCHAR(50), pincode INT, zone VARCHAR(20),
  income_tier VARCHAR(10), demand_weight INT);
  
  select * from localities;
  
CREATE TABLE dark_stores (store_id INT PRIMARY KEY, platform_id INT REFERENCES platforms(platform_id),
  locality_id INT REFERENCES localities(locality_id), area_sqft INT, opened_year INT, sku_count INT);
  
  select * from dark_stores;
  
CREATE TABLE products (product_id INT PRIMARY KEY, product_name VARCHAR(80), category VARCHAR(30), base_mrp INT);

select * from products;

CREATE TABLE price_snapshots (snapshot_id INT PRIMARY KEY, snapshot_date DATE, product_id INT REFERENCES products(product_id),
  platform_id INT REFERENCES platforms(platform_id), locality_id INT REFERENCES localities(locality_id),
  listed_price INT, discount_pct INT, selling_price INT, is_available TINYINT);
  
  select * from price_snapshots;
  
CREATE TABLE orders (order_id INT, order_date DATE, order_hour INT, is_weekend TINYINT, locality_id INT, platform_id INT,
  store_id INT, primary_category VARCHAR(30), items_count INT, order_value INT, delivery_fee_paid INT, handling_fee INT,
  delivery_time_min INT, promised_time_min INT, is_late TINYINT, customer_rating INT, customer_type VARCHAR(10));
  
  select * from orders;
