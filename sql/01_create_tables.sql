-- STEP 1: create the tables
-- raw_orders holds the file exactly as it was downloaded (everything as text).
-- The four clean tables below it are what the analysis uses.

DROP TABLE IF EXISTS order_items, orders, products, customers, raw_orders CASCADE;

CREATE TABLE raw_orders (
    payment_type text, days_real text, days_scheduled text, benefit_per_order text,
    sales_per_customer text, delivery_status text, late_delivery_risk text,
    category_id text, category_name text, customer_city text, customer_country text,
    customer_email text, customer_fname text, customer_id text, customer_lname text,
    customer_password text, customer_segment text, customer_state text,
    customer_street text, customer_zipcode text, department_id text,
    department_name text, latitude text, longitude text, market text,
    order_city text, order_country text, order_customer_id text, order_date text,
    order_id text, order_item_cardprod_id text, order_item_discount text,
    order_item_discount_rate text, order_item_id text, order_item_product_price text,
    order_item_profit_ratio text, order_item_quantity text, sales text,
    order_item_total text, order_profit_per_order text, order_region text,
    order_state text, order_status text, order_zipcode text, product_card_id text,
    product_category_id text, product_description text, product_image text,
    product_name text, product_price text, product_status text,
    shipping_date text, shipping_mode text
);

CREATE TABLE customers (
    customer_id  integer PRIMARY KEY,
    segment      text NOT NULL,
    city         text,
    state        text,
    country      text NOT NULL
);

CREATE TABLE products (
    product_id   integer PRIMARY KEY,
    product_name text NOT NULL,
    category     text NOT NULL,
    department   text NOT NULL,
    list_price   numeric(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id       integer PRIMARY KEY,
    customer_id    integer NOT NULL REFERENCES customers,
    order_date     timestamp NOT NULL,
    ship_date      timestamp NOT NULL,
    shipping_mode  text NOT NULL,
    days_promised  integer NOT NULL,
    days_actual    integer NOT NULL,
    order_status   text NOT NULL,
    market         text NOT NULL,
    region         text NOT NULL,
    is_cancelled   boolean NOT NULL,   -- cancelled or suspected fraud
    is_late        boolean NOT NULL    -- took longer than promised, and not cancelled
);

CREATE TABLE order_items (
    order_item_id integer PRIMARY KEY,
    order_id      integer NOT NULL REFERENCES orders,
    product_id    integer NOT NULL REFERENCES products,
    quantity      integer NOT NULL,
    discount      numeric(10,2) NOT NULL,
    line_total    numeric(10,2) NOT NULL,   -- after discount
    profit        numeric(10,2) NOT NULL
);
