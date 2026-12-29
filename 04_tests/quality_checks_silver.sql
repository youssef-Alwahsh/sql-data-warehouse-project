/*
===============================================================================
Quality Checks
===============================================================================
Script Purpose:
    Validate data integrity, consistency, standardization, and relationships
    across the Silver layer.

Usage Notes:
    - Run after loading the Silver layer.
    - Investigate all result rows, unless otherwise noted.
===============================================================================
*/

USE DataWareHouse;
GO

-- ====================================================================
-- Checking silver.crm_cust_info
-- ====================================================================

-- Check for missing or duplicate customer IDs.
-- Expectation: No results.
SELECT
    cst_id,
    COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL

-- Check for leading or trailing spaces in customer keys.
-- Expectation: No results.
SELECT
    cst_key
FROM silver.crm_cust_info
WHERE LEN(cst_key) != LEN(TRIM(cst_key))

-- Review distinct marital status values for standardization.
SELECT DISTINCT
    cst_marital_status
FROM silver.crm_cust_info

-- ====================================================================
-- Checking silver.crm_prd_info
-- ====================================================================

-- Check for missing or duplicate product IDs.
-- Expectation: No results.
SELECT
    prd_id,
    COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL

-- Check for leading or trailing spaces in product names.
-- Expectation: No results.
SELECT
    prd_nm
FROM silver.crm_prd_info
WHERE LEN(prd_nm) != LEN(TRIM(prd_nm))

-- Check for missing or negative product costs.
-- Expectation: No results.
SELECT
    prd_cost
FROM silver.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS  NULL

-- Review distinct product line values for standardization.
SELECT DISTINCT
    prd_line
FROM silver.crm_prd_info

-- Check whether product start dates occur after end dates.
-- Expectation: No results.
SELECT *
FROM silver.crm_prd_info
WHERE prd_start_dt > prd_end_dt

-- ====================================================================
-- Checking silver.crm_sales_details
-- ====================================================================

-- Validate due dates in the source before date conversion.
-- The Bronze column is inspected because Silver stores the value as a date.
-- Expectation: No results.

SELECT
    NULLIF(sls_due_dt, 0) AS sls_due_date
FROM bronze.crm_sales_details
WHERE sls_due_dt <= 0
    OR LEN(sls_due_dt) != 8
    OR sls_due_dt > 20500101
    OR sls_due_dt < 19000101;

-- Check whether order dates occur after shipping or due dates.
-- Expectation: No results.
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
    OR sls_order_dt > sls_due_dt

-- Check whether sales amounts reconcile to quantity multiplied by price.
-- This also identifies missing values and non-positive sales measures.
-- Expectation: No results.
SELECT
    sls_sales,
    sls_quantity,
    sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
    OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
    OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0

-- ====================================================================
-- Checking silver.erp_cust_az12
-- ====================================================================

-- Check whether ERP customer IDs match CRM customer keys.
-- Expectation: No results.
SELECT CID
FROM silver.erp_cust_az12 ca
WHERE NOT EXISTS (SELECT 1 FROM silver.crm_cust_info ci WHERE ci.cst_key=ca.CID)

-- Check for birthdates outside a reasonable range.
-- Expectation: Birthdates must be from the last 100 years through today.
SELECT
    bdate
FROM silver.erp_cust_az12
WHERE bdate > GETDATE() OR bdate < DATEADD(YEAR, -100, GETDATE())

-- Review distinct gender values for standardization.
SELECT DISTINCT
    gen
FROM silver.erp_cust_az12

-- ====================================================================
-- Checking silver.erp_loc_a101
-- ====================================================================

-- Check whether ERP location IDs match CRM customer keys.
-- Expectation: No results.
SELECT
    CID
FROM silver.erp_loc_a101 la
WHERE NOT EXISTS (SELECT 1 FROM silver.crm_cust_info ci WHERE ci.cst_key=la.CID)

-- Review distinct country values for standardization.
SELECT DISTINCT
    CNTRY
FROM silver.erp_loc_a101

-- ====================================================================
-- Checking silver.erp_px_cat_g1v2
-- ====================================================================

-- Check source category fields for leading or trailing spaces.
-- Bronze is inspected because these fields are not transformed in Silver.
-- Expectation: No results.
SELECT *
FROM bronze.erp_px_cat_g1v2
WHERE LEN(cat) != LEN(TRIM(cat))
    OR LEN(subcat) != LEN(TRIM(subcat))
    OR LEN(maintenance) != LEN(TRIM(maintenance))

-- Review distinct maintenance values for standardization.
SELECT DISTINCT
    maintenance
FROM bronze.erp_px_cat_g1v2
