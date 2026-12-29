# SQL Data Warehouse Project | DATA WITH BARAA

A SQL Server data warehouse project demonstrating how raw CRM and ERP source data is ingested, cleaned, structured, and prepared for reporting and analysis.

The repository implements the Medallion Architecture through Bronze, Silver, and Gold layers. Its final analytical objects follow a Star Schema: customer and product dimension views support a sales fact view, while reporting and exploratory SQL queries provide business insights.

This project was developed as part of a learning journey using the [DATA WITH BARAA – SQL Ultimate Course](https://github.com/DataWithBaraa/sql-ultimate-course). The repository represents an independent implementation of the course concepts; it does not imply sponsorship or official collaboration.

## 🏗️ Project Architecture

```mermaid
flowchart LR
    CRM[CRM CSV exports] --> Bronze[Bronze: raw landing tables]
    ERP[ERP CSV exports] --> Bronze
    Bronze --> Silver[Silver: cleaned and standardized tables]
    Silver --> Gold[Gold: dimensions and fact views]
    Gold --> Reports[EDA and reporting views]
```

### 🥉 Bronze Layer

The Bronze layer stores source data with minimal transformation:

- CRM customer, product, and sales-detail tables
- ERP customer, location, and product-category tables
- CSV data loaded through SQL Server `BULK INSERT`

The load procedure truncates and reloads the tables, so the Bronze layer reflects the current source files.

### 🥈 Silver Layer

The Silver layer applies data cleaning and standardization, including:

- Trimming names and source codes
- Standardizing gender, marital status, product line, and country values
- Retaining the latest CRM customer record for each customer ID
- Converting valid numeric sales dates to `DATE` values
- Recalculating or replacing inconsistent sales measures
- Deriving product category and product keys
- Deriving product end dates from subsequent product start dates
- Adding `dwh_create_date` timestamps

### 🥇 Gold Layer

The Gold layer provides analytics-ready views following a Star Schema:

- `gold.dim_customers`: CRM customer attributes enriched with ERP birth-date and country data
- `gold.dim_products`: CRM product attributes enriched with ERP category data
- `gold.fact_sales`: Sales transactions associated with customer and product surrogate keys
- `gold.report_customers`: Customer-level reporting metrics
- `gold.report_products`: Product-level reporting metrics

Gold objects are views rather than physical fact or dimension tables.

## 📁 Repository Structure

```text
sql-data-warehouse-project/
├── 01_datasets/
│   ├── source_crm/
│   │   ├── cust_info.csv
│   │   ├── prd_info.csv
│   │   └── sales_details.csv
│   └── source_erp/
│       ├── CUST_AZ12.csv
│       ├── LOC_A101.csv
│       └── PX_CAT_G1V2.csv
├── 02_docs/
│   ├── README.md
│   ├── project_structure.md
│   ├── data_organization.md
│   ├── scripts_and_components.md
│   └── workflow.md
├── 03_scripts/
│   ├── init_database.sql
│   ├── bronze/
│   │   ├── ddl_bronze.sql
│   │   └── proc_load_bronze.sql
│   ├── silver/
│   │   ├── ddl_silver.sql
│   │   └── proc_load_silver.sql
│   └── gold/
│       └── ddl_gold.sql
├── 04_tests/
│   ├── quality_checks_silver.sql
│   └── quality_checks_gold.sql
├── 05_EDA/
│   ├── EDA.sql
│   └── Advanced_EDA.sql
├── LICENSE
└── README.md
```

## 🔧 Implemented Components

### Database and Schemas

[`init_database.sql`](03_scripts/init_database.sql) recreates the `DataWareHouse` database and creates the `bronze`, `silver`, and `gold` schemas. Running it removes an existing database with the same name.

### Bronze-to-Silver ETL

The Bronze procedure loads CRM and ERP CSV files. The Silver procedure cleans and transforms the Bronze records before inserting them into matching Silver tables.

### Data Quality Checks

The Silver checks validate keys, duplicates, whitespace, date ranges, standardized values, and relationships between CRM and ERP records.

The Gold checks verify dimension surrogate-key uniqueness and confirm that sales facts reference existing customer and product dimensions.

### Analytical Views and Analysis

The Gold script creates:

- A customer dimension
- A current product dimension
- A sales fact view

Advanced EDA creates customer and product reporting views and includes time-series, year-over-year, revenue-contribution, ranking, segmentation, and KPI queries.

## 🛠️ Technologies

- Microsoft SQL Server
- T-SQL
- SQL Server stored procedures
- SQL Server views
- CSV source files

No application framework, BI dashboard, or external orchestration tool is implemented in this repository.

## 🚀 Getting Started

### Prerequisites

- A SQL Server instance available for local development
- A SQL client such as SQL Server Management Studio or Azure Data Studio
- Access to the project CSV files

The Bronze load procedure uses fixed Windows paths under `D:\Programming\sql-data-warehouse-project\01_datasets\`. Update these paths in [`proc_load_bronze.sql`](03_scripts/bronze/proc_load_bronze.sql) if the repository is stored elsewhere.

### Clone the Repository

```bash
git clone https://github.com/youssefengineer1-web/sql-data-warehouse-project.git
cd sql-data-warehouse-project
```

### Execute the Project

Run the scripts in this order:

1. [`03_scripts/init_database.sql`](03_scripts/init_database.sql) — recreates the database and creates the warehouse schemas.
2. [`03_scripts/bronze/ddl_bronze.sql`](03_scripts/bronze/ddl_bronze.sql) — creates or recreates Bronze tables.
3. [`03_scripts/bronze/proc_load_bronze.sql`](03_scripts/bronze/proc_load_bronze.sql) — creates and executes `bronze.load_bronze`.
4. [`03_scripts/silver/ddl_silver.sql`](03_scripts/silver/ddl_silver.sql) — creates or recreates Silver tables.
5. [`03_scripts/silver/proc_load_silver.sql`](03_scripts/silver/proc_load_silver.sql) — creates and executes `silver.load_silver`.
6. [`03_scripts/gold/ddl_gold.sql`](03_scripts/gold/ddl_gold.sql) — creates the Gold dimension and fact views.
7. [`04_tests/quality_checks_silver.sql`](04_tests/quality_checks_silver.sql) — validates Silver data.
8. [`04_tests/quality_checks_gold.sql`](04_tests/quality_checks_gold.sql) — validates Gold keys and relationships.

The Bronze and Silver procedure files execute their procedures at the end of each script. Manual execution of the procedure files provides the implemented load workflow.

### Access the Gold Views

After the Gold script completes, query the analytical objects:

```sql
SELECT * FROM gold.dim_customers;
SELECT * FROM gold.dim_products;
SELECT * FROM gold.fact_sales;
```

Run [`05_EDA/EDA.sql`](05_EDA/EDA.sql) for basic exploration and [`05_EDA/Advanced_EDA.sql`](05_EDA/Advanced_EDA.sql) for advanced analysis and reporting-view creation.

## 📈 Development Status

The core data warehouse implementation is present:

- Database and schema setup
- Bronze, Silver, and Gold objects
- CRM and ERP source loading
- Silver transformations
- Gold Star Schema views
- Silver and Gold quality checks
- Basic and advanced EDA
- Customer and product reporting views

The repository does not include an automated scheduling or orchestration pipeline, BI dashboards, or deployment scripts. These are not present in the current implementation.

## 📚 DATA WITH BARAA

DATA WITH BARAA is a learning resource associated with the project's development. The project uses concepts and patterns from the [DATA WITH BARAA – SQL Ultimate Course](https://github.com/DataWithBaraa/sql-ultimate-course) as a practical SQL data warehouse exercise. This attribution does not indicate sponsorship or official collaboration.

## 📄 License

This project is licensed under the [MIT License](LICENSE).
