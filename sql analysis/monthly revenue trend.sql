USE EcommercePortfolioDB;
GO

WITH monthly_sales AS (
    SELECT
        FORMAT(CAST(o.order_purchase_timestamp AS DATETIME2), 'yyyy-MM') AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(CAST(oi.price AS DECIMAL(12, 2))) AS item_revenue,
        SUM(CAST(oi.freight_value AS DECIMAL(12, 2))) AS freight_revenue,
        SUM(CAST(oi.price AS DECIMAL(12, 2)) + CAST(oi.freight_value AS DECIMAL(12, 2))) AS gross_revenue
    FROM dbo.stg_orders o
    JOIN dbo.stg_order_items_ oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
    GROUP BY FORMAT(CAST(o.order_purchase_timestamp AS DATETIME2), 'yyyy-MM')
)
SELECT
    sales_month,
    total_orders,
    item_revenue,
    freight_revenue,
    gross_revenue,
    LAG(gross_revenue) OVER (ORDER BY sales_month) AS prev_month_revenue,
    CAST(
        (gross_revenue - LAG(gross_revenue) OVER (ORDER BY sales_month))
        * 100.0
        / NULLIF(LAG(gross_revenue) OVER (ORDER BY sales_month), 0)
        AS DECIMAL(12, 2)
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY sales_month;
