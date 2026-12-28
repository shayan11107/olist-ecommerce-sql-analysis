USE EcommercePortfolioDB;
GO

WITH reference_date AS (
    -- Use 1 day after the latest delivered order as the analysis snapshot date
    SELECT DATEADD(DAY, 1, MAX(CAST(order_purchase_timestamp AS DATETIME2))) AS snap_date
    FROM dbo.stg_orders
    WHERE order_status = 'delivered'
),
customer_rfm AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(DAY, MAX(CAST(o.order_purchase_timestamp AS DATETIME2)), r.snap_date) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(CAST(oi.price AS DECIMAL(12, 2)) + CAST(oi.freight_value AS DECIMAL(12, 2))) AS monetary
    FROM dbo.stg_customers c
    JOIN dbo.stg_orders o
        ON c.customer_id = o.customer_id
    JOIN dbo.stg_order_items_ oi
        ON o.order_id = oi.order_id
    CROSS JOIN reference_date r
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
    GROUP BY c.customer_unique_id, r.snap_date
),
rfm_scores AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,   -- 5 = most recent
        CASE
            WHEN frequency >= 3 THEN 5
            WHEN frequency = 2  THEN 4
            ELSE 2                                              -- Olist is mostly 1-time buyers
        END AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score        -- 5 = highest spend
    FROM customer_rfm
),
rfm_segments AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN f_score >= 4 THEN 'Repeat Customers'
            WHEN r_score >= 4 AND m_score >= 4 THEN 'High-Value Recent'
            WHEN r_score >= 4 THEN 'Recent Customers'
            WHEN r_score <= 2 AND m_score >= 4 THEN 'At-Risk High Spend'
            WHEN r_score <= 2 THEN 'Hibernating / Lost'
            ELSE 'Needs Attention'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*) AS customer_count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)) AS pct_of_customers,
    CAST(AVG(CAST(recency_days AS FLOAT)) AS DECIMAL(6, 1)) AS avg_recency_days,
    CAST(AVG(CAST(frequency AS FLOAT)) AS DECIMAL(4, 2)) AS avg_orders,
    CAST(AVG(monetary) AS DECIMAL(10, 2)) AS avg_monetary,
    SUM(monetary) AS total_segment_revenue
FROM rfm_segments
GROUP BY segment
ORDER BY total_segment_revenue DESC;
