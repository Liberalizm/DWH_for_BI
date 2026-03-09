CREATE SCHEMA IF NOT EXISTS crm;

CREATE TABLE IF NOT EXISTS crm.raw_customers (
    customer_id INTEGER PRIMARY KEY,
    company_name TEXT NOT NULL,
    country TEXT NOT NULL,
    signup_date DATE NOT NULL
);
