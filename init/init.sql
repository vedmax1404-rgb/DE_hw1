BEGIN;

CREATE SCHEMA IF NOT EXISTS market_data;

CREATE TABLE IF NOT EXISTS market_data.treasury_exchange_rates (
    record_date DATE NOT NULL,
    effective_date DATE NOT NULL,
    country TEXT NOT NULL,
    currency TEXT NOT NULL,
    exchange_rate NUMERIC NOT NULL,
    src_line_nbr INTEGER NOT NULL,
    PRIMARY KEY (record_date, src_line_nbr)
);

COMMIT;
