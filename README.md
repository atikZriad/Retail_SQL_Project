# Retail Sales Performance Analysis (SQL + Power BI)

## Overview

A PostgreSQL and Power BI project using the Online Retail transaction
dataset. It explores monthly revenue and MoM growth, customer revenue
concentration, new versus repeat customers, average order value,
country-level revenue, and product performance.

## Power BI Dashboard

### Executive Overview
![Executive Overview](./screenshots/executive_overview.png)

### Customers & Concentration
![Customers & Concentration](screenshots/customers_concentration.png)

### Geography & Products
![Geography & Products](screenshots/geography_products.png)

## Dataset and revenue definition

The CSV used for validation contains **541,909 data rows**, with source
row IDs from 0 to 541,908. The project preserves all source rows,
including returns, zero-priced transactions, and transactions without
customer IDs.

`line revenue = quantity * unit_price`

This is net revenue: returns may contribute negative quantities and
revenue. The data does not include product costs, so the project
measures revenue, not profit.

## Files

-   `01_create_tables.sql` --- creates staging, fact, and dimension
    tables.
-   `02_load_model.sql` --- rebuilds fact and dimensions from staging.
-   `03_powerbi_views.sql` --- creates six analytical views.
-   `04_business_questions.sql` --- queries for the six business
    questions.
-   `online_retail.csv` --- place the source CSV in the project root for
    local reproduction.
-   `Retail_SQL_Dashboard.pbix` --- Power BI dashboard, if included.

## Reproduce the database

Use a **new, empty PostgreSQL database**. PostgreSQL 15+ is recommended;
the original project was developed on PostgreSQL 18.

1.  Create a new database in pgAdmin.
2.  Execute `01_create_tables.sql`.
3.  Import `online_retail.csv` into `public.staging_online_retail` using
    pgAdmin Import/Export:
    -   Format: CSV; Header: Yes; delimiter: comma; encoding: UTF8.
    -   Map source columns in order: `index`, `InvoiceNo`, `StockCode`,
        `Description`, `Quantity`, `InvoiceDate`, `UnitPrice`,
        `CustomerID`, `Country`.
    -   Map to destination columns in order: `row_id`, `invoice_no`,
        `stock_code`, `description`, `quantity`, `invoice_date`,
        `unit_price`, `customer_id`, `country`.
    -   Source `CustomerID` values may appear as decimals such as
        `17850.0`; staging uses `NUMERIC(10,1)`, then the model casts
        known IDs to integer.
    -   Do not filter rows during import.
4.  Execute `02_load_model.sql`.
5.  Execute `03_powerbi_views.sql`.
6.  Execute `04_business_questions.sql` when you want to run the example
    analyses.
7.  Connect Power BI to the same database and refresh the report.

## Modeling and analytical decisions

-   **Staging** preserves the original rows and source row ID.
-   **Fact table** retains every source transaction row. Customer ID is
    nullable.
-   **Customer dimension** contains one row per known customer. Its
    country is the customer's most frequently observed transaction
    country, with alphabetical tie-breaking; it is a proxy for
    describing the customer, not a transaction-level country history.
-   **Product dimension** has one row per distinct
    `(stock_code, description)` pair, including NULL descriptions. One
    stock code may have multiple descriptions.
-   **Country revenue** uses the country recorded on each transaction,
    avoiding attribution of all customer activity to a single proxy
    country.
-   **Product performance** aggregates by stock code before attaching
    descriptions. Multiple descriptions are combined into a single label
    to prevent join fan-out; ambiguous source descriptions cannot be
    assigned uniquely to individual sales lines with the available fact
    schema.
-   **Customer Pareto and new/repeat analysis** exclude unknown customer
    IDs from customer-level metrics, while those transactions remain in
    total sales/revenue metrics.
-   **AOV** is monthly net revenue divided by distinct invoices; it
    includes returns/adjustments.
-   **Profitability** cannot be calculated without cost or margin data.

## Validation benchmarks

For the CSV used during validation: - Staging rows: `541909` - Distinct
source IDs: `541909` - Fact rows: `541909` - Fact net revenue:
`9747747.93` - Customer dimension rows: `4372` - Product
code-description pairs: `5752` - Distinct stock codes in the
fact/product view: `4070` - AOV, monthly revenue, and new/repeat views:
`13` monthly rows each - Country revenue total: `9747747.93` -
Product-view revenue total: `9747747.93`

These are checks for the exact CSV version used. Recalculate them if the
source file changes.

## Limitations

-   Product results are at stock-code level because some codes have
    multiple descriptions.
-   Customer country is a most-frequent-country proxy, not historical
    transaction geography.
-   No cost data is provided, so profit and margin are not available.
-   Unknown customer IDs remain in overall sales but are excluded from
    identifiable-customer metrics.
-   Before committing the raw CSV to GitHub, check the source
    attribution/licensing and repository size limits. You can instead
    document the source and provide import instructions.
