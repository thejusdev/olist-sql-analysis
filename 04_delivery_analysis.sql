-- Q1: Overall delivery performance
SELECT COUNT(*) AS delivered_orders,
       ROUND(AVG(order_delivered_customer_date::DATE
               - order_purchase_timestamp::DATE), 1)      AS avg_delivery_days,
       ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date::DATE
                               > order_estimated_delivery_date::DATE
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM v_delivered_orders;

-- Q2: Which states suffer most from late delivery?
SELECT customer_state,
       COUNT(*) AS orders,
       ROUND(AVG(order_delivered_customer_date::DATE
               - order_purchase_timestamp::DATE), 1) AS avg_days,
       ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date::DATE
                               > order_estimated_delivery_date::DATE
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM v_delivered_orders
GROUP BY customer_state
HAVING COUNT(*) >= 100          -- ignore tiny states: 2 late out of 3 = "67%" is noise
ORDER BY late_pct DESC
LIMIT 10;

-- Q3: Does late delivery hurt review scores?  (the key question)
WITH order_reviews AS (            -- reviews can repeat, so 1 row per order first
  SELECT order_id, AVG(review_score) AS score
  FROM reviews
  GROUP BY order_id
)
SELECT CASE WHEN d.order_delivered_customer_date::DATE
               > d.order_estimated_delivery_date::DATE
            THEN 'Late' ELSE 'On time' END AS delivery,
       COUNT(*)                AS orders,
       ROUND(AVG(r.score), 2)  AS avg_review_score
FROM v_delivered_orders d
JOIN order_reviews r ON d.order_id = r.order_id
GROUP BY 1;

-- Q4: Is delivery getting better or worse over time?
SELECT DATE_TRUNC('month', order_purchase_timestamp)::DATE AS month,
       COUNT(*) AS orders,
       ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date::DATE
                               > order_estimated_delivery_date::DATE
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM v_delivered_orders
WHERE order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01'     -- our 20 complete months
GROUP BY 1
ORDER BY 1;