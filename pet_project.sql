CREATE DATABASE IF NOT EXISTS ecommerce_analysis;
USE ecommerce_analysis;

CREATE TABLE istanbul_shopping (
    invoice_no VARCHAR(20),
    customer_id VARCHAR(20),
    gender VARCHAR(10),
    age INT,
    category VARCHAR(50),
    quantity INT,
    price DECIMAL(10,2),
    payment_method VARCHAR(30),
    invoice_date VARCHAR(20),
    shopping_mall VARCHAR(50)
);

-- общая статистика по продажам
SELECT 
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT invoice_no) AS total_orders,
    SUM(quantity * price) AS total_revenue,
    AVG(quantity * price) AS avg_order_value,
    AVG(quantity) AS avg_items_per_order
FROM istanbul_shopping;

-- анализ по категориям товаров
SELECT 
    category,
    COUNT(DISTINCT invoice_no) AS orders_count,
    SUM(quantity * price) AS revenue,
    AVG(quantity * price) AS avg_order_value,
    ROUND(SUM(quantity * price) * 100.0 / (SELECT SUM(quantity * price) FROM istanbul_shopping), 2) AS revenue_percent
FROM istanbul_shopping
GROUP BY category
ORDER BY revenue DESC;

-- анализ по торговым центрам
SELECT 
    shopping_mall,
    COUNT(DISTINCT invoice_no) AS orders_count,
    SUM(quantity * price) AS revenue,
    AVG(quantity * price) AS avg_order_value
FROM istanbul_shopping
GROUP BY shopping_mall
ORDER BY revenue DESC
LIMIT 10;

-- анализ по способам оплаты
SELECT 
    payment_method,
    COUNT(DISTINCT invoice_no) AS orders_count,
    SUM(quantity * price) AS revenue,
    AVG(quantity * price) AS avg_order_value
FROM istanbul_shopping
GROUP BY payment_method
ORDER BY revenue DESC;

-- демографический анализ 
SELECT 
    gender,
    COUNT(DISTINCT customer_id) AS customers_count,
    COUNT(DISTINCT invoice_no) AS orders_count,
    SUM(quantity * price) AS revenue,
    AVG(quantity * price) AS avg_order_value
FROM istanbul_shopping
GROUP BY gender;

-- возрастные сегменты
SELECT 
    CASE 
        WHEN age < 25 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    COUNT(DISTINCT customer_id) AS customers_count,
    COUNT(DISTINCT invoice_no) AS orders_count,
    SUM(quantity * price) AS revenue,
    AVG(quantity * price) AS avg_order_value
FROM istanbul_shopping
GROUP BY age_group
ORDER BY 
    CASE age_group
        WHEN '18-24' THEN 1
        WHEN '25-34' THEN 2
        WHEN '35-44' THEN 3
        WHEN '45-54' THEN 4
        ELSE 5
    END;
    

-- частота покупки
WITH customer_frequency AS (
    SELECT 
        customer_id,
        COUNT(DISTINCT invoice_no) AS purchase_count,
        SUM(quantity * price) AS total_spent
    FROM istanbul_shopping
    GROUP BY customer_id
)
SELECT 
    CASE 
        WHEN purchase_count = 1 THEN '1 покупка (новые)'
        WHEN purchase_count = 2 THEN '2 покупки'
        WHEN purchase_count = 3 THEN '3 покупки'
        WHEN purchase_count >= 4 THEN '4+ покупок (лояльные)'
    END AS customer_type,
    COUNT(customer_id) AS customers_count,
    ROUND(COUNT(customer_id) * 100.0 / (SELECT COUNT(DISTINCT customer_id) FROM istanbul_shopping), 2) AS percent_of_customers,
    SUM(total_spent) AS total_revenue,
    AVG(total_spent) AS avg_spent_per_customer
FROM customer_frequency
GROUP BY customer_type
ORDER BY 
    CASE customer_type
        WHEN '1 покупка (новые)' THEN 1
        WHEN '2 покупки' THEN 2
        WHEN '3 покупки' THEN 3
        WHEN '4+ покупок (лояльные)' THEN 4
    END;
    
    
-- топ 10 категорий (по выручке)
SELECT 
    category,
    COUNT(DISTINCT invoice_no) AS orders,
    SUM(quantity) AS items_sold,
    SUM(quantity * price) AS revenue
FROM istanbul_shopping
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- распределение покупок по дням (если есть дата)
SELECT 
    invoice_date,
    COUNT(DISTINCT invoice_no) AS daily_orders,
    SUM(quantity * price) AS daily_revenue
FROM istanbul_shopping
GROUP BY invoice_date
ORDER BY invoice_date
LIMIT 20;


USE ecommerce_analysis;
SELECT * FROM istanbul_shopping;