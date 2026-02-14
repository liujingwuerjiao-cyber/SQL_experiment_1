-- 实验1：数据库模型设计与ER图（电商场景）
-- 文件：04_reports_for_chart.sql
-- 作用：输出 x_axis / series / value 结构，便于 DataGrip Chart 可视化

USE lab1_ecommerce;

-- 报表0：核心表记录数
SELECT 'customer' AS x_axis, 'row_count' AS series, COUNT(*) AS value FROM customer
UNION ALL
SELECT 'category', 'row_count', COUNT(*) FROM category
UNION ALL
SELECT 'product', 'row_count', COUNT(*) FROM product
UNION ALL
SELECT 'orders', 'row_count', COUNT(*) FROM orders
UNION ALL
SELECT 'order_item', 'row_count', COUNT(*) FROM order_item
UNION ALL
SELECT 'payment', 'row_count', COUNT(*) FROM payment;

-- 报表1：月度订单趋势（订单数 + 订单金额）
SELECT
  DATE_FORMAT(order_date, '%Y-%m') AS x_axis,
  'order_count' AS series,
  COUNT(*) AS value
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
UNION ALL
SELECT
  DATE_FORMAT(order_date, '%Y-%m') AS x_axis,
  'order_amount' AS series,
  ROUND(SUM(total_amount), 2) AS value
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY x_axis, series;

-- 报表2：订单状态分布
SELECT
  order_status AS x_axis,
  'order_count' AS series,
  COUNT(*) AS value
FROM orders
GROUP BY order_status
ORDER BY x_axis;

-- 报表3：品类销售额与销量
SELECT
  category_name AS x_axis,
  'sales_amount' AS series,
  ROUND(SUM(sales_amount), 2) AS value
FROM v_product_sales_stats
GROUP BY category_name
UNION ALL
SELECT
  category_name AS x_axis,
  'sold_qty' AS series,
  SUM(sold_qty) AS value
FROM v_product_sales_stats
GROUP BY category_name
ORDER BY x_axis, series;

-- 报表4：客户消费 Top10（成功支付金额）
SELECT
  customer_name AS x_axis,
  'total_spent' AS series,
  total_spent AS value
FROM v_customer_order_stats
ORDER BY value DESC, x_axis
LIMIT 10;

-- 报表5：商品销售额 Top10
SELECT
  product_name AS x_axis,
  'sales_amount' AS series,
  sales_amount AS value
FROM v_product_sales_stats
ORDER BY value DESC, x_axis
LIMIT 10;
