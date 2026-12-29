# Project Structure

## Directory Tree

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

## Directory Responsibilities

### `01_datasets/`

Contains the CSV inputs used to populate the Bronze layer. Files are separated by source system:

- `source_crm/` contains customer, product, and sales-detail exports.
- `source_erp/` contains customer demographics, location, and product-category exports.

### `02_docs/`

Contains project documentation for architecture, structure, data organization, scripts, and execution workflow.

### `03_scripts/`

Contains SQL Server scripts. The subdirectories correspond to warehouse layers:

- `bronze/` creates and loads the raw landing tables.
- `silver/` creates and populates cleansed and standardized tables.
- `gold/` creates the analytical dimension and fact views.
- `init_database.sql` creates the `DataWareHouse` database and schemas.

### `04_tests/`

Contains exploratory quality-check queries for Silver and Gold objects. These scripts return invalid or unexpected rows rather than implementing database constraints or automated assertions.

### `05_EDA/`

Contains ad hoc analysis queries and reporting-view definitions. `EDA.sql` provides basic exploration and rankings. `Advanced_EDA.sql` includes time-series calculations, comparisons, segmentation, and the customer and product report views.

## Naming and Organization Patterns

- The directory prefixes `01` through `05` establish the implementation sequence.
- Warehouse objects use source prefixes:
  - `crm` for CRM exports and tables.
  - `erp` for ERP exports and tables.
- Schema names represent the data stage:
  - `bronze`
  - `silver`
  - `gold`
- Script names indicate responsibility:
  - `ddl_` creates or recreates tables or views.
  - `proc_load_` loads one warehouse layer.
- Quality scripts use the `quality_checks_` prefix and are grouped by target layer.
