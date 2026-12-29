# Scripts and Components

## Database Setup

[`init_database.sql`](../03_scripts/init_database.sql) recreates `DataWareHouse` as a development database, warns by implementation that existing data is removed, and creates the `bronze`, `silver`, and `gold` schemas.

## Bronze Components

[`ddl_bronze.sql`](../03_scripts/bronze/ddl_bronze.sql) defines six landing tables:

- Three CRM tables for customers, products, and sales details.
- Three ERP tables for customer demographics, locations, and product categories.

[`proc_load_bronze.sql`](../03_scripts/bronze/proc_load_bronze.sql) creates `bronze.load_bronze`. The procedure truncates and reloads the six tables from hard-coded local CSV paths, reports row counts and duration, and contains a `TRY/CATCH` block for load errors.

## Silver Components

[`ddl_silver.sql`](../03_scripts/silver/ddl_silver.sql) recreates matching Silver tables and adds `dwh_create_date` as a default insertion timestamp.

[`proc_load_silver.sql`](../03_scripts/silver/proc_load_silver.sql) creates `silver.load_silver`. It:

1. Truncates and reloads three CRM tables.
2. Truncates and reloads three ERP tables.
3. Applies customer, product, date, sales, gender, country, and key transformations.
4. Reports table-level row counts and durations.

The procedure loads CRM tables before ERP tables. It uses no parameters and is invoked directly by the script.

## Gold Components

[`ddl_gold.sql`](../03_scripts/gold/ddl_gold.sql) recreates three analytical views:

| View | Purpose |
|---|---|
| `gold.dim_customers` | Customer dimension enriched with ERP demographic and location attributes |
| `gold.dim_products` | Current product dimension enriched with ERP category information |
| `gold.fact_sales` | Sales fact view associated with customer and product dimension keys |

Gold views depend on the Silver tables and on one another for fact-to-dimension joins. `fact_sales` depends on `dim_customers` and `dim_products`.

## Quality Checks

[`quality_checks_silver.sql`](../04_tests/quality_checks_silver.sql) validates Silver keys, duplicate and missing values, whitespace, date ranges, standardized values, and CRM-to-ERP relationships.

[`quality_checks_gold.sql`](../04_tests/quality_checks_gold.sql) validates unique customer and product surrogate keys and confirms that fact rows reference existing dimensions.

These scripts produce result sets. An issue is typically represented by one or more returned rows.

## Exploratory and Reporting Components

[`EDA.sql`](../05_EDA/EDA.sql) provides database metadata exploration, dimension discovery, date ranges, demographics, KPIs, distributions, revenue analysis, and rankings.

[`Advanced_EDA.sql`](../05_EDA/Advanced_EDA.sql) provides:

- Annual and monthly sales summaries.
- Running sales totals and price averages.
- Year-over-year product comparisons.
- Category revenue contribution.
- Product cost segmentation.
- `gold.report_customers`, an entity-level customer reporting view.
- `gold.report_products`, an entity-level product reporting view.

The reporting view definitions are executed after the Gold views have been created.

## Dependencies

The implemented dependency chain is:

```text
CSV files
  -> Bronze DDL
  -> Bronze load procedure
  -> Silver DDL
  -> Silver load procedure
  -> Gold view DDL
  -> Quality checks and EDA
```

The repository also contains SQL that creates `gold.report_customers` and `gold.report_products`; these views depend on the Gold dimensions and fact view.
