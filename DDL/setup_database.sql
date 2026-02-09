-- 1. Create the main database
CREATE DATABASE IF NOT EXISTS SMART_TRANSPORTATION_SYSTEM;

-- 2. Set the context to use this database
USE DATABASE SMART_TRANSPORTATION_SYSTEM;

-- 3. Create logical schemas to organize tables
-- TRANSPORT: For raw operational data (Buses, Drivers, Routes)
CREATE SCHEMA IF NOT EXISTS TRANSPORT;

-- ANALYTICS: For summary tables, reports, and data marts
CREATE SCHEMA IF NOT EXISTS ANALYTICS;

-- SECURITY: For user roles, permissions, and audit logs
CREATE SCHEMA IF NOT EXISTS SECURITY;

-- 4. Verification (Optional)
SHOW SCHEMAS;