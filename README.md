# Ecommerce Funnel and Profit Analysis

## Overview

This project is a comprehensive **SQL-based analysis** of a toy store e-commerce dataset. The goal of the analysis was to explore user behavior, funnel performance, and profit metrics, providing actionable insights for business decisions.

The workflow included **exploratory data analysis (EDA), aggregation, and profit/funnel analysis** using SQL.

---

## Dataset

The analysis is based on the **Toy Store E-commerce Database**, which can be downloaded from Maven Analytics:

https://mavenanalytics.io/data-playground/toy-store-e-commerce-database

The dataset contains information on:

- Website sessions
- Website pageviews -> user interactions
- Orders
- Products 

---

## Workflow

### 1. Exploratory Data Analysis (EDA)

- Initial exploration of sales, sessions, and user behavior.
- Checked for missing values, data types, and general distributions.
- Identified trends and patterns to guide further analysis.

### 2. Funnel & Master Analysis

- Computed **conversion rates, bounce rates, and drop-off metrics** at page and session levels.
- Analyzed **performance per entry lander, device type, and UTM source**.
- Created metrics to identify top-performing pages and bottlenecks in the funnel.

### 3. Profit Analysis

- Calculated **profit per product, lander, device type, and UTM source**.
- Computed **profit share percentages** relative to total profit.
- Integrated funnel completion metrics to link **conversion to revenue**.

**Example SQL query:**

```sql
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
```

---

## Tools and Technologies Used

| Step | Tool/Technology |
|------|----------------|
| Data aggregation & analysis | SQL (MySQL) |
| Dataset source | Maven Analytics |

---

## Repository Structure

```text
Ecommerce Funnel and Profit Analysis/
├── sql_code/                 # Script SQL per EDA, funnel e profit analysis
└── README.md
```

---

## How to Reproduce

1. Download the dataset from Maven Analytics.
2. Load it into a SQL database.
3. Run the SQL scripts in `sql_code/` to prepare aggregated tables and views.
4. Use the results to perform funnel and profit analyses.

---

## License

- The dataset is from Maven Analytics under its usage terms.  
- This project is intended for **educational and portfolio purposes only**.


