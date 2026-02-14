-- 实验1：数据库模型设计与ER图（电商场景）
-- 文件：03_queries_and_explain.sql
-- 作用：创建报表视图、给出核心查询并提供 Explain 验证

USE lab1_ecommerce;

DROP VIEW IF EXISTS v_order_summary;
DROP VIEW IF EXISTS v_customer_order_stats;
DROP VIEW IF EXISTS v_product_sales_stats;

CREATE VIEW v_order_summary AS
SELECT
  o.order_id,
  o.order_date,
  o.order_status,
  o.total_amount,
  c.customer_id,
  c.customer_name,
  c.email AS customer_email,
  COUNT(oi.order_item_id) AS item_count,
  COALESCE(SUM(oi.quantity), 0) AS total_quantity,
  COALESCE(MAX(p.pay_status), 'FAILED') AS pay_status,
  COALESCE(MAX(p.pay_amount), 0) AS pay_amount
FROM orders o
JOIN customer c ON c.customer_id = o.customer_id
LEFT JOIN order_item oi ON oi.order_id = o.order_id
LEFT JOIN payment p ON p.order_id = o.order_id
GROUP BY
  o.order_id,
  o.order_date,
  o.order_status,
  o.total_amount,
  c.customer_id,
  c.customer_name,
  c.email;

CREATE VIEW v_customer_order_stats AS
SELECT
  c.customer_id,
  c.customer_name,
  c.email,
  COUNT(o.order_id) AS order_count,
  SUM(CASE WHEN p.pay_status = 'SUCCESS' THEN 1 ELSE 0 END) AS success_order_count,
  ROUND(SUM(CASE WHEN p.pay_status = 'SUCCESS' THEN p.pay_amount ELSE 0 END), 2) AS total_spent,
  ROUND(COALESCE(AVG(o.total_amount), 0), 2) AS avg_order_amount,
  MAX(o.order_date) AS latest_order_date
FROM customer c
LEFT JOIN orders o ON o.customer_id = c.customer_id
LEFT JOIN payment p ON p.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name, c.email;

CREATE VIEW v_product_sales_stats AS
SELECT
  pr.product_id,
  pr.product_name,
  cat.category_name,
  COALESCE(SUM(CASE WHEN o.order_status IN ('PAID', 'SHIPPED', 'COMPLETED') THEN oi.quantity ELSE 0 END), 0) AS sold_qty,
  ROUND(COALESCE(SUM(CASE WHEN o.order_status IN ('PAID', 'SHIPPED', 'COMPLETED') THEN oi.line_amount ELSE 0 END), 0), 2) AS sales_amount,
  COUNT(DISTINCT CASE WHEN o.order_status IN ('PAID', 'SHIPPED', 'COMPLETED') THEN o.order_id ELSE NULL END) AS paid_order_count
FROM product pr
JOIN category cat ON cat.category_id = pr.category_id
LEFT JOIN order_item oi ON oi.product_id = pr.product_id
LEFT JOIN orders o ON o.order_id = oi.order_id
GROUP BY pr.product_id, pr.product_name, cat.category_name;

-- 查询1：核心表行数统计
SELECT 'customer' AS table_name, COUNT(*) AS row_count FROM customer
UNION ALL
SELECT 'category', COUNT(*) FROM category
UNION ALL
SELECT 'product', COUNT(*) FROM product
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_item', COUNT(*) FROM order_item
UNION ALL
SELECT 'payment', COUNT(*) FROM payment;

-- 查询2：客户消费 Top10（按成功支付金额）
SELECT
  customer_id,
  customer_name,
  order_count,
  success_order_count,
  total_spent,
  avg_order_amount,
  latest_order_date
FROM v_customer_order_stats
ORDER BY total_spent DESC, customer_id
LIMIT 10;

-- 查询3：品类销售额排行
SELECT
  category_name,
  ROUND(SUM(sales_amount), 2) AS sales_amount,
  SUM(sold_qty) AS sold_qty,
  SUM(paid_order_count) AS paid_order_count
FROM v_product_sales_stats
GROUP BY category_name
ORDER BY sales_amount DESC, category_name;

-- 查询4：月度订单趋势
SELECT
  DATE_FORMAT(order_date, '%Y-%m') AS year_month,
  COUNT(*) AS order_count,
  ROUND(SUM(total_amount), 2) AS total_order_amount,
  ROUND(SUM(CASE WHEN order_status IN ('PAID', 'SHIPPED', 'COMPLETED') THEN total_amount ELSE 0 END), 2) AS paid_order_amount
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY year_month;

-- 查询5：订单状态分布
SELECT
  order_status,
  COUNT(*) AS order_count,
  ROUND(COUNT(*) / (SELECT COUNT(*) FROM orders) * 100, 2) AS ratio_percent
FROM orders
GROUP BY order_status
ORDER BY order_status;

-- 查询6：订单明细样例
SELECT
  order_id,
  customer_name,
  order_date,
  order_status,
  item_count,
  total_quantity,
  total_amount,
  pay_status,
  pay_amount
FROM v_order_summary
ORDER BY order_id
LIMIT 15;

-- Explain 1：验证日期范围查询命中 idx_orders_order_date
EXPLAIN
SELECT order_id, customer_id, order_date, order_status, total_amount
FROM orders
WHERE order_date >= '2025-01-15'
  AND order_date < '2025-03-01'
ORDER BY order_date;

-- Explain 2：验证 order_item.order_id 连接命中 idx_order_item_order
EXPLAIN
SELECT o.order_id, o.customer_id, oi.order_item_id, oi.product_id, oi.quantity, oi.line_amount
FROM orders o
JOIN order_item oi ON oi.order_id = o.order_id
WHERE o.order_id BETWEEN 10 AND 20;

-- Explain 3：验证 payment.order_id 连接命中 idx_payment_order
EXPLAIN
SELECT o.order_id, o.order_status, p.pay_status, p.pay_amount
FROM orders o
JOIN payment p ON p.order_id = o.order_id
WHERE o.order_id BETWEEN 10 AND 20;
