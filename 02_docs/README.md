# SQL Data Warehouse Project

This project implements a SQL Server data warehouse using Bronze, Silver, and Gold layers. It loads CRM and ERP CSV exports, cleans and standardizes the source data, and exposes customer, product, and sales views for reporting and analysis.

## Architecture

The implementation follows a layered data flow:

1. **Bronze**: Landing tables store source data with minimal transformation.
2. **Silver**: Tables retain the source-model structure while applying data cleaning and standardization.
3. **Gold**: Views provide dimension and fact structures for analytical use.

Source data begins in `01_datasets/`, is loaded through the procedures in `03_scripts/bronze/`, transformed through `03_scripts/silver/`, and modeled through `03_scripts/gold/`.

## Repository Areas

| Area | Responsibility |
|---|---|
| [`01_datasets/`](../01_datasets/) | CRM and ERP CSV source files |
| [`02_docs/`](./) | Project documentation |
| [`03_scripts/`](../03_scripts/) | Database setup, DDL, load procedures, and Gold views |
| [`04_tests/`](../04_tests/) | Silver and Gold quality-check queries |
| [`05_EDA/`](../05_EDA/) | Basic and advanced exploratory analytics |

## Implemented Components

- Database initialization in [`init_database.sql`](../03_scripts/init_database.sql)
- Bronze CRM and ERP tables and loader
- Silver CRM and ERP tables and loader
- Gold customer and product dimensions and sales fact view
- Silver and Gold data-quality checks
- Exploratory SQL queries and reusable reporting views

## Typical Execution Order

1. Run [`03_scripts/init_database.sql`](../03_scripts/init_database.sql).
2. Run [`03_scripts/bronze/ddl_bronze.sql`](../03_scripts/bronze/ddl_bronze.sql).
3. Run [`03_scripts/bronze/proc_load_bronze.sql`](../03_scripts/bronze/proc_load_bronze.sql).
4. Run [`03_scripts/silver/ddl_silver.sql`](../03_scripts/silver/ddl_silver.sql).
5. Run [`03_scripts/silver/proc_load_silver.sql`](../03_scripts/silver/proc_load_silver.sql).
6. Run [`03_scripts/gold/ddl_gold.sql`](../03_scripts/gold/ddl_gold.sql).
7. Run the quality checks and analytics scripts as needed.

The Bronze and Silver load procedures are invoked directly by their respective SQL files. The Gold scripts create views and do not perform a separate physical load step.

For detailed information, see:

- [Project Structure](project_structure.md)
- [Data Organization](data_organization.md)
- [Scripts and Components](scripts_and_components.md)
- [Workflow](workflow.md)
