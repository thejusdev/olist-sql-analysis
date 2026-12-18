SELECT 'customers' AS tbl, COUNT(*) FROM customers
UNION ALL SELECT 'orders',               COUNT(*) FROM orders
UNION ALL SELECT 'order_items',          COUNT(*) FROM order_items
UNION ALL SELECT 'payments',             COUNT(*) FROM payments
UNION ALL SELECT 'reviews',              COUNT(*) FROM reviews
UNION ALL SELECT 'products',             COUNT(*) FROM products
UNION ALL SELECT 'sellers',              COUNT(*) FROM sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation;

-- CHECK 1: What order statuses exist, and how many of each?
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- CHECK 2: Missing delivery dates by status
SELECT order_status,
       COUNT(*)                                   AS orders,
       COUNT(*) - COUNT(order_delivered_customer_date) AS missing_delivery_date
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- CHECK 3: customer_id vs the real customer (customer_unique_id)
SELECT COUNT(DISTINCT customer_id)        AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_customers
FROM customers;

-- CHECK 4: Duplicate review IDs
SELECT COUNT(*)                  AS review_rows,
       COUNT(DISTINCT review_id) AS unique_review_ids
FROM reviews;

-- CHECK 5: Products with no category, and categories with no English name
SELECT
  (SELECT COUNT(*) FROM products WHERE product_category_name IS NULL) AS products_no_category,
  (SELECT COUNT(DISTINCT p.product_category_name)
     FROM products p
     LEFT JOIN category_translation t
       ON p.product_category_name = t.product_category_name
    WHERE p.product_category_name IS NOT NULL
      AND t.product_category_name IS NULL) AS categories_no_translation;


-- CHECK 6: Date range of the data
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- CHECK 7: Orders per month — are the first/last months complete?
SELECT DATE_TRUNC('month', order_purchase_timestamp)::DATE AS month,
       COUNT(*) AS orders
FROM orders
GROUP BY 1
ORDER BY 1;