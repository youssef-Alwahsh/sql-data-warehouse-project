/*
===============================================================================
  Silver Layer DDL
===============================================================================
  Purpose:
    Create landing tables that preserve source-system data with minimal
    transformation so it can be traced back to the original CRM and ERP exports.

  Warning:
    Existing silver tables are recreated and their data is removed.
===============================================================================
*/

USE DataWareHouse;
GO

/* ------------------------------------------------
   CRM Source Tables
   ------------------------------------------------ */
IF OBJECT_ID('silver.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_cust_info;


GO
CREATE TABLE silver.crm_cust_info (
    cst_id              INT                        ,
    cst_key             NVARCHAR (50)              ,
    cst_first_name      NVARCHAR (50)              ,
    cst_last_name       NVARCHAR (50)              ,
    cst_material_status VARCHAR (50)               ,
    cst_gndr            VARCHAR (50)               ,
    cst_created_date    DATE                       ,
    dwh_create_date     DATETIME2 DEFAULT GETDATE(),
);


GO
IF OBJECT_ID('silver.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_prd_info;


GO
CREATE TABLE silver.crm_prd_info (
    prd_id          INT                        ,
    cat_id          NVARCHAR (50)              ,
    prd_key         NVARCHAR (50)              ,
    prd_nm          NVARCHAR (100)             ,
    prd_cost        DECIMAL (10, 2)            ,
    prd_line        VARCHAR (50)               ,
    prd_start_dt    DATE                       ,
    prd_end_dt      DATE                       ,
    dwh_create_date DATETIME2 DEFAULT GETDATE(),
);


GO
IF OBJECT_ID('silver.crm_sales_details', 'U') IS NOT NULL
    DROP TABLE silver.crm_sales_details;


GO
CREATE TABLE silver.crm_sales_details (
    sls_ord_num     NVARCHAR (50)              ,
    sls_prd_key     NVARCHAR (50)              ,
    sls_cust_id     INT                        ,
    sls_order_dt    DATE                       ,
    sls_ship_dt     DATE                       ,
    sls_due_dt      DATE                       ,
    sls_sales       DECIMAL (10, 2)            ,
    sls_quantity    INT                        ,
    sls_price       DECIMAL (10, 2)            ,
    dwh_create_date DATETIME2 DEFAULT GETDATE(),
);


GO
/* ------------------------------------------------
   ERP Source Tables
   ------------------------------------------------ */
IF OBJECT_ID('silver.erp_cust_az12', 'U') IS NOT NULL
    DROP TABLE silver.erp_cust_az12;


GO
CREATE TABLE silver.erp_cust_az12 (
    CID             NVARCHAR (50)              ,
    BDATE           DATE                       ,
    GEN             VARCHAR (10)               ,
    dwh_create_date DATETIME2 DEFAULT GETDATE(),
);


GO
IF OBJECT_ID('silver.erp_loc_a101', 'U') IS NOT NULL
    DROP TABLE silver.erp_loc_a101;


GO
CREATE TABLE silver.erp_loc_a101 (
    CID             NVARCHAR (50)              ,
    CNTRY           NVARCHAR (50)              ,
    dwh_create_date DATETIME2 DEFAULT GETDATE(),
);


GO
IF OBJECT_ID('silver.erp_px_cat_g1v2', 'U') IS NOT NULL
    DROP TABLE silver.erp_px_cat_g1v2;


GO
CREATE TABLE silver.erp_px_cat_g1v2 (
    ID              NVARCHAR (50)              ,
    CAT             NVARCHAR (50)              ,
    SUBCAT          NVARCHAR (50)              ,
    MAINTENANCE     VARCHAR  (10)              ,
    dwh_create_date DATETIME2 DEFAULT GETDATE(),
);
