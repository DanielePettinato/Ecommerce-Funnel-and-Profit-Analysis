-- ===================================================================================================================== --
-- OVERVIEW OF WEBSITE SESSIONS
-- displays all columns in the website_sessions table for full session overview
SELECT * 
FROM website_sessions;

-- ===================================================================================================================== --
-- FIRST VS REPEAT SESSION DISTRIBUTION
-- measures the proportion of new vs returning sessions to understand user retention
SELECT 
    is_repeat_session, 
    COUNT(is_repeat_session) AS session_count
FROM website_sessions
GROUP BY is_repeat_session
ORDER BY session_count DESC;

-- ===================================================================================================================== --
-- TRAFFIC BY SOURCE ANALYSIS
-- compares acquisition channels to evaluate which sources drive the most sessions
SELECT 
    utm_source, 
    COUNT(utm_source) AS session_count
FROM website_sessions
GROUP BY utm_source
ORDER BY session_count DESC;

-- ===================================================================================================================== --
-- CAMPAIGN PERFORMANCE ANALYSIS BY TYPE
-- compares all campaign categories to understand which campaigns bring more traffic
SELECT 
    utm_campaign, 
    COUNT(utm_campaign) AS campaign_count
FROM website_sessions
GROUP BY utm_campaign
ORDER BY campaign_count DESC;

-- ===================================================================================================================== --
-- AD CREATIVE PERFORMANCE ANALYSIS
-- compares different ad variations to assess which creatives drive more sessions
SELECT 
    utm_content, 
    COUNT(utm_content) AS creative_count
FROM website_sessions
GROUP BY utm_content
ORDER BY creative_count DESC;

-- ===================================================================================================================== --
-- CAMPAIGN TIMING ANALYSIS
-- calculates the first and last order timestamps per ad creative to evaluate ad performance over time
SELECT 
    w.utm_content,
    MIN(o.created_at) AS first_order,
    MAX(o.created_at) AS last_order,
    COUNT(w.utm_content) AS total_orders
FROM website_sessions w
INNER JOIN orders o 
    ON w.website_session_id = o.website_session_id
GROUP BY w.utm_content
ORDER BY total_orders DESC;

-- ===================================================================================================================== --
-- USER NAVIGATION PATH BY TRAFFIC SOURCE
-- joins website sessions with pageviews to analyze how users from different sources navigate the site
SELECT 
    w.website_session_id,
    w.utm_source,
    v.pageview_url
FROM website_sessions w
INNER JOIN website_pageviews v 
    ON w.website_session_id = v.website_session_id;
