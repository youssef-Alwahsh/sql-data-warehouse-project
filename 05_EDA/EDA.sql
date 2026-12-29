USE DataWareHouse;
GO

/*
===============================================================================
Database Exploration
===============================================================================
*/

-- Review the tables and views available in the data warehouse.
SELECT * FROM INFORMATION_SCHEMA.TABLES

-- Review the columns and metadata exposed across data warehouse objects.
SELECT * FROM INFORMATION_SCHEMA.COLUMNS

/*
===============================================================================
Dimension and Dataset Exploration
===============================================================================
*/

-- Identify the distinct customer countries represented in the dimension.
SELECT DISTINCT
    country
FROM gold.dim_customers

-- Review the product hierarchy and names within each category.
SELECT DISTINCT
    category,
    subcategory,
    product_name
FROM gold.dim_products
ORDER BY category, subcategory, product_name

/*
===============================================================================
Date Range and Customer Demographics
===============================================================================
*/

-- Determine the sales period and the span of available sales history.
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    DATEDIFF(YEAR, MIN(order_date), MAX(order_date)) AS years_of_sales
FROM gold.fact_sales

-- Calculate the youngest and oldest customer ages from recorded birth dates.
SELECT
    MAX(birth_date) AS youngest_customer_birth_date,
    MIN(birth_date) AS oldest_customer_birth_date,
    DATEDIFF(YEAR, MAX(birth_date), GETDATE()) AS youngest_customer_age,
    DATEDIFF(YEAR, MIN(birth_date), GETDATE()) AS oldest_customer_age
FROM gold.dim_customers

/*
===============================================================================
Business Overview and Key Performance Indicators
===============================================================================
*/

-- Consolidate core sales, order, product, and customer metrics.
SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM gold.fact_sales
UNION ALL
SELECT 'Total Quantity', SUM(quantity) FROM gold.fact_sales
UNION ALL
SELECT 'Average Price', AVG(price) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr.Orders', COUNT(DISTINCT order_number) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr.Products', COUNT(*) AS products FROM gold.dim_products
UNION ALL
SELECT 'Total Nr.Customers', COUNT(*) AS customers FROM gold.dim_customers

/*
===============================================================================
Customer and Product Distribution
===============================================================================
*/

-- Rank countries by the number of represented customers.
SELECT
    country,
    COUNT(*) AS customers
FROM gold.dim_customers
GROUP BY country
ORDER BY customers DESC

-- Analyze the customer count by gender.
SELECT
    customer_gender,
    COUNT(*) AS customers
FROM gold.dim_customers
GROUP BY customer_gender
ORDER BY customers DESC

-- Rank product categories by the number of products.
SELECT
    category,
    COUNT(*) AS products
FROM gold.dim_products
GROUP BY category
ORDER BY products DESC

-- Compare average product cost across categories.
SELECT
    category,
    CAST(AVG(product_cost) AS DECIMAL(10, 2)) AS average_cost
FROM gold.dim_products
GROUP BY category
ORDER BY average_cost DESC

/*
===============================================================================
Revenue Analysis
===============================================================================
*/

-- Rank product categories by total sales revenue.
SELECT
    dp.category,
    SUM(fs.sales_amount) AS total_revenue
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products dp
ON fs.product_key = dp.product_key
GROUP BY category
ORDER BY total_revenue DESC

-- Aggregate revenue by customer key.
SELECT
    customer_key,
    SUM(sales_amount) AS total_revenue
FROM gold.fact_sales
GROUP BY customer_key
ORDER BY total_revenue DESC

-- Analyze the quantity of items sold across customer countries.
SELECT
    dc.country,
    SUM(fs.quantity) AS sold_items
FROM gold.fact_sales fs
LEFT JOIN gold.dim_customers dc
ON fs.customer_key = dc.customer_key
GROUP BY dc.country
ORDER BY sold_items DESC

/*
===============================================================================
Product and Customer Rankings
===============================================================================
*/

-- Identify the five products generating the highest revenue.
SELECT TOP 5
    dp.product_name,
    SUM(fs.sales_amount) AS total_sales
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products dp
ON fs.product_key = dp.product_key
GROUP BY dp.product_name
ORDER BY total_sales DESC

-- Identify the five products generating the lowest revenue.
SELECT TOP 5
    dp.product_name,
    SUM(fs.sales_amount) AS total_sales
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products dp
ON fs.product_key = dp.product_key
GROUP BY dp.product_name
ORDER BY total_sales

-- Identify the ten customers generating the highest revenue.
SELECT TOP 10
    CONCAT(dc.first_name, ' ', dc.last_name) AS customer_name,
    SUM(fs.sales_amount) AS total_sales
FROM gold.fact_sales fs
LEFT JOIN gold.dim_customers dc
ON fs.customer_key = dc.customer_key
GROUP BY CONCAT(dc.first_name, ' ', dc.last_name)
ORDER BY total_sales DESC

-- Identify the three customers with the fewest distinct orders.
SELECT TOP 3
    CONCAT(dc.first_name, ' ', dc.last_name) AS customer_name,
    COUNT(DISTINCT fs.order_number) AS total_orders
FROM gold.fact_sales fs
LEFT JOIN gold.dim_customers dc
ON fs.customer_key = dc.customer_key
GROUP BY CONCAT(dc.first_name, ' ', dc.last_name)
ORDER BY total_orders, CONCAT(dc.first_name, ' ', dc.last_name)
