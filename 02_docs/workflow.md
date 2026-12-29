# Workflow

## End-to-End Process

```mermaid
flowchart TD
    A[CRM CSV files] --> D[Bronze load]
    B[ERP CSV files] --> D
    D --> C1[bronze CRM tables]
    D --> C2[bronze ERP tables]
    C1 --> E[Silver transformation procedure]
    C2 --> E
    E --> F1[silver CRM tables]
    E --> F2[silver ERP tables]
    F1 --> G[Gold views]
    F2 --> G
    G --> H1[Customer and product dimensions]
    G --> H2[Sales fact view]
    H1 --> I[Quality checks]
    H2 --> I
    H1 --> J[EDA and reporting views]
    H2 --> J
```

## 1. Initialize the Database

Run [`init_database.sql`](../03_scripts/init_database.sql) first. It recreates `DataWareHouse` and creates the `bronze`, `silver`, and `gold` schemas.

This operation removes an existing database with the same name. Back up any existing warehouse data before running it.

## 2. Create Bronze Objects

Run [`ddl_bronze.sql`](../03_scripts/bronze/ddl_bronze.sql), then [`proc_load_bronze.sql`](../03_scripts/bronze/proc_load_bronze.sql).

The procedure loads:

- CRM customer, product, and sales exports.
- ERP customer, location, and product-category exports.

The procedure uses fixed local Windows paths to the files in `01_datasets/`.

## 3. Create and Load Silver Objects

Run [`ddl_silver.sql`](../03_scripts/silver/ddl_silver.sql), then [`proc_load_silver.sql`](../03_scripts/silver/proc_load_silver.sql).

Silver processing cleans and standardizes CRM and ERP data, derives product lifecycle values, validates or replaces invalid dates and measures, and timestamps inserted Silver records.

## 4. Create Gold Views

Run [`ddl_gold.sql`](../03_scripts/gold/ddl_gold.sql) after the Silver tables are loaded.

The Gold script recreates:

- `gold.dim_customers`
- `gold.dim_products`
- `gold.fact_sales`

The view definitions join Silver CRM and ERP data and expose surrogate dimension keys for analytical use.

## 5. Validate the Result

Run [`quality_checks_silver.sql`](../04_tests/quality_checks_silver.sql) after the Silver load and [`quality_checks_gold.sql`](../04_tests/quality_checks_gold.sql) after the Gold views are created.

The Silver checks examine data integrity and standardized values. The Gold checks examine dimension-key uniqueness and fact-to-dimension relationships.

## 6. Analyze and Report

Run [`EDA.sql`](../05_EDA/EDA.sql) for basic exploration and rankings.

Run [`Advanced_EDA.sql`](../05_EDA/Advanced_EDA.sql) for time-series analysis, comparative metrics, and report-view creation. The script creates:

- `gold.report_customers`
- `gold.report_products`

The final `SELECT * FROM gold.report_products` in the script previews the product report after the view is created.

## Environment and Execution Notes

- Scripts use SQL Server objects and T-SQL syntax.
- The Bronze procedure contains hard-coded CSV paths under `D:\Programming\sql-data-warehouse-project\01_datasets\`.
- The scripts assume the SQL Server instance can access those paths locally.
- The current repository does not include an automated runner or orchestration tool; execution order is maintained by running the SQL scripts manually.
