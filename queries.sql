-- ============================================================
--  ServeTime Analytics — SQL Query Library
--  Database: PostgreSQL (also compatible with SQLite/DuckDB)
--  Author:   Milena Petkova | Portfolio Project 2024
-- ============================================================
-- Tables: bookings, customers, payments, usage_logs
-- ============================================================


-- ────────────────────────────────────────────────────────────
-- Q1: COURT UTILIZATION RATE BY MONTH
--     Business Q: What % of available court hours did we sell?
--     Court open 17 slots/day (06:00–22:00 inclusive)
-- ────────────────────────────────────────────────────────────
WITH calendar AS (
    SELECT
        DATE_TRUNC('month', session_date)          AS month,
        COUNT(DISTINCT session_date) * 17          AS total_available_slots
    FROM bookings
    GROUP BY 1
),
completed AS (
    SELECT
        DATE_TRUNC('month', session_date)          AS month,
        COUNT(*)                                   AS completed_bookings
    FROM bookings
    WHERE status = 'Completed'
    GROUP BY 1
)
SELECT
    TO_CHAR(c.month, 'Mon YYYY')                   AS month,
    c.total_available_slots,
    co.completed_bookings,
    ROUND(co.completed_bookings * 100.0
          / c.total_available_slots, 1)            AS utilization_rate_pct
FROM calendar c
JOIN completed co USING (month)
ORDER BY c.month;

-- Expected insight: Utilization rises from ~45% in Jan to ~65%+ in Jun


-- ────────────────────────────────────────────────────────────
-- Q2: REVENUE BY TIME SLOT (HOUR OF DAY)
--     Business Q: Which hours generate the most revenue?
--                 Use for dynamic pricing calibration.
-- ────────────────────────────────────────────────────────────
SELECT
    b.session_slot                                 AS hour_slot,
    b.slot_category,
    COUNT(*)                                       AS total_bookings,
    ROUND(AVG(p.amount_eur), 2)                    AS avg_price_eur,
    ROUND(SUM(p.net_revenue_eur), 2)               AS total_net_revenue_eur,
    ROUND(SUM(p.net_revenue_eur) * 100.0
          / SUM(SUM(p.net_revenue_eur)) OVER (), 1) AS revenue_share_pct
FROM bookings b
JOIN payments p USING (booking_id)
WHERE b.status = 'Completed'
GROUP BY 1, 2
ORDER BY total_net_revenue_eur DESC;


-- ────────────────────────────────────────────────────────────
-- Q3: PEAK HOURS HEATMAP — Bookings by Day × Hour
--     Business Q: When is demand highest? Guide marketing.
-- ────────────────────────────────────────────────────────────
SELECT
    weekday,
    session_slot                                   AS hour,
    COUNT(*)                                       AS bookings,
    ROUND(COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY weekday), 1) AS pct_of_day_bookings,
    ROUND(AVG(dynamic_multiplier), 3)             AS avg_dynamic_mult
FROM bookings
WHERE status IN ('Completed', 'No-Show')
GROUP BY 1, 2
ORDER BY
    CASE weekday
        WHEN 'Monday'    THEN 1 WHEN 'Tuesday'   THEN 2
        WHEN 'Wednesday' THEN 3 WHEN 'Thursday'  THEN 4
        WHEN 'Friday'    THEN 5 WHEN 'Saturday'  THEN 6
        WHEN 'Sunday'    THEN 7
    END,
    session_slot;


-- ────────────────────────────────────────────────────────────
-- Q4: CUSTOMER RETENTION — Cohort Analysis (Monthly)
--     Business Q: Of customers who first booked in month X,
--                 how many returned in subsequent months?
-- ────────────────────────────────────────────────────────────
WITH first_booking AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(session_date))     AS cohort_month
    FROM bookings
    WHERE status = 'Completed'
    GROUP BY 1
),
monthly_activity AS (
    SELECT
        b.customer_id,
        DATE_TRUNC('month', b.session_date)        AS activity_month
    FROM bookings b
    WHERE b.status = 'Completed'
    GROUP BY 1, 2
)
SELECT
    TO_CHAR(f.cohort_month, 'Mon YYYY')            AS cohort,
    COUNT(DISTINCT f.customer_id)                  AS cohort_size,
    -- Month 0 is always 100%
    COUNT(DISTINCT CASE
        WHEN m.activity_month = f.cohort_month THEN f.customer_id END) AS m0,
    COUNT(DISTINCT CASE
        WHEN m.activity_month = f.cohort_month + INTERVAL '1 month'
        THEN f.customer_id END)                    AS m1,
    COUNT(DISTINCT CASE
        WHEN m.activity_month = f.cohort_month + INTERVAL '2 months'
        THEN f.customer_id END)                    AS m2,
    COUNT(DISTINCT CASE
        WHEN m.activity_month = f.cohort_month + INTERVAL '3 months'
        THEN f.customer_id END)                    AS m3
FROM first_booking f
LEFT JOIN monthly_activity m USING (customer_id)
GROUP BY 1, f.cohort_month
ORDER BY f.cohort_month;


-- ────────────────────────────────────────────────────────────
-- Q5: RFM SEGMENTATION
--     Business Q: Who are our best vs at-risk customers?
--     R = Recency (days since last booking)
--     F = Frequency (total completed bookings)
--     M = Monetary (total spend EUR)
-- ────────────────────────────────────────────────────────────
WITH rfm_raw AS (
    SELECT
        b.customer_id,
        c.segment                                  AS self_reported_segment,
        MAX(b.session_date)                        AS last_booking_date,
        DATE '2024-07-01' - MAX(b.session_date)    AS recency_days,
        COUNT(b.booking_id)                        AS frequency,
        COALESCE(SUM(p.amount_eur), 0)             AS monetary_eur
    FROM bookings b
    JOIN customers c USING (customer_id)
    LEFT JOIN payments p USING (booking_id)
    WHERE b.status = 'Completed'
    GROUP BY 1, 2
),
rfm_scored AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days DESC)  AS r_score,  -- lower days = higher score
        NTILE(5) OVER (ORDER BY frequency)          AS f_score,
        NTILE(5) OVER (ORDER BY monetary_eur)       AS m_score
    FROM rfm_raw
),
rfm_labeled AS (
    SELECT *,
        CONCAT(r_score, f_score, m_score)           AS rfm_cell,
        (r_score + f_score + m_score)               AS total_rfm_score,
        CASE
            WHEN r_score >= 4 AND f_score >= 4      THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3      THEN 'Loyal Customers'
            WHEN r_score >= 4 AND f_score <= 2      THEN 'New Customers'
            WHEN r_score >= 3 AND f_score <= 2      THEN 'Promising'
            WHEN r_score <= 2 AND f_score >= 3      THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2      THEN 'Lost / Hibernating'
            ELSE 'Needs Attention'
        END                                         AS rfm_label
    FROM rfm_scored
)
SELECT
    rfm_label,
    COUNT(*)                                        AS customer_count,
    ROUND(AVG(recency_days), 0)                     AS avg_recency_days,
    ROUND(AVG(frequency), 1)                        AS avg_frequency,
    ROUND(AVG(monetary_eur), 2)                     AS avg_spend_eur,
    ROUND(SUM(monetary_eur), 2)                     AS total_revenue_eur
FROM rfm_labeled
GROUP BY 1
ORDER BY total_revenue_eur DESC;


-- ────────────────────────────────────────────────────────────
-- Q6: NO-SHOW & CANCELLATION ANALYSIS
--     Business Q: What's the true revenue loss from no-shows?
--                 Which segments / slots drive the most loss?
-- ────────────────────────────────────────────────────────────
SELECT
    customer_segment,
    slot_category,
    COUNT(*) FILTER (WHERE status = 'Completed')   AS completed,
    COUNT(*) FILTER (WHERE status = 'No-Show')     AS no_shows,
    COUNT(*) FILTER (WHERE status = 'Cancelled')   AS cancellations,
    ROUND(COUNT(*) FILTER (WHERE status = 'No-Show') * 100.0
          / NULLIF(COUNT(*), 0), 1)                AS no_show_rate_pct,
    ROUND(COUNT(*) FILTER (WHERE status = 'Cancelled') * 100.0
          / NULLIF(COUNT(*), 0), 1)                AS cancel_rate_pct,
    -- Revenue lost: no-shows were paid but didn't show; still lost opportunity
    ROUND(SUM(base_price_eur)
          FILTER (WHERE status = 'No-Show'), 2)    AS revenue_at_risk_eur
FROM bookings
GROUP BY 1, 2
ORDER BY no_show_rate_pct DESC;


-- ────────────────────────────────────────────────────────────
-- Q7: ACQUISITION CHANNEL PERFORMANCE
--     Business Q: Which marketing channel brings the most
--                 revenue per acquired customer? What's CAC?
-- ────────────────────────────────────────────────────────────
WITH channel_revenue AS (
    SELECT
        c.acquisition_channel,
        COUNT(DISTINCT c.customer_id)              AS total_customers,
        COUNT(b.booking_id)
            FILTER (WHERE b.status='Completed')    AS completed_bookings,
        ROUND(SUM(p.net_revenue_eur), 2)           AS total_net_revenue_eur
    FROM customers c
    LEFT JOIN bookings b USING (customer_id)
    LEFT JOIN payments p USING (booking_id)
    GROUP BY 1
)
SELECT
    acquisition_channel,
    total_customers,
    completed_bookings,
    total_net_revenue_eur,
    ROUND(total_net_revenue_eur
          / NULLIF(total_customers, 0), 2)         AS revenue_per_customer_eur,
    ROUND(CAST(completed_bookings AS FLOAT)
          / NULLIF(total_customers, 0), 2)         AS avg_bookings_per_customer,
    -- Assumed cost-per-acquisition benchmarks for Athens (EUR)
    CASE acquisition_channel
        WHEN 'Google Ads'       THEN 12.00
        WHEN 'Instagram'        THEN 8.50
        WHEN 'Facebook Ads'     THEN 9.00
        WHEN 'Word of Mouth'    THEN 0.00
        WHEN 'Referral Program' THEN 5.00
        WHEN 'Walk-in/Local'    THEN 2.00
    END                                            AS estimated_cac_eur,
    ROUND(total_net_revenue_eur / NULLIF(total_customers, 0) -
        CASE acquisition_channel
            WHEN 'Google Ads'       THEN 12.00
            WHEN 'Instagram'        THEN 8.50
            WHEN 'Facebook Ads'     THEN 9.00
            WHEN 'Word of Mouth'    THEN 0.00
            WHEN 'Referral Program' THEN 5.00
            WHEN 'Walk-in/Local'    THEN 2.00
        END, 2)                                    AS net_ltv_after_cac_eur
FROM channel_revenue
ORDER BY net_ltv_after_cac_eur DESC;


-- ────────────────────────────────────────────────────────────
-- Q8: DYNAMIC PRICING IMPACT ANALYSIS
--     Business Q: Are premium-priced slots actually reducing
--                 bookings? Elasticity check.
-- ────────────────────────────────────────────────────────────
SELECT
    slot_category,
    CASE
        WHEN dynamic_multiplier < 0.95  THEN 'Discounted (<0.95x)'
        WHEN dynamic_multiplier < 1.05  THEN 'Base Rate (0.95–1.05x)'
        WHEN dynamic_multiplier < 1.15  THEN 'Slight Premium (1.05–1.15x)'
        ELSE                                 'High Premium (>1.15x)'
    END                                            AS pricing_band,
    COUNT(*)                                       AS bookings,
    ROUND(AVG(final_price_eur), 2)                 AS avg_price_charged_eur,
    ROUND(AVG(dynamic_multiplier), 3)              AS avg_multiplier,
    COUNT(*) FILTER (WHERE status = 'No-Show')     AS no_shows,
    ROUND(COUNT(*) FILTER (WHERE status = 'No-Show')
          * 100.0 / NULLIF(COUNT(*), 0), 1)        AS no_show_rate_pct
FROM bookings
WHERE status != 'Cancelled'
GROUP BY 1, 2
ORDER BY slot_category, avg_multiplier;


-- ────────────────────────────────────────────────────────────
-- Q9: MONTHLY REVENUE & GROWTH TRENDS
--     Business Q: Are we growing? What's MoM growth?
-- ────────────────────────────────────────────────────────────
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', p.payment_date)         AS month,
        COUNT(DISTINCT b.customer_id)               AS unique_customers,
        COUNT(b.booking_id)                         AS completed_sessions,
        ROUND(SUM(p.amount_eur), 2)                 AS gross_revenue_eur,
        ROUND(SUM(p.net_revenue_eur), 2)            AS net_revenue_eur,
        ROUND(AVG(p.amount_eur), 2)                 AS avg_booking_value_eur,
        COUNT(DISTINCT b.customer_id)
            FILTER (WHERE b.is_repeat_customer = TRUE) AS returning_customers
    FROM payments p
    JOIN bookings b USING (booking_id)
    WHERE b.status = 'Completed'
    GROUP BY 1
)
SELECT
    TO_CHAR(month, 'Mon YYYY')                      AS month,
    unique_customers,
    completed_sessions,
    gross_revenue_eur,
    net_revenue_eur,
    avg_booking_value_eur,
    returning_customers,
    ROUND(returning_customers * 100.0
          / NULLIF(unique_customers, 0), 1)         AS retention_rate_pct,
    ROUND((net_revenue_eur - LAG(net_revenue_eur)
        OVER (ORDER BY month)) * 100.0
        / NULLIF(LAG(net_revenue_eur) OVER (ORDER BY month), 0), 1)
                                                    AS mom_growth_pct
FROM monthly
ORDER BY month;


-- ────────────────────────────────────────────────────────────
-- Q10: CUSTOMER LIFETIME VALUE (SIMPLE CLV) + CHURN FLAG
--      Business Q: Identify high-CLV customers and flag those
--                  inactive for 30+ days (churn risk).
-- ────────────────────────────────────────────────────────────
WITH customer_stats AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name         AS full_name,
        c.segment,
        c.acquisition_channel,
        c.registration_date,
        COUNT(b.booking_id)
            FILTER (WHERE b.status='Completed')     AS total_sessions,
        ROUND(SUM(p.net_revenue_eur), 2)            AS lifetime_revenue_eur,
        MIN(b.session_date)                         AS first_session,
        MAX(b.session_date)                         AS last_session,
        DATE '2024-07-01' - MAX(b.session_date)     AS days_since_last_booking
    FROM customers c
    LEFT JOIN bookings b USING (customer_id)
    LEFT JOIN payments p USING (booking_id)
    GROUP BY 1, 2, 3, 4, 5
)
SELECT
    customer_id,
    full_name,
    segment,
    acquisition_channel,
    total_sessions,
    lifetime_revenue_eur,
    first_session,
    last_session,
    days_since_last_booking,
    -- Simple CLV: annualise based on 6-month window
    ROUND(lifetime_revenue_eur * 2, 2)             AS projected_annual_clv_eur,
    -- Churn flag: inactive 30+ days (adjust threshold per segment)
    CASE
        WHEN days_since_last_booking > 30
         AND segment = 'Pro Trainee'    THEN 'High Risk Churn'
        WHEN days_since_last_booking > 45
         AND segment = 'Enthusiast'     THEN 'High Risk Churn'
        WHEN days_since_last_booking > 60
         AND segment = 'Regular'        THEN 'At Risk'
        WHEN days_since_last_booking > 90 THEN 'Churned'
        ELSE 'Active'
    END                                            AS churn_status,
    -- CLV tier
    CASE
        WHEN lifetime_revenue_eur >= 200 THEN 'Platinum'
        WHEN lifetime_revenue_eur >= 100 THEN 'Gold'
        WHEN lifetime_revenue_eur >= 50  THEN 'Silver'
        ELSE 'Bronze'
    END                                            AS clv_tier
FROM customer_stats
ORDER BY lifetime_revenue_eur DESC;
