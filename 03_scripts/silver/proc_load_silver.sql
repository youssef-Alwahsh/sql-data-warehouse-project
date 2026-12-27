/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to
    populate the 'silver' schema tables from the 'bronze' schema.
    Actions Performed:
        - Truncates Silver tables.
        - Inserts transformed and cleansed data from Bronze into Silver tables.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC Silver.load_silver;
===============================================================================
*/

USE DataWareHouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    BEGIN TRY

        SET NOCOUNT ON;

        DECLARE @row_count BIGINT;
        DECLARE @start_time DATETIME2;
        DECLARE @batch_start_time DATETIME2;

        SET @batch_start_time = GETDATE();

        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';
        PRINT 'Source: CRM and ERP CSV exports';
        PRINT '';
        PRINT '------------------------------------------------';
        PRINT 'Loading CRM Tables';
        PRINT '------------------------------------------------';

        /*
        ==============================
        ==      crm_cust_info       ==
        ==============================
        */
        PRINT '>> Truncating Table: silver.crm_cust_info';
        TRUNCATE TABLE silver.crm_cust_info;

        PRINT '>> Inserting Data Into: silver.crm_cust_info';
        SET @start_time = GETDATE();
        INSERT INTO silver.crm_cust_info (
            cst_id,
            cst_key,
            cst_first_name,
            cst_last_name,
            cst_gndr,
            cst_material_status,
            cst_created_date
        )
        SELECT
            cst_id,
            cst_key,
            TRIM(cst_first_name) AS cst_first_name,
            TRIM(cst_last_name) AS cst_last_name,
            CASE UPPER(TRIM(cst_gndr))
                WHEN 'M' THEN 'Male'
                WHEN 'F' THEN 'Female'
                ELSE 'N/A'
            END AS cst_gndr,
            CASE UPPER(TRIM(cst_material_status))
                WHEN 'S' THEN 'Single'
                WHEN 'M' THEN 'Married'
                ELSE 'N/A'
            END AS cst_material_status,
            cst_created_date
        FROM (
            SELECT *,
                ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_created_date DESC) AS rn
            FROM  bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        ) t
        WHERE rn = 1

        PRINT '   [OK] Insert completed';
        SELECT @row_count = COUNT(*) FROM silver.crm_cust_info;
        PRINT '   Row Count: ' + CAST(@row_count AS VARCHAR(20));
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, GETDATE()) AS VARCHAR(20)) + ' seconds';
        PRINT '>> -------------';

        /*
        ==============================
        ==      crm_prd_info        ==
        ==============================
        */
        PRINT '>> Truncating Table: silver.crm_prd_info';
        TRUNCATE TABLE silver.crm_prd_info;

        SET @start_time = GETDATE();
        PRINT '>> Inserting Data Into: silver.crm_prd_info';
        INSERT INTO silver.crm_prd_info(
            prd_id,
            cat_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        SELECT
            prd_id,
            REPLACE(LEFT(prd_key, 5), '-', '_') AS cat_id,
            SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
            prd_nm,
            COALESCE(prd_cost, 0) AS prd_cost,
            CASE UPPER(TRIM(prd_line))
                WHEN 'M' THEN 'Mountain'
                WHEN 'R' THEN 'Road'
                WHEN 'S' THEN 'Other Sales'
                WHEN 'T' THEN 'Touring'
                ELSE 'N/A'
            END prd_line,
            prd_start_dt AS prd_start_dt,
            DATEADD(DAY, -1, LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)) AS prd_end_dt
        FROM bronze.crm_prd_info

        PRINT '   [OK] Insert completed';
        SELECT @row_count = COUNT(*) FROM silver.crm_prd_info;
        PRINT '   Row Count: ' + CAST(@row_count AS VARCHAR(20));
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, GETDATE()) AS VARCHAR(20)) + ' seconds';
        PRINT '>> -------------';

        /*
        ==============================
        ==   crm_sales_details      ==
        ==============================
        */
        PRINT '>> Truncating Table: silver.crm_sales_details';
        TRUNCATE TABLE silver.crm_sales_details;

        SET @start_time = GETDATE();
        PRINT '>> Inserting Data Into: silver.crm_sales_details';
        INSERT INTO silver.crm_sales_details (
            sls_ord_num ,
            sls_prd_key ,
            sls_cust_id ,
            sls_order_dt,
            sls_ship_dt ,
            sls_due_dt  ,
            sls_sales   ,
            sls_quantity,
            sls_price
        )
        SELECT
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,
            CASE
                WHEN sls_order_dt <= 0 OR LEN(sls_order_dt) != 8 THEN NULL
                ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
            END AS sls_order_dt,
            CASE
                WHEN sls_ship_dt <= 0 OR LEN(sls_ship_dt) != 8 THEN NULL
                ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
            END AS sls_ship_dt,
            CASE
                WHEN sls_due_dt <= 0 OR LEN(sls_due_dt) != 8 THEN NULL
                ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
            END AS sls_sales_dt,
            CASE
                WHEN sls_sales <= 0 OR sls_sales IS NULL OR sls_sales != sls_quantity * ABS(sls_price) THEN sls_price * ABS(sls_quantity)
                ELSE sls_sales
            END AS sls_sales,
            sls_quantity,
            CASE
                WHEN sls_price IS NULL OR sls_price <= 0 THEN sls_sales * 1.0 / NULLIF(sls_quantity, 0)
                ELSE sls_price
            END AS sls_price
        FROM bronze.crm_sales_details

        PRINT '   [OK] Insert completed';
        SELECT @row_count = COUNT(*) FROM silver.crm_sales_details;
        PRINT '   Row Count: ' + CAST(@row_count AS VARCHAR(20));
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, GETDATE()) AS VARCHAR(20)) + ' seconds';
        PRINT '>> -------------';

        PRINT '';
        PRINT '------------------------------------------------';
        PRINT 'Loading ERP Tables';
        PRINT '------------------------------------------------';

        /*
        ==============================
        ==      erp_cust_az12       ==
        ==============================
        */
        PRINT '>> Truncating Table: silver.erp_cust_az12';
        TRUNCATE TABLE silver.erp_cust_az12;

        SET @start_time = GETDATE();
        PRINT '>> Inserting Data Into: silver.erp_cust_az12';
        INSERT INTO silver.erp_cust_az12 (
            cid,
            bdate,
            gen
        )
        SELECT
            CASE
                WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
                ELSE cid
            END AS cid,
            CASE
                WHEN bdate > GETDATE() THEN NULL
                ELSE bdate
            END AS bdate,
            CASE
                WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
                WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
                ELSE 'N/A'
            END AS gen
        FROM bronze.erp_cust_az12

        PRINT '   [OK] Insert completed';
        SELECT @row_count = COUNT(*) FROM silver.erp_cust_az12;
        PRINT '   Row Count: ' + CAST(@row_count AS VARCHAR(20));
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, GETDATE()) AS VARCHAR(20)) + ' seconds';
        PRINT '>> -------------';

        /*
        ==============================
        ==      erp_loc_a101       ==
        ==============================
        */
        PRINT '>> Truncating Table: silver.erp_loc_a101';
        TRUNCATE TABLE silver.erp_loc_a101;

        SET @start_time = GETDATE();
        PRINT '>> Inserting Data Into: silver.erp_loc_a101';
        INSERT INTO silver.erp_loc_a101(
            CID,
            CNTRY
        )
        SELECT
            REPLACE(CID, '-', '') AS CID,
            CASE
                WHEN TRIM(CNTRY) = '' OR CNTRY IS NULL THEN 'N/A'
                WHEN UPPER(TRIM(CNTRY)) IN ('US', 'USA') THEN 'United States'
                WHEN UPPER(TRIM(CNTRY)) = 'DE'  THEN 'Germany'
                ELSE CNTRY
            END AS CNTRY
        FROM bronze.erp_loc_a101

        PRINT '   [OK] Insert completed';
        SELECT @row_count = COUNT(*) FROM silver.erp_loc_a101;
        PRINT '   Row Count: ' + CAST(@row_count AS VARCHAR(20));
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, GETDATE()) AS VARCHAR(20)) + ' seconds';
        PRINT '>> -------------';

        /*
        ==============================
        ==     erp_px_cat_g1v2      ==
        ==============================
        */
        PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';
        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        SET @start_time = GETDATE();
        PRINT '>> Inserting Data Into: silver.erp_px_cat_g1v2';
        INSERT INTO silver.erp_px_cat_g1v2(
            id,
            cat,
            subcat,
            maintenance
        )
        SELECT
            id,
            cat,
            subcat,
            maintenance
        FROM bronze.erp_px_cat_g1v2

        PRINT '   [OK] Insert completed';
        SELECT @row_count = COUNT(*) FROM silver.erp_px_cat_g1v2;
        PRINT '   Row Count: ' + CAST(@row_count AS VARCHAR(20));
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, GETDATE()) AS VARCHAR(20)) + ' seconds';
        PRINT '>> -------------';

        PRINT '';
        PRINT '================================================';
        PRINT 'Loading Silver Layer Completed';
        PRINT '   Total Load Duration: ' +
              CAST(DATEDIFF(SECOND, @batch_start_time, GETDATE()) AS VARCHAR(20)) + ' seconds';
        PRINT '================================================';
    END TRY
    BEGIN CATCH
        PRINT '================================================';
        PRINT 'Error Occurred During Bronze Layer Load';
        PRINT '================================================';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(20));
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS VARCHAR(20));
        PRINT '================================================';
    END CATCH
END;
GO

EXEC silver.load_silver;
