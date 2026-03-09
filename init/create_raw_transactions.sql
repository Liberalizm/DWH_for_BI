CREATE TABLE IF NOT EXISTS crm.raw_transactions (
    tx_id INTEGER PRIMARY KEY,
    sub_id INTEGER NOT NULL REFERENCES crm.raw_subscriptions(sub_id),
    tx_date DATE NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('Success', 'Failed', 'Refunded'))
);
