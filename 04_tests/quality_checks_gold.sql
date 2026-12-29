/*
===============================================================================
Quality Checks
===============================================================================
Script Purpose:
    Validate the integrity of the Gold layer by checking dimension key
    uniqueness and fact-to-dimension relationships.

Usage Notes:
    - Run after loading the Gold layer.
    - Investigate all result rows, unless otherwise noted.
===============================================================================
*/
USE DataWareHouse;
GO

-- ====================================================================
-- Checking gold.dim_customers
-- ====================================================================

-- Check that each customer surrogate key is unique.
-- Duplicate keys can cause one customer to be represented by multiple records.
-- Expectation: No results.
SELECT
    customer_key,
    COUNT(*)
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1

-- ====================================================================
-- Checking gold.dim_products
-- ====================================================================

-- Check that each product surrogate key is unique.
-- Duplicate keys can cause one product to be represented by multiple records.
-- Expectation: No results.
SELECT
    product_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;

-- =============================================================================
-- Checking gold.fact_sales
-- =============================================================================

-- Check whether sales facts reference existing customer and product dimensions.
-- Orphaned fact records indicate broken foreign-key relationships.
-- Expectation: No results.
SELECT *
FROM gold.fact_sales fs
LEFT JOIN gold.dim_customers dc
ON fs.customer_key = dc.customer_key
LEFT JOIN gold.dim_products dp
ON fs.product_key = dp.product_key
WHERE dc.customer_key IS NULL
    OR dp.product_key IS NULL
