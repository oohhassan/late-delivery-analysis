-- STEP 3: clean the raw data and fill the four tables
--
-- Left out on purpose: customer names, streets, emails and passwords (personal
-- data the analysis doesn't need), product_description (empty in every row) and
-- several columns that repeat another column.

-- 3a. Three customers have their address in the wrong columns: the postcode is in
--     "state", the state is in "city" and the city is in "street". Put them right.
INSERT INTO customers (customer_id, segment, city, state, country)
SELECT DISTINCT
    customer_id::integer,
    customer_segment,
    CASE WHEN customer_state ~ '^[0-9]+$' THEN trim(customer_street) ELSE trim(customer_city)  END,
    CASE WHEN customer_state ~ '^[0-9]+$' THEN trim(customer_city)   ELSE trim(customer_state) END,
    CASE WHEN customer_country = 'EE. UU.' THEN 'United States' ELSE customer_country END
FROM raw_orders;

-- 3b. Product, category and department names have stray spaces at the ends.
INSERT INTO products (product_id, product_name, category, department, list_price)
SELECT DISTINCT
    product_card_id::integer,
    trim(product_name),
    trim(category_name),
    trim(department_name),
    round(product_price::numeric, 2)
FROM raw_orders;

-- 3c. The file repeats an order once for every product in it.
--     DISTINCT brings it back to one row per order.
--     Region names have extra spaces, including double spaces in the middle.
INSERT INTO orders (order_id, customer_id, order_date, ship_date, shipping_mode,
                    days_promised, days_actual, order_status, market, region,
                    is_cancelled, is_late)
SELECT DISTINCT
    order_id::integer,
    customer_id::integer,
    to_timestamp(order_date,    'MM/DD/YYYY HH24:MI')::timestamp,
    to_timestamp(shipping_date, 'MM/DD/YYYY HH24:MI')::timestamp,
    shipping_mode,
    days_scheduled::integer,
    days_real::integer,
    order_status,
    market,
    regexp_replace(trim(order_region), '\s+', ' ', 'g'),
    delivery_status = 'Shipping canceled',
    delivery_status <> 'Shipping canceled' AND days_real::integer > days_scheduled::integer
FROM raw_orders;

-- 3d. One row per product in each order.
INSERT INTO order_items (order_item_id, order_id, product_id, quantity, discount, line_total, profit)
SELECT
    order_item_id::integer,
    order_id::integer,
    product_card_id::integer,
    order_item_quantity::integer,
    round(order_item_discount::numeric, 2),
    round(order_item_total::numeric, 2),
    round(order_profit_per_order::numeric, 2)
FROM raw_orders;

CREATE INDEX ON order_items (order_id);
CREATE INDEX ON order_items (product_id);
CREATE INDEX ON orders (customer_id);
ANALYZE;
