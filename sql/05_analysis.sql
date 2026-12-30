-- STEP 5: ten questions about late deliveries
-- "Shipped" means not cancelled. Cancelled orders and suspected fraud never
-- reached the customer, so they are left out of every late rate.

-- Q1. How big is the problem?
SELECT count(*)                                                        AS all_orders,
       count(*) FILTER (WHERE is_cancelled)                            AS cancelled,
       count(*) FILTER (WHERE NOT is_cancelled)                        AS shipped,
       count(*) FILTER (WHERE is_late)                                 AS late,
       round(100.0 * count(*) FILTER (WHERE is_late)
                   / count(*) FILTER (WHERE NOT is_cancelled), 1)      AS late_pct
FROM orders;

-- Q2. Which shipping method is worst, and is it slow or just promising too much?
SELECT shipping_mode,
       count(*)                                        AS shipped,
       round(100.0 * avg(is_late::int), 1)             AS late_pct,
       min(days_promised)                              AS days_promised,
       round(avg(days_actual), 1)                      AS avg_days_actual,
       min(days_actual) || ' to ' || max(days_actual)  AS actual_range
FROM orders
WHERE NOT is_cancelled
GROUP BY shipping_mode
ORDER BY late_pct DESC;

-- Q3. When an order is late, how late is it?
SELECT days_actual - days_promised                         AS days_late,
       count(*)                                            AS late_orders,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1)  AS pct_of_late
FROM orders
WHERE is_late
GROUP BY 1
ORDER BY 1;

-- Q4. Are some regions worse than others?
SELECT region,
       count(*)                                                     AS shipped,
       round(100.0 * avg(is_late::int), 1)                          AS late_pct,
       rank() OVER (ORDER BY avg(is_late::int) DESC)                AS worst_rank
FROM orders
WHERE NOT is_cancelled
GROUP BY region
HAVING count(*) >= 1000
ORDER BY worst_rank;

-- Q5. Is it getting better or worse?
WITH monthly AS (
    SELECT date_trunc('month', order_date)::date AS month,
           count(*)                              AS shipped,
           count(*) FILTER (WHERE is_late)       AS late
    FROM orders
    WHERE NOT is_cancelled
    GROUP BY 1
)
SELECT month, shipped,
       round(100.0 * late / shipped, 1) AS late_pct,
       round(100.0 * sum(late)    OVER last_3
                   / sum(shipped) OVER last_3, 1) AS late_pct_3_month
FROM monthly
WINDOW last_3 AS (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
ORDER BY month;

-- Q6. How much of our sales value arrives late?
WITH order_value AS (
    SELECT order_id, sum(line_total) AS value FROM order_items GROUP BY order_id
)
SELECT o.shipping_mode,
       round(sum(v.value))                              AS shipped_value,
       round(sum(v.value) FILTER (WHERE o.is_late))     AS late_value,
       round(100.0 * sum(v.value) FILTER (WHERE o.is_late)
                   / sum(v.value), 1)                   AS pct_of_value_late,
       round(100.0 * sum(v.value) FILTER (WHERE o.is_late)
                   / sum(sum(v.value) FILTER (WHERE o.is_late)) OVER (), 1) AS share_of_all_late_value
FROM orders o
JOIN order_value v USING (order_id)
WHERE NOT o.is_cancelled
GROUP BY o.shipping_mode
ORDER BY late_value DESC;

-- Q7. Do some product categories arrive late more often?
SELECT p.category,
       count(DISTINCT o.order_id)                                              AS shipped_orders,
       round(100.0 * count(DISTINCT o.order_id) FILTER (WHERE o.is_late)
                   / count(DISTINCT o.order_id), 1)                            AS late_pct
FROM orders o
JOIN order_items i USING (order_id)
JOIN products p    USING (product_id)
WHERE NOT o.is_cancelled
GROUP BY p.category
HAVING count(DISTINCT o.order_id) >= 1000
ORDER BY late_pct DESC;

-- Q8. Is it the region or the shipping method? Compare the spread of each.
WITH r AS (SELECT region AS name, avg(is_late::int) AS rate FROM orders
           WHERE NOT is_cancelled GROUP BY region HAVING count(*) >= 1000),
     s AS (SELECT shipping_mode AS name, avg(is_late::int) AS rate FROM orders
           WHERE NOT is_cancelled GROUP BY shipping_mode)
SELECT 'region' AS compared_by, round(100*min(rate),1) AS lowest_pct, round(100*max(rate),1) AS highest_pct,
       round(100*(max(rate)-min(rate)),1) AS gap_points FROM r
UNION ALL
SELECT 'shipping method', round(100*min(rate),1), round(100*max(rate),1), round(100*(max(rate)-min(rate)),1) FROM s;

-- Q9. What if we promised dates we can keep?
--     Nothing ships faster here. Only the promise changes.
WITH plan AS (
    SELECT *,
           days_promised + CASE WHEN shipping_mode = 'First Class' THEN 1 ELSE 0 END AS plan_a,
           days_promised + CASE shipping_mode WHEN 'First Class'  THEN 1
                                              WHEN 'Second Class' THEN 2
                                              ELSE 0 END                             AS plan_b
    FROM orders WHERE NOT is_cancelled
)
SELECT round(100.0 * avg((days_actual > days_promised)::int), 1) AS late_pct_now,
       round(100.0 * avg((days_actual > plan_a)::int), 1)        AS first_class_promises_2_days,
       round(100.0 * avg((days_actual > plan_b)::int), 1)        AS and_second_class_promises_4_days
FROM plan;

-- Q10. How many regular customers have had most of their orders arrive late?
WITH per_customer AS (
    SELECT customer_id, count(*) AS shipped, count(*) FILTER (WHERE is_late) AS late
    FROM orders WHERE NOT is_cancelled GROUP BY customer_id
)
SELECT count(*)                                                    AS customers_with_5_plus_orders,
       count(*) FILTER (WHERE late > shipped / 2.0)                AS mostly_late,
       round(100.0 * count(*) FILTER (WHERE late > shipped / 2.0)
                   / count(*), 1)                                  AS pct_mostly_late
FROM per_customer
WHERE shipped >= 5;

-- EXTRA. The mistake to avoid: counting product lines as if they were orders.
SELECT 'orders (correct)'   AS counted_as, count(*) AS total, count(*) FILTER (WHERE is_late) AS late
FROM orders WHERE NOT is_cancelled
UNION ALL
SELECT 'product lines', count(*), count(*) FILTER (WHERE o.is_late)
FROM orders o JOIN order_items i USING (order_id) WHERE NOT o.is_cancelled;
