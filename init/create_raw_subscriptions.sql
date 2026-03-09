CREATE TABLE IF NOT EXISTS  crm.raw_subscriptions (
    sub_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES crm.raw_customers(customer_id),
    plan_type TEXT NOT NULL CHECK (plan_type IN ('Monthly', 'Annual')),
    start_date DATE NOT NULL,
    end_date DATE,
    amount NUMERIC(10,2) NOT NULL
);
