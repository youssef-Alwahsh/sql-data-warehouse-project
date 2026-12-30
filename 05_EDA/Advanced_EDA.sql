USE DataWareHouse;
GO

/*
===============================================================================
Time-Based Sales Analysis
===============================================================================
*/

-- Summarize annual sales revenue, customer reach, and units sold.
SELECT
    YEAR(order_date) AS sales_year,
    '$' + CONVERT(VARCHAR, CAST(SUM(sales_amount) AS MONEY), 1) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date)
ORDER BY sales_year

-- Summarize sales performance by calendar month.
SELECT
    DATENAME(MONTH, order_date) AS sales_month,
    '$' + CONVERT(VARCHAR, CAST(SUM(sales_amount) AS MONEY), 1) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATENAME(MONTH, order_date), MONTH(order_date)
ORDER BY MONTH(order_date)

-- Summarize sales performance at the month level using a normalized date.
SELECT
    DATETRUNC(MONTH, order_date) AS sales_month,
    '$' + CONVERT(VARCHAR, CAST(SUM(sales_amount) AS MONEY), 1) AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(MONTH, order_date)
ORDER BY DATETRUNC(MONTH, order_date)

/*
===============================================================================
Running Totals and Moving Averages
===============================================================================
*/

-- Calculate cumulative sales across the complete monthly time series.
SELECT
    sales_month,
    '$' + CONVERT(VARCHAR, CAST(total_sales AS MONEY), 1) AS total_sales,
    '$' + CONVERT(VARCHAR, CAST(SUM(total_sales) OVER (ORDER BY sales_month) AS MONEY), 1) AS running_total_sales
FROM (
    SELECT
        DATETRUNC(MONTH, order_date) AS sales_month,
        SUM(sales_amount) AS total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(MONTH, order_date)
) t

-- Restart the cumulative sales calculation at the beginning of each year.
SELECT
    sales_month,
    '$' + CONVERT(VARCHAR, CAST(total_sales AS MONEY), 1) AS total_sales,
    '$' + CONVERT(VARCHAR, CAST(SUM(total_sales) OVER (PARTITION BY YEAR(sales_month) ORDER BY sales_month) AS MONEY), 1) AS running_total_sales
FROM (
    SELECT
        DATETRUNC(MONTH, order_date) AS sales_month,
        SUM(sales_amount) AS total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(MONTH, order_date)
) t

-- Calculate the cumulative monthly average product price over time.
SELECT
    sales_month,
    '$' + CONVERT(VARCHAR, CAST(avg_price AS MONEY), 1) AS total_sales,
    '$' + CONVERT(VARCHAR, CAST(AVG(avg_price) OVER (ORDER BY sales_month) AS MONEY), 1) AS running_total_sales
FROM (
    SELECT
        DATETRUNC(MONTH, order_date) AS sales_month,
        AVG(price) AS avg_price
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATETRUNC(MONTH, order_date)
) t

/*
===============================================================================
Year-over-Year and Comparative Analysis
===============================================================================
*/

-- Compare yearly product sales with the prior year and the product's average.
WITH yearly_sales AS (
    SELECT
        YEAR(fs.order_date) AS [year],
        dp.product_name,
        SUM(fs.sales_amount) AS sales,
        LAG(SUM(fs.sales_amount)) OVER (PARTITION BY dp.product_name ORDER BY YEAR(fs.order_date)) AS prev_sales
    FROM gold.fact_sales fs
    LEFT JOIN gold.dim_products dp
    ON dp.product_key = fs.product_key
    WHERE fs.order_date IS NOT NULL
    GROUP BY YEAR(fs.order_date), dp.product_name
)
SELECT
    [year],
    product_name,
    '$' + CONVERT(VARCHAR, CAST(sales AS MONEY), 1) AS sales,
    '$' + CONVERT(VARCHAR, CAST(prev_sales AS MONEY), 1) AS prev_sales,
    '$' + CONVERT(VARCHAR, CAST(AVG(sales) OVER (PARTITION BY product_name) AS MONEY), 1) AS avg_sales
FROM yearly_sales

/*
===============================================================================
Revenue Contribution and Product Segmentation
===============================================================================
*/

-- Measure each category's contribution to total revenue.
SELECT
    dp.category,
    '$' + CONVERT(VARCHAR, CAST(SUM(fs.sales_amount) AS MONEY), 1) AS total_sales,
    FORMAT(SUM(fs.sales_amount) * 1.0 / SUM(SUM(fs.sales_amount)) OVER(), 'p') AS sales_perc
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products dp
ON fs.product_key = dp.product_key
GROUP BY dp.category
ORDER BY SUM(fs.sales_amount) DESC

-- Group products into cost ranges and count the products in each range.
SELECT
    price_category,
    COUNT(*) AS products
FROM (
    SELECT
        CASE
            WHEN product_cost < 200 THEN 'LOWE COST'
            WHEN product_cost < 800 THEN 'MEDIUM COST'
            ELSE 'HEIGH COST'
        END AS price_category
    FROM gold.dim_products
) t
GROUP BY price_category
ORDER BY products DESC;
GO

/*
===============================================================================
Customer Reporting View
===============================================================================
*/

-- This view summarizes customer lifetime activity, sales, and engagement.
IF OBJECT_ID('gold.report_customers', 'V') IS NOT NULL
    DROP VIEW gold.report_customers
GO

CREATE VIEW gold.report_customers AS
-- Calculate average order value at the customer level.
WITH cte_avg_order_value AS (
    SELECT
        customer_key,
        '$' + CONVERT(VARCHAR, CAST(AVG(order_value) AS MONEY), 1) AS avg_order_value
    FROM (
        SELECT
            customer_key,
            order_number,
            SUM(sales_amount) AS order_value
        FROM gold.fact_sales
        GROUP BY customer_key, order_number
    ) t
    GROUP BY customer_key
),
cte_avg_monthly_sales AS (
    -- Calculate average monthly sales at the customer level.
    SELECT
        customer_key,
        '$' + CONVERT(VARCHAR, CAST(AVG(monthly_sales) AS MONEY), 1) AS avg_monthly_sales
    FROM (
        SELECT
            customer_key,
            DATETRUNC(MONTH, order_date) AS order_month,
            SUM(sales_amount) AS monthly_sales
        FROM gold.fact_sales
        GROUP BY customer_key, DATETRUNC(MONTH, order_date)
    ) t
    GROUP BY customer_key
),
cte_main_query AS (
    SELECT
        dc.customer_key,
        CONCAT(dc.first_name, ' ', dc.last_name) AS customer_name,
        DATEDIFF(YEAR, dc.birth_date, GETDATE()) AS customer_age,

        -- Classify customers using purchase lifespan and total sales.
        CASE
            WHEN DATEDIFF(MONTH, MIN(fs.order_date), MAX(fs.order_date)) >= 12 AND SUM(fs.sales_amount) > 5000 THEN 'VIP'
            WHEN DATEDIFF(MONTH, MIN(fs.order_date), MAX(fs.order_date)) >= 12 THEN 'Regular'
            ELSE 'NEW'
        END AS customer_category,

        COUNT(DISTINCT fs.order_number) AS total_orders,
        SUM(fs.sales_amount) AS total_sales,
        SUM(fs.quantity) AS total_quantity,
        COUNT(DISTINCT fs.product_key) AS total_products,
        DATEDIFF(MONTH, MIN(fs.order_date), MAX(fs.order_date)) AS lifespan_month,

        DATEDIFF(MONTH, MAX(fs.order_date), GETDATE()) AS months_since_last_order

    FROM gold.fact_sales fs
    LEFT JOIN gold.dim_customers dc
    ON fs.customer_key = dc.customer_key
    GROUP BY dc.customer_key, CONCAT(dc.first_name, ' ', dc.last_name), DATEDIFF(YEAR, dc.birth_date, GETDATE())
)
SELECT
    mq.customer_name,
    mq.customer_age,

    mq.customer_category,

    mq.total_orders,
    '$' + CONVERT(VARCHAR, CAST(mq.total_sales AS MONEY), 1) AS total_sales,
    mq.total_quantity,
    mq.total_products,
    mq.lifespan_month,

    mq.months_since_last_order,
    ov.avg_order_value,
    ms.avg_monthly_sales

FROM cte_main_query AS mq
LEFT JOIN cte_avg_monthly_sales ms
ON mq.customer_key = ms.customer_key
LEFT JOIN cte_avg_order_value ov
ON mq.customer_key = ov.customer_key;

GO

/*
===============================================================================
Product Reporting View
===============================================================================
*/

-- This view summarizes product sales activity, lifecycle, and revenue performance.
IF OBJECT_ID('gold.report_products', 'V') IS NOT NULL
    DROP VIEW gold.report_products;
GO

CREATE VIEW gold.report_products AS
-- Calculate average order value at the product level.
WITH cte_avg_order_value AS (
    SELECT
        product_key,
        '$' + CONVERT(VARCHAR, CAST(AVG(order_value) AS MONEY), 1) AS avg_order_value
    FROM(
        SELECT
            product_key,
            SUM(sales_amount) AS order_value
        FROM gold.fact_sales
        GROUP BY product_key, order_number
    ) t
    GROUP BY product_key
),
cte_avg_monthly_sales AS (
    -- Calculate average monthly sales at the product level.
    SELECT
        product_key,
        '$' + CONVERT(VARCHAR, CAST(AVG(monthly_sales) AS MONEY), 1) AS avg_monthly_sales
    FROM(
        SELECT
            product_key,
            SUM(sales_amount) AS monthly_sales
        FROM gold.fact_sales
        GROUP BY product_key, DATETRUNC(MONTH, order_date)
    ) t
    GROUP BY product_key
),
cte_base_products AS (
    -- Join product attributes to sales facts for the entity-level report.
    SELECT
        dp.product_key,
        dp.product_name,
        dp.category,
        dp.subcategory,
        dp.product_cost,

        fs.sales_amount,
        fs.quantity,
        fs.order_number,
        fs.customer_key,
        fs.order_date

    FROM gold.fact_sales fs
    LEFT JOIN gold.dim_products dp
    ON fs.product_key = dp.product_key
),
cte_main_query AS (
    SELECT
            product_key,
            product_name,
            category,
            subcategory,
            product_cost,

        COUNT(DISTINCT order_number) AS total_orders,
        SUM(sales_amount) AS total_sales,
        SUM(quantity) AS total_quantity,
        COUNT(DISTINCT customer_key) AS total_customers,
        DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan_month,

        DATEDIFF(MONTH, MAX(order_date), GETDATE()) AS months_since_last_sale

    FROM cte_base_products
    GROUP BY product_key, product_name, category, subcategory, product_cost
)
SELECT
    mq.product_name,
    mq.category,
    mq.subcategory,
    mq.product_cost,

    -- Classify product revenue performance using the established thresholds.
    CASE
        WHEN total_sales < 10000 THEN 'Low-Performance'
        WHEN total_sales < 50000 THEN 'Mid-Range'
        ELSE 'High-Performance'
    END AS price_category,

    mq.total_orders,
    '$' + CONVERT(VARCHAR, CAST(mq.total_sales AS MONEY), 1) AS total_sales,
    mq.total_quantity,
    mq.total_customers,
    mq.lifespan_month,

    mq.months_since_last_sale,
    ov.avg_order_value,
    ms.avg_monthly_sales

FROM cte_main_query AS mq
LEFT JOIN cte_avg_monthly_sales ms
ON mq.product_key = ms.product_key
LEFT JOIN cte_avg_order_value ov
ON mq.product_key = ov.product_key;

GO

-- Preview the completed product report.
SELECT * FROM gold.report_products
