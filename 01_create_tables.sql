-- Run in a NEW, EMPTY PostgreSQL database.
-- Then import online_retail.csv into public.staging_online_retail.
-- CSV source order: index, InvoiceNo, StockCode, Description, Quantity,
-- InvoiceDate, UnitPrice, CustomerID, Country.
-- Destination order: row_id, invoice_no, stock_code, description, quantity,
-- invoice_date, unit_price, customer_id, country.

CREATE TABLE public.staging_online_retail (
    row_id       INTEGER PRIMARY KEY,
    invoice_no   VARCHAR(20),
    stock_code   VARCHAR(20),
    description  TEXT,
    quantity     INTEGER,
    invoice_date TIMESTAMP,
    unit_price   NUMERIC(10, 2),
    customer_id  NUMERIC(10, 1),
    country      VARCHAR(100)
);

CREATE TABLE public.dim_customers (
    customer_id INTEGER PRIMARY KEY,
    country     VARCHAR(100)
);

-- A stock code can have multiple descriptions; NULL descriptions are retained.
CREATE TABLE public.dim_products (
    stock_code  VARCHAR(20) NOT NULL,
    description TEXT,
    CONSTRAINT uq_dim_products_stock_code_description
        UNIQUE NULLS NOT DISTINCT (stock_code, description)
);

CREATE TABLE public.fact_sales (
    invoice_no   VARCHAR(20),
    stock_code   VARCHAR(20),
    customer_id  INTEGER REFERENCES public.dim_customers(customer_id),
    quantity     INTEGER,
    unit_price   NUMERIC(10, 2),
    invoice_date TIMESTAMP
);

CREATE INDEX idx_staging_invoice_date ON public.staging_online_retail (invoice_date);
CREATE INDEX idx_staging_customer_id ON public.staging_online_retail (customer_id);
CREATE INDEX idx_fact_invoice_date ON public.fact_sales (invoice_date);
CREATE INDEX idx_fact_customer_id ON public.fact_sales (customer_id);
CREATE INDEX idx_fact_stock_code ON public.fact_sales (stock_code);
