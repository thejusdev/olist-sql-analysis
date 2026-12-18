-- VIEW 1: Clean delivered orders only
CREATE OR REPLACE VIEW v_delivered_orders AS
SELECT o.*,
       c.customer_unique_id,
       c.customer_state,
       c.customer_city
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;   -- drops the 8 bad rows

-- VIEW 2: One row per order with its money totals
-- (aggregate items FIRST, so later joins can't double-count)
CREATE OR REPLACE VIEW v_order_value AS
SELECT order_id,
       COUNT(*)           AS items,
       SUM(price)         AS product_value,
       SUM(freight_value) AS freight_value,
       SUM(price + freight_value) AS order_value
FROM order_items
GROUP BY order_id;

-- VIEW 3: Products with an English category (never lose a product)
CREATE OR REPLACE VIEW v_products AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english,
                p.product_category_name,
                'unknown') AS category
FROM products p
LEFT JOIN category_translation t
  ON p.product_category_name = t.product_category_name;



SELECT COUNT(*) FROM v_delivered_orders;          -- expect 96,470
SELECT COUNT(*) FROM v_order_value;               -- one row per order that has items
SELECT category, COUNT(*) FROM v_products
GROUP BY category ORDER BY 2 DESC LIMIT 5;        -- top categories by product count