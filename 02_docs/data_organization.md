# Data Organization

## Source Data

The project consumes six CSV files from two source systems.

### CRM Data

| File | Source-domain purpose | Key fields |
|---|---|---|
| [`cust_info.csv`](../01_datasets/source_crm/cust_info.csv) | Customer records and CRM demographic attributes | `cst_id`, `cst_key`, names, marital status, gender, created date |
| [`prd_info.csv`](../01_datasets/source_crm/prd_info.csv) | Product records and lifecycle information | `prd_id`, `prd_key`, name, cost, line, start date, end date |
| [`sales_details.csv`](../01_datasets/source_crm/sales_details.csv) | Sales transactions | order number, product key, customer ID, dates, sales, quantity, and price |

### ERP Data

| File | Source-domain purpose | Key fields |
|---|---|---|
| [`CUST_AZ12.csv`](../01_datasets/source_erp/CUST_AZ12.csv) | Customer birth date and gender supplement | `CID`, `BDATE`, `GEN` |
| [`LOC_A101.csv`](../01_datasets/source_erp/LOC_A101.csv) | Customer location supplement | `CID`, `CNTRY` |
| [`PX_CAT_G1V2.csv`](../01_datasets/source_erp/PX_CAT_G1V2.csv) | Product category hierarchy | `ID`, `CAT`, `SUBCAT`, `MAINTENANCE` |

## Warehouse Data Stages

### Bronze

Bronze tables preserve the source-system values with minimal transformation and provide a landing area for the CSV exports.

- CRM tables: `bronze.crm_cust_info`, `bronze.crm_prd_info`, `bronze.crm_sales_details`
- ERP tables: `bronze.erp_cust_az12`, `bronze.erp_loc_a101`, `bronze.erp_px_cat_g1v2`

The Bronze load procedure uses `BULK INSERT`, skips CSV headers with `FIRSTROW = 2`, and truncates each target table before loading.

### Silver

Silver tables retain the source-oriented structure while adding standardized CRM and ERP values and a `dwh_create_date` timestamp.

- Customer and product records are cleaned and standardized.
- CRM sales dates stored as numeric eight-digit values are converted to `DATE` values where valid.
- ERP customer IDs and location IDs are normalized for joins to CRM keys.
- Product lifecycle end dates are derived from subsequent product start dates.

The exact transformations are implemented in [`proc_load_silver.sql`](../03_scripts/silver/proc_load_silver.sql).

### Gold

Gold objects are SQL views rather than physical tables.

- `gold.dim_customers` combines CRM customer attributes with ERP demographics and country information.
- `gold.dim_products` combines CRM product attributes with ERP category information and retains current products.
- `gold.fact_sales` connects sales transactions to customer and product dimension keys.
- `gold.report_customers` and `gold.report_products` are analytical reporting views created by `05_EDA/Advanced_EDA.sql`.

## Data Relationships

The primary cross-source relationships are:

- CRM `cst_key` joins ERP customer and location IDs.
- CRM `prd_key` derived category and product keys join ERP product-category data.
- Sales `sls_cust_id` joins `dim_customers.customer_id`.
- Sales `sls_prd_key` joins `dim_products.product_number`.

Surrogate keys in `dim_customers` and `dim_products` are generated with `ROW_NUMBER()` for use in the Gold fact view.
