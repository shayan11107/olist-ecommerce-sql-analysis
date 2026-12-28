USE EcommercePortfolioDB;
GO

WITH category_sales AS (
    SELECT
        COALESCE(t.column2, p.product_category_name, 'uncategorized') AS category_english,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(oi.order_item_id) AS items_sold,
        SUM(CAST(oi.price AS DECIMAL(12, 2))) AS item_revenue,
        SUM(CAST(oi.freight_value AS DECIMAL(12, 2))) AS freight_revenue,
        SUM(CAST(oi.price AS DECIMAL(12, 2)) + CAST(oi.freight_value AS DECIMAL(12, 2))) AS gross_revenue
    FROM dbo.stg_order_items_ oi
    JOIN dbo.stg_orders o
        ON oi.order_id = o.order_id
    LEFT JOIN dbo.stg_products p
        ON oi.product_id = p.product_id
    LEFT JOIN dbo.stg_product_category_name_translation t
        ON p.product_category_name = t.column1
    WHERE o.order_status = 'delivered'
    GROUP BY COALESCE(t.column2, p.product_category_name, 'uncategorized')
)
SELECT TOP 10
    category_english,
    total_orders,
    items_sold,
    item_revenue,
    freight_revenue,
    gross_revenue,
    CAST(gross_revenue * 100.0 / SUM(gross_revenue) OVER () AS DECIMAL(5, 2)) AS pct_of_total_revenue
FROM category_sales
ORDER BY gross_revenue DESC;
