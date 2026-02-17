-- ===================================================================================================================== --
-- FUNNEL COMPLETION & PROFIT ANALYSIS BY LANDER
-- Shows number of completed sessions, conversion rate, total profit, and profit share per lander
WITH funnel_agg AS (
    SELECT
        m.entry_lander,
        m.funnel_status,
        COUNT(*) AS status_count,
        SUM(o.price_usd - o.cogs_usd) AS total_profit,
        MIN(w.created_at) AS first_session,
        MAX(w.created_at) AS last_session,
        SUM(COUNT(*)) OVER (PARTITION BY m.entry_lander) AS total_per_lander
    FROM vw_master_session_funnel m
    LEFT JOIN orders o 
        ON m.website_session_id = o.website_session_id
    LEFT JOIN website_sessions w
        ON m.website_session_id = w.website_session_id
    GROUP BY 
        m.entry_lander,
        m.funnel_status
)
SELECT
    entry_lander,
    funnel_status,
    status_count,
    CONCAT(ROUND((status_count / total_per_lander)*100, 2), '%') AS pct_per_lander,
    total_profit,
    CONCAT(ROUND((total_profit / SUM(total_profit) OVER ()) * 100, 2), '%') AS profit_share_pct,
    TIMESTAMPDIFF(MONTH, first_session, last_session) AS months_operativi
FROM funnel_agg
WHERE funnel_status = 'completed'
ORDER BY pct_per_lander DESC;


-- ===================================================================================================================== --
-- FUNNEL COMPLETION & PROFIT ANALYSIS BY DEVICE TYPE
-- Shows number of completed sessions, conversion rate, total profit, and profit share per device type
WITH funnel_counts AS (
    SELECT
        m.device_type,
        m.funnel_status,
        COUNT(*) AS status_count,
        SUM(COUNT(*)) OVER (PARTITION BY m.device_type) AS total_per_device,
        SUM(o.price_usd - o.cogs_usd) AS total_profit
    FROM vw_master_session_funnel m
    LEFT JOIN orders o 
        ON m.website_session_id = o.website_session_id
    GROUP BY 
        m.device_type,
        m.funnel_status
)
SELECT
    device_type,
    funnel_status,
    status_count,
    CONCAT(ROUND((status_count / total_per_device)*100, 2), '%') AS pct_per_device,
    total_profit,
    CONCAT(ROUND((total_profit / SUM(total_profit) OVER ()) * 100, 2), '%') AS profit_share_pct
FROM funnel_counts
WHERE funnel_status = 'completed'
ORDER BY pct_per_device DESC;



-- ===================================================================================================================== --
-- FUNNEL COMPLETION & PROFIT ANALYSIS BY UTM SOURCE
-- Shows number of completed sessions, conversion rate, total profit, and profit share per utm_source
WITH funnel_counts AS (
    SELECT
        m.utm_source,
        m.funnel_status,
        COUNT(*) AS status_count,
        SUM(COUNT(*)) OVER (PARTITION BY m.utm_source) AS total_per_source,
        SUM(o.price_usd - o.cogs_usd) AS total_profit
    FROM vw_master_session_funnel m
    LEFT JOIN orders o 
        ON m.website_session_id = o.website_session_id
    GROUP BY 
        m.utm_source,
        m.funnel_status
)
SELECT
    utm_source,
    funnel_status,
    status_count,
    CONCAT(ROUND((status_count / total_per_source)*100, 2), '%') AS pct_per_source,
    total_profit,
    CONCAT(ROUND((total_profit / SUM(total_profit) OVER ()) * 100, 2), '%') AS profit_share_pct
FROM funnel_counts
WHERE funnel_status = 'completed'
ORDER BY pct_per_source DESC;

