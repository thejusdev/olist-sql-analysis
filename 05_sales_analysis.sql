-- Q5: Top 10 categories by revenue, with share of total
SELECT p.category,
       COUNT(DISTINCT oi.order_id)          AS orders,
       ROUND(SUM(oi.price), 0)              AS revenue,
       ROUND(100.0 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (), 1) AS revenue_share_pct,
       RANK() OVER (ORDER BY SUM(oi.price) DESC) AS rnk
FROM order_items oi
JOIN v_delivered_orders d ON oi.order_id   = d.order_id
JOIN v_products p         ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue DESC
LIMIT 10;

-- Q6: Revenue and average order value by state (top 10)
SELECT d.customer_state,
       COUNT(*)                         AS orders,
       ROUND(SUM(v.order_value), 0)     AS revenue,
       ROUND(AVG(v.order_value), 2)     AS avg_order_value,
       ROUND(AVG(v.freight_value), 2)   AS avg_freight
FROM v_delivered_orders d
JOIN v_order_value v ON d.order_id = v.order_id
GROUP BY d.customer_state
ORDER BY revenue DESC
LIMIT 10;

-- Q7: Monthly revenue with month-over-month growth
WITH monthly AS (
  SELECT DATE_TRUNC('month', d.order_purchase_timestamp)::DATE AS month,
         SUM(v.order_value) AS revenue
  FROM v_delivered_orders d
  JOIN v_order_value v ON d.order_id = v.order_id
  WHERE d.order_purchase_timestamp >= '2017-01-01'
    AND d.order_purchase_timestamp <  '2018-09-01'
  GROUP BY 1
)
SELECT month,
       ROUND(revenue, 0) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q8: How many customers come back? (retention)
WITH per_customer AS (
  SELECT customer_unique_id, COUNT(*) AS orders
  FROM v_delivered_orders
  GROUP BY customer_unique_id
)
SELECT COUNT(*) AS customers,
       SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_pct
FROM per_customer;


-- Q9: Do customers whose FIRST order was late come back less often?
WITH customer_orders AS (
  SELECT customer_unique_id,
         order_delivered_customer_date,
         order_estimated_delivery_date,
         ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                            ORDER BY order_purchase_timestamp) AS order_no,
         COUNT(*)     OVER (PARTITION BY customer_unique_id)   AS total_orders
  FROM v_delivered_orders
)
SELECT CASE WHEN order_delivered_customer_date::DATE
               > order_estimated_delivery_date::DATE
            THEN 'Late' ELSE 'On time' END            AS first_order_delivery,
       COUNT(*)                                       AS customers,
       ROUND(100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
             / COUNT(*), 2)                           AS repeat_pct
FROM customer_orders
WHERE order_no = 1          -- keep only each customer's first order
GROUP BY 1;