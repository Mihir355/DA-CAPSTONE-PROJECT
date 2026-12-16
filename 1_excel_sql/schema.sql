CREATE SCHEMA IF NOT EXISTS `shopsmart-capstone-513909.shopsmart`;

CREATE TABLE IF NOT EXISTS `shopsmart-capstone-513909.shopsmart.customers` (
  customer_id INT64 NOT NULL,
  first_name STRING,
  last_name STRING,
  email STRING,
  registration_date DATE,
  region STRING,
  customer_segment STRING,
  PRIMARY KEY (customer_id) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS `shopsmart-capstone-513909.shopsmart.products` (
  product_id INT64 NOT NULL,
  product_name STRING,
  category STRING,
  brand STRING,
  price FLOAT64,
  cost FLOAT64,
  profit_margin FLOAT64,
  PRIMARY KEY (product_id) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS `shopsmart-capstone-513909.shopsmart.orders` (
  order_id INT64 NOT NULL,
  customer_id INT64 NOT NULL,
  order_date DATE,
  total_amount FLOAT64,
  status STRING,
  region STRING,
  payment_method STRING,
  PRIMARY KEY (order_id) NOT ENFORCED,
  FOREIGN KEY (customer_id)
    REFERENCES `shopsmart-capstone-513909.shopsmart.customers` (customer_id) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS `shopsmart-capstone-513909.shopsmart.order_items` (
  order_item_id INT64 NOT NULL,
  order_id INT64 NOT NULL,
  product_id INT64 NOT NULL,
  quantity INT64,
  unit_price FLOAT64,
  PRIMARY KEY (order_item_id) NOT ENFORCED,
  FOREIGN KEY (order_id)
    REFERENCES `shopsmart-capstone-513909.shopsmart.orders` (order_id) NOT ENFORCED,
  FOREIGN KEY (product_id)
    REFERENCES `shopsmart-capstone-513909.shopsmart.products` (product_id) NOT ENFORCED
);

CREATE TABLE IF NOT EXISTS `shopsmart-capstone-513909.shopsmart.ab_test_data` (
  customer_id INT64 NOT NULL,
  variant STRING,
  assignment_date DATE,
  converted INT64,
  conversion_date DATE,
  time_to_conversion_minutes FLOAT64,
  order_value FLOAT64,
  device_type STRING,
  PRIMARY KEY (customer_id) NOT ENFORCED
);