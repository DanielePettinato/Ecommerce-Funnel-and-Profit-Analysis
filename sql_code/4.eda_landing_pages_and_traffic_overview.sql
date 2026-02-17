-- ===================================================================================================================== --
-- INSPECT RECENT PAGEVIEWS
-- retrieves all pageviews with high ID range to check recent activity
SELECT * 
FROM website_pageviews 
WHERE website_pageview_id > '150000';

-- ===================================================================================================================== --
-- DISTINCT PAGE URLs
-- retrieves all unique page URLs available on the website to understand site structure
SELECT DISTINCT pageview_url 
FROM website_pageviews;

-- ===================================================================================================================== --
-- THANK YOU PAGES COMPLETIONS
-- counts hits on thank you pages to measure funnel completions
SELECT 
    pageview_url, 
    COUNT(pageview_url) AS total_hits
FROM website_pageviews
WHERE pageview_url LIKE '%thank%'
GROUP BY pageview_url
ORDER BY total_hits DESC;

-- ===================================================================================================================== --
-- LANDER AND HOME PAGE ACTIVITY
-- analyzes first seen, last seen, and total pageviews for landing and home pages
SELECT DISTINCT 
    pageview_url,
    MIN(created_at) AS first_seen,
    MAX(created_at) AS last_seen,
    COUNT(pageview_url) AS total_pageviews
FROM website_pageviews
WHERE pageview_url LIKE '/lander%' 
   OR pageview_url LIKE '/home%'
GROUP BY pageview_url
ORDER BY total_pageviews DESC;
