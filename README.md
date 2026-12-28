# Olist Brazilian E-Commerce SQL Analysis

A portfolio project analyzing real-world e-commerce data from the **Olist Brazilian E-Commerce** dataset using **Microsoft SQL Server (T-SQL)**. This project focuses on monthly revenue growth trends, product category performance, and RFM customer segmentation to uncover actionable business insights.

---

## Project Overview & Tools
* **Database:** SQL Server Express (`EcommercePortfolioDB`)
* **IDE:** SQL Server Management Studio (SSMS 22)
* **Dataset:** Olist Brazilian E-Commerce Public Dataset (Kaggle) — 5 core tables loaded into staging (`stg_customers`, `stg_orders`, `stg_order_items_`, `stg_products`, `stg_product_category_name_translation`) totaling 99,441 orders/customers, 112,650 order items, and 32,951 products.
* **T-SQL Skills Demonstrated:** CTEs (`WITH`), Window Functions (`LAG`, `NTILE`, `SUM() OVER()`), `DATEDIFF`, `FORMAT`, `COALESCE`, `NULLIF`, explicit type casting (`DECIMAL`, `DATETIME2`), multi-table `JOIN`s, and conditional segmentation (`CASE WHEN`).

---

## Key Analyses & Insights

### 1. Monthly Revenue & Month-over-Month (MoM) Growth
* **Script:** [`sql analysis/monthly revenue trend.sql`](./sql%20analysis/monthly%20revenue%20trend.sql)
* **Key Findings:**
  * **Black Friday Peak:** November 2017 (`2017-11`) surged **+53.55% MoM** to **R$ 1,153,364.20** in gross revenue across **7,289** delivered orders, followed by a post-holiday dip of **-26.90%** in December.
  * **2018 Stability:** From January through August 2018, monthly gross revenue held steady between **R$ 966k and R$ 1.13M**, peaking in April 2018 at **R$ 1,132,878.93**.

![Monthly Revenue Trends Results](./screenshots/monthly%20trends%20results.png)

---

### 2. Top 10 Product Categories (English Translated)
* **Script:** [`sql analysis/Top 10 Product Categories.sql`](./sql%20analysis/Top%2010%20Product%20Categories.sql)
* **Key Findings:**
  * **Revenue Leader:** `health_beauty` ranked #1 at **R$ 1,412,089.53** (**9.16%** of total revenue) across 8,647 orders.
  * **High-Ticket vs. High-Volume:** `watches_gifts` placed #2 (**R$ 1,264,333.12**, **8.20%**) from only **5,495 orders**, while `bed_bath_table` led in volume (**9,272 orders**, **10,953 items sold**) and ranked #3 (**R$ 1,225,209.26**, **7.95%**).
  * **Diversification:** The top 10 categories collectively generate **66.31%** of total delivered revenue.

![Top 10 Product Categories Results](./screenshots/top%2010%20product%20category%20.png)

---

### 3. RFM Customer Segmentation
* **Script:** [`sql analysis/RFM Customer Segmentation.sql`](./sql%20analysis/RFM%20Customer%20Segmentation.sql)
* **Methodology:** Grouped by `customer_unique_id` (since Olist generates a new `customer_id` per order), scored 1–5 on Recency, Frequency, and Monetary value, and classified into 7 actionable segments.
* **Key Findings:**
  * **Retention Opportunity:** Only **3.00%** of customers are repeat buyers (`Repeat Customers`: **1.95%**, `Champions`: **1.05%**), while **97%** made a single purchase.
  * **Top Revenue Segments:**
    * **`High-Value Recent`** (14,410 customers, **15.44%**) drove **R$ 4,352,206.67** (avg. **R$ 302.03**, last order **91.9 days** ago) — prime targets for second-purchase campaigns.
    * **`At-Risk High Spend`** (13,780 customers, **14.76%**) represent **R$ 4,240,869.10** (avg. **R$ 307.76**, last order **394.3 days** ago) — high priority for win-back offers.
  * **Core Loyalists:** `Champions` (984 customers) average **2.18 orders** and the highest spend per customer (**R$ 372.61**).

![RFM Customer Segmentation Results](./screenshots/rfm%20customer%20segmentation.png)

---

## Business Recommendations
1. **Launch Post-Purchase Retention Flows:** Target `High-Value Recent` customers (~90 days post-order) with personalized incentives to drive a second purchase and grow the repeat buyer rate above 3%.
2. **Deploy Win-Back Campaigns:** Re-engage `At-Risk High Spend` customers with targeted discounts or bundle offers to protect over **R$ 4.2M** in historical revenue value.
3. **Prepare Inventory & Logistics Ahead of Q4:** Align seller capacity and freight operations before November to capitalize on Black Friday demand spikes (+53.55% MoM).

---

## How to Reproduce
1. Download the **Olist Brazilian E-Commerce** dataset from Kaggle.
2. Import the 5 core CSVs (`customers`, `orders`, `order_items`, `products`, `product_category_name_translation`) into SQL Server as staging tables (`stg_`).
3. Run the scripts inside the [`sql analysis/`](./sql%20analysis) folder in SSMS.
