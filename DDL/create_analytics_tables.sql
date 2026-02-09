USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA ANALYTICS;

-- 1. Driver Performance: Stores KPIs for drivers
CREATE OR REPLACE TABLE DRIVER_PERFORMANCE (
    driver_id INT,
    total_trips INT DEFAULT 0,
    avg_rating DECIMAL(3, 2),
    bonus_eligible BOOLEAN,
    last_calculated TIMESTAMP,
    CONSTRAINT fk_perf_driver FOREIGN KEY (driver_id) REFERENCES TRANSPORT.DRIVERS(driver_id)
);

-- 2. Route Statistics: Aggregated data for fast dashboarding
CREATE OR REPLACE TABLE ROUTE_STATISTICS (
    route_id INT,
    total_revenue DECIMAL(15, 2),
    total_passengers INT,
    efficiency_score DECIMAL(5,2),
    last_updated TIMESTAMP
);

-- Switch to Security Schema for Auditing
USE SCHEMA SECURITY;

-- 3. Audit Log: Tracks changes to critical tables (will use Triggers later)
CREATE OR REPLACE TABLE AUDIT_LOG (
    log_id INT AUTOINCREMENT PRIMARY KEY,
    table_name STRING,
    action_type STRING, -- INSERT, UPDATE, DELETE
    changed_by STRING,
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
    details STRING
);