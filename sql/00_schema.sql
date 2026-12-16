-- Star schema for the synthetic B2B churn / retention portfolio project.
-- Compatible with PostgreSQL; the same tables load into Power BI as a star model.

CREATE TABLE dim_customer (
    customer_id       INTEGER PRIMARY KEY,
    segment           VARCHAR(30) NOT NULL,
    region            VARCHAR(30) NOT NULL,
    industry          VARCHAR(40) NOT NULL,
    acquisition_month DATE NOT NULL,
    contract_type     VARCHAR(20) NOT NULL
);

CREATE TABLE fact_customer_month (
    month             DATE NOT NULL,
    customer_id       INTEGER NOT NULL REFERENCES dim_customer (customer_id),
    mrr               NUMERIC(12, 2) NOT NULL,
    active_flag       INTEGER NOT NULL,
    churned_flag      INTEGER NOT NULL,
    usage_score       NUMERIC(5, 1) NOT NULL,
    support_tickets   INTEGER NOT NULL,
    late_payment_flag INTEGER NOT NULL,
    PRIMARY KEY (month, customer_id)
);
