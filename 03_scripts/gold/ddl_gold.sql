/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    Create the business-ready views that expose the Gold layer's Star Schema.
    The views integrate and enrich Silver layer records with CRM and ERP
    attributes, dimensions, and fact relationships for analytical workloads.

Usage:
    - Query these views directly for reporting and analysis.
    - Existing views are dropped and recreated before definition.
===============================================================================
*/

USE DataWareHouse;
GO

/*
==============================
==       dim_customers      ==
==============================
*/
-- Combines CRM customer data with ERP demographics and geography.
IF OBJECT_ID('gold.dim_customers', 'V') IS NOT NULL
    DROP VIEW gold.dim_customers;
GO

CREATE VIEW gold.dim_customers AS
SELECT
    -- Surrogate keys provide dimension identifiers for analytical joins.
    ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key,
    ci.cst_id AS customer_id,
    ci.cst_key AS customer_number,
    ci.cst_first_name AS first_name,
    ci.cst_last_name AS last_name,
    la.CNTRY AS country,
    ci.cst_marital_status AS marital_status,
    -- Prefer CRM gender; use ERP gender only when the CRM value is unavailable.
    CASE WHEN ci.cst_gndr != 'N/A' THEN ci.cst_gndr ELSE COALESCE(ca.gen, 'N/A') END AS customer_gender,
    ca.BDATE AS birth_date,
    ci.cst_created_date AS created_date
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON ci.cst_key = ca.CID
LEFT JOIN silver.erp_loc_a101 la
ON ci.cst_key = la.CID;
GO

/*
==============================
==      dim_products        ==
==============================
*/
-- Combines CRM product attributes with ERP category data.
IF OBJECT_ID('gold.dim_products', 'V') IS NOT NULL
    DROP VIEW gold.dim_products;
GO

CREATE VIEW gold.dim_products AS
SELECT
    -- Surrogate keys provide a consistent product dimension identifier.
    ROW_NUMBER() OVER (ORDER BY pn.prd_start_dt, pn.prd_key) AS product_key,
    pn.prd_id AS product_id,
    pn.prd_key AS product_number,
    pn.prd_nm AS product_name,
    pn.cat_id AS category_id,
    pcg.CAT AS category,
    pcg.SUBCAT AS subcategory,
    pcg.MAINTENANCE AS maintenance,
    pn.prd_cost AS product_cost,
    pn.prd_line AS product_line,
    pn.prd_start_dt AS start_date
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pcg
ON pn.cat_id = pcg.ID
-- A NULL end date identifies the current product record for each product key.
WHERE pn.prd_end_dt IS NULL;
GO

/*
==============================
==        fact_sales        ==
==============================
*/
-- Links sales transactions to the customer and product dimensions.
IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
    DROP VIEW gold.fact_sales;
GO

CREATE VIEW gold.fact_sales AS
SELECT
    sls_ord_num AS order_number,
    dp.product_key,
    dc.customer_key,
    sls_order_dt AS order_date,
    sls_ship_dt AS shipping_date,
    sls_due_dt AS due_date,
    sls_sales AS sales_amount,
    sls_quantity AS quantity,
    sls_price AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products dp
ON sd.sls_prd_key = dp.product_number
LEFT JOIN gold.dim_customers dc
ON sd.sls_cust_id = dc.customer_id;
GO
