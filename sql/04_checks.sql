-- STEP 4: check the clean tables before trusting them

-- 4a. Row counts. Expect 20652 customers, 118 products, 65752 orders, 180519 lines.
SELECT (SELECT count(*) FROM customers)   AS customers,
       (SELECT count(*) FROM products)    AS products,
       (SELECT count(*) FROM orders)      AS orders,
       (SELECT count(*) FROM order_items) AS order_lines;

-- 4b. Does my own "late" rule agree with the file's delivery_status? Expect 0.
SELECT count(*) AS disagreements
FROM orders o
JOIN (SELECT DISTINCT order_id::integer AS order_id, delivery_status FROM raw_orders) r USING (order_id)
WHERE o.is_late <> (r.delivery_status = 'Late delivery');

-- 4c. Did any money go missing? The two totals should match to within rounding.
SELECT (SELECT round(sum(order_item_total::numeric), 0) FROM raw_orders)  AS raw_total,
       (SELECT round(sum(line_total), 0)                FROM order_items) AS clean_total;

-- 4d. Nothing should ship before it was ordered. Expect 0.
SELECT count(*) AS shipped_before_ordered FROM orders WHERE ship_date < order_date;

-- 4e. No US state should still be a number. Expect 0.
SELECT count(*) AS bad_states FROM customers WHERE state ~ '[0-9]';
