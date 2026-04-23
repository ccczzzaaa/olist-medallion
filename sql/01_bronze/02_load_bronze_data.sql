USE olist_bronze;

-- Note: Update the file paths to match where your CSVs are stored.
-- On Windows, use forward slashes: C:/Users/YourName/olist-medallion/data/

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_orders_dataset.csv'
INTO TABLE orders_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_order_items_dataset.csv'
INTO TABLE order_items_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_order_payments_dataset.csv'
INTO TABLE order_payments_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_customers_dataset.csv'
INTO TABLE customers_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_sellers_dataset.csv'
INTO TABLE sellers_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_products_dataset.csv'
INTO TABLE products_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/olist_geolocation_dataset.csv'
INTO TABLE geolocation_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/Users/cj/Downloads/olist-medallion/data/product_category_name_translation.csv'
INTO TABLE product_category_name_translation_raw
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;