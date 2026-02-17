-- ===================================================================================================================== --
-- DISTINCT PRODUCTS
-- retrieves all unique product names to understand the product catalog size
SELECT DISTINCT product_name 
FROM products;

-- ===================================================================================================================== --
-- DISTINCT PAGEVIEWS
-- retrieves all unique page URLs to understand the user navigation paths
SELECT DISTINCT pageview_url 
FROM website_pageviews;

-- ===================================================================================================================== --
-- ALL ORDERS
-- retrieves all orders data for further analysis
SELECT * 
FROM orders;

-- ===================================================================================================================== --
-- MIN & MAX ORDER DATE
-- identifies the time range of the orders
SELECT
    DATE_FORMAT(MIN(created_at), '%m-%Y') AS first_order,
    DATE_FORMAT(MAX(created_at), '%m-%Y') AS last_order
FROM orders;

-- ===================================================================================================================== --
-- BEST SELLING PRODUCTS
-- identifies products that were ordered the most to analyze product popularity
SELECT
    p.product_id,
    p.product_name,
    COUNT(o.order_id) AS total_orders
FROM products p 
INNER JOIN orders o 
    ON p.product_id = o.primary_product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_orders DESC;

-- ===================================================================================================================== --
-- TOP CUSTOMERS BY NUMBER OF ORDERS
-- identifies users with the highest number of orders to evaluate repeat purchase behavior and customer loyalty
SELECT 
    user_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY user_id
ORDER BY total_orders DESC
LIMIT 1200;

-- ===================================================================================================================== --
-- TOP LANDING PAGES
-- compares landing page performance to identify the highest-traffic entry points
SELECT
    pageview_url,
    COUNT(pageview_url) AS total_visits
FROM website_pageviews
WHERE pageview_url LIKE '/lander%'
GROUP BY pageview_url
ORDER BY total_visits DESC
LIMIT 5;

-- ===================================================================================================================== --
-- SESSIONS BY DEVICE TYPE
-- analyzes the distribution of sessions by device type to understand device usage
SELECT
    device_type,
    COUNT(*) AS sessions
FROM website_sessions
GROUP BY device_type
ORDER BY sessions DESC;

-- ===================================================================================================================== --
-- SESSIONS BY TRAFFIC SOURCE
-- analyzes sessions grouped by traffic source (HTTP referer)
SELECT
    http_referer AS traffic_source,
    COUNT(*) AS sessions
FROM website_sessions
GROUP BY http_referer
ORDER BY sessions DESC;

-- ===================================================================================================================== --
-- SESSIONS BY DEVICE TYPE AND TRAFFIC SOURCE
-- cross-analysis of sessions by device and traffic source to see which device-source combinations bring most traffic
SELECT
    device_type,
    http_referer AS traffic_source,
    COUNT(*) AS sessions
FROM website_sessions
GROUP BY device_type, http_referer
ORDER BY device_type, sessions DESC;
