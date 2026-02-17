-- ===================================================================================================================== --
-- TOY STORE REVENUE PER YEAR
-- Aggregates total revenue per year for all orders in the e-commerce dataset
SELECT
    DATE_FORMAT(created_at, '%Y') AS year_segmentation,
    SUM(price_usd) AS total_revenue
FROM orders
GROUP BY DATE_FORMAT(created_at, '%Y')
ORDER BY year_segmentation;


-- ===================================================================================================================== --
-- TOY STORE REVENUE PER PRODUCT PER YEAR
-- Aggregates total revenue per year for a specific toy product
SELECT
	p.product_name,
    DATE_FORMAT(o.created_at, '%Y') AS year_segmentation,
    SUM(o.price_usd) AS total_revenue
FROM orders o
INNER JOIN products p ON p.product_id = o.primary_product_id
WHERE p.product_name = 'The Original Mr. Fuzzy'
-- Name of the toys to change the wherw clause
-- The Forever Love Bear , The Birthday Sugar Panda , The Hudson River Mini bear , The Original Mr. Fuzzy
GROUP BY DATE_FORMAT(created_at, '%Y')
ORDER BY year_segmentation;


-- ===================================================================================================================== --
-- PRICE, COGS, PROFIT OVERVIEW, MARGINS
-- Calculates revenue, cost, profit, and contribution percentages for each product
SELECT
    p.product_name,
    SUM(o.price_usd) AS revenue,
    SUM(o.cogs_usd) AS cogs,
    SUM(o.price_usd) - SUM(o.cogs_usd) AS profit,
    
    CONCAT(ROUND((SUM(o.price_usd) - SUM(o.cogs_usd)) / SUM(o.price_usd) * 100, 2), '%') AS profit_margin_pct,
    
    CONCAT(ROUND(SUM(o.price_usd) / (SELECT SUM(price_usd) FROM orders) * 100, 2), '%') AS revenue_share_pct,
    
    CONCAT(ROUND((SUM(o.price_usd) - SUM(o.cogs_usd)) / (SELECT SUM(price_usd - cogs_usd) FROM orders) * 100, 2), '%') AS profit_share_pct

FROM products p
INNER JOIN orders o 
    ON p.product_id = o.primary_product_id
GROUP BY p.product_name
ORDER BY profit_margin_pct DESC;


