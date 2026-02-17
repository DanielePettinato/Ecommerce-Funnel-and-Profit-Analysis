-- =====================================================================================================================
-- VIEW CREATION 
-- =====================================================================================================================
-- CREATE VIEW FOR TOY STORE SESSION FUNNEL ANALYSIS
-- each row represents a session and columns indicate whether each funnel step was visited (1) or not (0)
CREATE OR REPLACE VIEW vw_toy_store_session_funnel AS
SELECT
    website_session_id,

    MAX(CASE WHEN pageview_url = '/home' THEN 1 ELSE 0 END) AS home,
    MAX(CASE WHEN pageview_url = '/lander-1' THEN 1 ELSE 0 END) AS lander1,
    MAX(CASE WHEN pageview_url = '/lander-2' THEN 1 ELSE 0 END) AS lander2,
    MAX(CASE WHEN pageview_url = '/lander-3' THEN 1 ELSE 0 END) AS lander3,
    MAX(CASE WHEN pageview_url = '/lander-4' THEN 1 ELSE 0 END) AS lander4,
    MAX(CASE WHEN pageview_url = '/lander-5' THEN 1 ELSE 0 END) AS lander5,

    MAX(CASE WHEN pageview_url = '/products' THEN 1 ELSE 0 END) AS products,

    MAX(CASE WHEN pageview_url = '/the-original-mr-fuzzy' THEN 1 ELSE 0 END) AS the_original_mr_fuzzy,
    MAX(CASE WHEN pageview_url = '/the-forever-love-bear' THEN 1 ELSE 0 END) AS the_forever_love_bear,
    MAX(CASE WHEN pageview_url = '/the-birthday-sugar-panda' THEN 1 ELSE 0 END) AS the_birthday_sugar_panda,
    MAX(CASE WHEN pageview_url = '/the-hudson-river-mini-bear' THEN 1 ELSE 0 END) AS the_hudson_river_mini_bear,

    MAX(CASE WHEN pageview_url = '/cart' THEN 1 ELSE 0 END) AS cart,
    MAX(CASE WHEN pageview_url = '/shipping' THEN 1 ELSE 0 END) AS shipping,
    MAX(CASE WHEN pageview_url = '/billing' THEN 1 ELSE 0 END) AS billing,
    MAX(CASE WHEN pageview_url = '/billing-2' THEN 1 ELSE 0 END) AS billing2,

    MAX(CASE WHEN pageview_url = '/thank-you-for-your-order' THEN 1 ELSE 0 END) AS thank_you_for_your_order

FROM website_pageviews
GROUP BY website_session_id;

-- =====================================================================================================================
-- TOY STORE FUNNEL ANALYSIS: ENTRY LANDER, STOPPED STEP, AND FUNNEL STATUS PER SESSION
-- this view calculates the first page visited, the last step reached, and whether the funnel was completed for each session
CREATE VIEW vw_session_funnel_status AS 
SELECT 
	website_session_id,
    entry_lander,
    stopped_at_step,
CASE 
	WHEN stopped_at_step = '/thank-you-for-your-order' THEN 'completed'
    ELSE 'uncompleted'
END AS funnel_status
FROM 
(SELECT 
	website_session_id,
    CASE WHEN home = 1 THEN '/home'
		 WHEN lander1 = 1 THEN '/lander-1'
         WHEN lander2 = 1 THEN '/lander-2'
         WHEN lander3 = 1 THEN '/lander-3'
         WHEN lander4 = 1 THEN '/lander-4'
         WHEN lander5 = 1 THEN '/lander-5'
         ELSE 'unknown'
	END AS entry_lander,
    
    CASE
    WHEN thank_you_for_your_order = 1 THEN '/thank-you-for-your-order'
    WHEN billing2 = 1 THEN '/billing-2'
    WHEN billing = 1 THEN '/billing'
    WHEN shipping = 1 THEN '/shipping'
    WHEN cart = 1 THEN '/cart'
    WHEN the_hudson_river_mini_bear = 1 THEN '/the-hudson-river-mini-bear'
    WHEN the_birthday_sugar_panda = 1 THEN '/the-birthday-sugar-panda'
    WHEN the_forever_love_bear = 1 THEN '/the-forever-love-bear'
    WHEN the_original_mr_fuzzy = 1 THEN '/the-original-mr-fuzzy'
    WHEN products = 1 THEN '/products'
    WHEN lander5 = 1 THEN '/lander-5'
    WHEN lander4 = 1 THEN '/lander-4'
    WHEN lander3 = 1 THEN '/lander-3'
    WHEN lander2 = 1 THEN '/lander-2'
    WHEN lander1 = 1 THEN '/lander-1'
    WHEN home = 1 THEN '/home'
    ELSE '/no_pageview'
END AS stopped_at_step
FROM vw_toy_store_session_funnel) AS start_and_stop;


-- ===================================================================================================================== --
-- TOY STORE MASTER SESSION FUNNEL DATASET
-- Base session-level dataset combining funnel behavior with marketing and device data for all analyses
CREATE OR REPLACE VIEW vw_master_session_funnel AS
SELECT 
	s.website_session_id,
    w.is_repeat_session,
    w.utm_source,
    w.utm_campaign,
    w.utm_content,
    w.device_type,
    s.entry_lander,
    s.stopped_at_step,
    s.funnel_status
FROM vw_session_funnel_status s
INNER JOIN website_sessions w ON s.website_session_id = w.website_session_id;		


-- ===================================================================================================================== --         
-- ANALYSIS
-- ===================================================================================================================== --         
SELECT
	funnel_status,
    COUNT(funnel_status)
FROM vw_session_funnel_status
GROUP BY funnel_status;

SELECT
	entry_lander,
    funnel_status,
    COUNT(funnel_status)
FROM vw_session_funnel_status
GROUP BY entry_lander,
		 funnel_status
ORDER BY entry_lander,
		 funnel_status;
 
-- ===================================================================================================================== --
-- TOY STORE FUNNEL DROP-OFF ANALYSIS PER PAGE
-- calculates drop-off counts, overall drop-off percentage, page visits, and drop-off percentage per page
CREATE OR REPLACE VIEW analysis_funnel_dropoff AS
SELECT 
    m.stopped_at_step,  -- the page where the session stopped
    COUNT(m.stopped_at_step) AS drop_off_count,  -- absolute number of sessions that stopped at this page
    
    (SELECT COUNT(*) FROM vw_master_session_funnel) AS total_sessions,  -- total number of sessions, repeated on each row
    
    -- drop-off percentage over all sessions
    ROUND(COUNT(m.stopped_at_step) / (SELECT COUNT(*) FROM vw_master_session_funnel) * 100, 2) AS drop_off_overall_pct_num,
    CONCAT(ROUND(COUNT(m.stopped_at_step) / (SELECT COUNT(*) FROM vw_master_session_funnel) * 100, 2), '%') AS drop_off_overall_pct,
    
    p.url_count,  -- total visits to this specific page
    
    -- drop-off percentage relative to page visits
    ROUND(COUNT(m.stopped_at_step) / p.url_count * 100, 2) AS drop_off_page_pct_num,
    CONCAT(ROUND(COUNT(m.stopped_at_step) / p.url_count * 100, 2), '%') AS drop_off_page_pct

FROM vw_master_session_funnel m
INNER JOIN (
    SELECT 
        pageview_url,
        COUNT(DISTINCT website_session_id) AS url_count  -- total unique sessions that visited each page
    FROM website_pageviews
    GROUP BY pageview_url
) AS p 
ON m.stopped_at_step = p.pageview_url

GROUP BY stopped_at_step, p.url_count
ORDER BY drop_off_overall_pct_num DESC;
-- LIMIT 3
;


-- =====================================================================================================================
-- ENTRY LANDER FUNNEL ANALYSIS
-- compares the number of completed vs uncompleted sessions by entry page to understand where users start and how it affects funnel performance

SELECT
    entry_lander,
    funnel_status,
    COUNT(*) AS funnel_status_count,

    -- 1) Internal conversion rate per entry_lander
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY entry_lander) * 100, 2) AS conversion_rate_lander_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY entry_lander) * 100, 2), '%') AS conversion_rate_lander,

    -- 2) Share of total completions
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2) AS share_total_completed_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2), '%') AS share_total_completed,

    -- 3) Weight on total sessions
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2) AS weight_total_sessions_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2), '%') AS weight_total_sessions

FROM vw_master_session_funnel
GROUP BY entry_lander, funnel_status
ORDER BY entry_lander, conversion_rate_lander_pct DESC;



-- ===================================================================================================================== --         
-- UTM SOURCE FUNNEL ANALYSIS
-- evaluates the performance of each marketing source (utm_source) by funnel status (completed vs uncompleted)
SELECT
    utm_source,
    funnel_status,
    COUNT(*) AS funnel_status_count,

    -- 1) Internal conversion rate per source
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY utm_source) * 100, 2) AS conversion_rate_source_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY utm_source) * 100, 2), '%') AS conversion_rate_source,

    -- 2) Share of total completions
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2) AS share_total_completed_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2), '%') AS share_total_completed,

    -- 3) Weight on total sessions
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2) AS weight_total_sessions_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2), '%') AS weight_total_sessions

FROM vw_master_session_funnel
GROUP BY utm_source, funnel_status
ORDER BY utm_source, conversion_rate_source_pct DESC;   


-- ===================================================================================================================== --         
-- DEVICE AND FUNNEL STATUS ANALYSIS
-- Calculates session count and percentage per device and funnel status
SELECT
    device_type,
    funnel_status,
    COUNT(*) AS funnel_status_count,

    -- 1) Internal conversion rate per device
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY device_type) * 100, 2) AS conversion_rate_device_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY device_type) * 100, 2), '%') AS conversion_rate_device,

    -- 2) Share of total completions
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2) AS share_total_completed_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2), '%') AS share_total_completed,

    -- 3) Weight on total sessions
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2) AS weight_total_sessions_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER() * 100, 2), '%') AS weight_total_sessions

FROM vw_master_session_funnel
GROUP BY device_type, funnel_status
ORDER BY device_type, conversion_rate_device_pct DESC;


-- ===================================================================================================================== --         
-- SUMMARY TABLE
-- ===================================================================================================================== -- 
SELECT 
	'Total session' AS metric,
    COUNT(website_session_id) AS value
FROM website_sessions

UNION ALL

SELECT
	'Total session Completed' AS metric,
    COUNT(funnel_status) AS value
FROM vw_master_session_funnel
WHERE funnel_status = 'completed'

UNION ALL 

SELECT
	'Total session Uncompleted' AS metric,
    COUNT(funnel_status) AS value
FROM vw_master_session_funnel
WHERE funnel_status = 'uncompleted'

UNION ALL

SELECT
	'Conversion Rate' AS metric,
    CONCAT(ROUND(SUM(CASE WHEN vw.funnel_status = 'completed' THEN 1 ELSE 0 END) / COUNT(w.website_session_id) * 100, 2), '%') AS value
FROM vw_master_session_funnel vw
INNER JOIN website_sessions w ON vw.website_session_id = w.website_session_id

UNION ALL

SELECT
	'Bounce Rate' AS metric,
    CONCAT(ROUND(SUM(CASE WHEN vw.funnel_status = 'uncompleted' THEN 1 ELSE 0 END) / COUNT(w.website_session_id) * 100, 2), '%') AS value
FROM vw_master_session_funnel vw
INNER JOIN website_sessions w ON vw.website_session_id = w.website_session_id

UNION ALL

(SELECT
    CONCAT('Top Drop-Off Page: ', stopped_at_step) AS metric,
    drop_off_page_pct AS value
FROM analysis_funnel_dropoff
LIMIT 3);


-- -----------------------------------------------------------------------------------------------------------
-- COMBINED FUNNEL ANALYSIS SUMMARY
-- merges Entry Lander, UTM Source, and Device Type funnel performance into a single table for easier review

-- ENTRY LANDER
SELECT
    CONCAT('Entry Lander: ', entry_lander) AS metric,
    funnel_status,
    COUNT(funnel_status) AS funnel_status_count,
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2) AS funnel_status_pct,
    CONCAT(ROUND(COUNT(*) / SUM(COUNT(*)) OVER(PARTITION BY funnel_status) * 100, 2), '%') AS funnel_status_pct_fmt
FROM vw_master_session_funnel
GROUP BY entry_lander, funnel_status

UNION ALL

-- UTM SOURCE
(WITH total_per_status AS (
    SELECT 
        funnel_status,
        COUNT(*) AS total_count
    FROM vw_master_session_funnel
    GROUP BY funnel_status
)
SELECT
    CONCAT('UTM Source: ', s.utm_source) AS metric,
    s.funnel_status,
    COUNT(*) AS funnel_status_count,
    ROUND(COUNT(*) / t.total_count * 100, 2) AS funnel_status_pct,
    CONCAT(ROUND(COUNT(*) / t.total_count * 100, 2), '%') AS funnel_status_pct_fmt
FROM vw_master_session_funnel s
INNER JOIN total_per_status t
    ON s.funnel_status = t.funnel_status
GROUP BY s.utm_source, s.funnel_status, t.total_count)

UNION ALL

-- DEVICE TYPE
SELECT
    CONCAT('Device Type: ', device_type) AS metric,
    funnel_status,
    funnel_status_count,
    ROUND(funnel_status_count / SUM(funnel_status_count) OVER(PARTITION BY funnel_status) * 100, 2) AS funnel_status_pct,
    CONCAT(ROUND(funnel_status_count / SUM(funnel_status_count) OVER(PARTITION BY funnel_status) * 100, 2), '%') AS funnel_status_pct_fmt
FROM (
    SELECT
        device_type,
        funnel_status,
        COUNT(*) AS funnel_status_count
    FROM vw_master_session_funnel
    GROUP BY device_type, funnel_status
) AS sub
-- ORDER BY funnel_status, funnel_status_pct DESC
;



-- CROSS ANALYSIS: UTM SOURCE X DEVICE TYPE X FUNNEL STATUS
-- calculates funnel completion percentage per combination of traffic source and device

WITH total_per_status AS (
    SELECT 
        funnel_status,
        COUNT(*) AS total_count
    FROM vw_master_session_funnel
    GROUP BY funnel_status
)
SELECT
    s.utm_source,
    s.device_type,
    s.funnel_status,
    COUNT(*) AS funnel_status_count,
    ROUND(COUNT(*) / t.total_count * 100, 2) AS funnel_status_pct,
    CONCAT(ROUND(COUNT(*) / t.total_count * 100, 2), '%') AS funnel_status_pct_fmt
FROM vw_master_session_funnel s
INNER JOIN total_per_status t
    ON s.funnel_status = t.funnel_status
GROUP BY s.utm_source, s.device_type, s.funnel_status, t.total_count
ORDER BY funnel_status_pct DESC
LIMIT 10;





    