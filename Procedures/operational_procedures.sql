USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA TRANSPORT;

-- ==========================================
-- 1. PROCEDURE: Add New Ticket (Safe Insert)
-- Purpose: Enforce "No Negative Fares" rule + Update Analytics automatically
-- ==========================================
CREATE OR REPLACE PROCEDURE sp_add_ticket(
    p_passenger_id INT,
    p_schedule_id INT,
    p_fare DECIMAL(10, 2)
)
RETURNS STRING
LANGUAGE SQL
AS
$$
DECLARE
    current_count INT;
BEGIN
    -- Business Rule 1: Prevent Negative Fares (Phase 7 Requirement)
    IF (p_fare < 0) THEN
        RETURN 'Error: Fare cannot be negative.';
    END IF;

    -- Generate a new Ticket ID (Simple Max + 1 logic for this demo)
    SELECT NVL(MAX(ticket_id), 5000) + 1 INTO :current_count FROM TICKETS;

    -- Insert the ticket
    INSERT INTO TICKETS (ticket_id, passenger_id, schedule_id, fare, purchase_time)
    VALUES (:current_count, :p_passenger_id, :p_schedule_id, :p_fare, CURRENT_TIMESTAMP());

    -- Business Rule 2: Auto-Update Audit Log (Phase 7 Requirement)
    INSERT INTO SECURITY.AUDIT_LOG (table_name, action_type, changed_by, details)
    VALUES ('TICKETS', 'INSERT', CURRENT_USER(), 'Added Ticket ID: ' || :current_count);

    RETURN 'Success: Ticket ' || :current_count || ' added.';
END;
$$;


-- ==========================================
-- 2. PROCEDURE: Calculate Driver Bonus
-- Purpose: Loop through drivers and update performance metrics
-- ==========================================
CREATE OR REPLACE PROCEDURE sp_calculate_driver_bonus()
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
    -- 1. Clear old performance data
    TRUNCATE TABLE ANALYTICS.DRIVER_PERFORMANCE;

    -- 2. Calculate trips per driver and insert into Analytics table
    INSERT INTO ANALYTICS.DRIVER_PERFORMANCE (driver_id, total_trips, avg_rating, bonus_eligible, last_calculated)
    SELECT 
        d.driver_id,
        COUNT(s.schedule_id) as total_trips,
        4.5 as avg_rating, -- Placeholder rating
        CASE 
            WHEN COUNT(s.schedule_id) > 10 THEN TRUE 
            ELSE FALSE 
        END as bonus_eligible, -- Logic: >10 trips = Bonus
        CURRENT_TIMESTAMP()
    FROM TRANSPORT.DRIVERS d
    LEFT JOIN TRANSPORT.SCHEDULES s ON d.driver_id = s.driver_id
    GROUP BY d.driver_id;

    RETURN 'Driver Performance Metrics Updated.';
END;
$$;


-- ==========================================
-- 3. PROCEDURE: Monthly Analytics Refresh
-- Purpose: Updates the Route Statistics table for dashboards
-- ==========================================
CREATE OR REPLACE PROCEDURE sp_refresh_route_stats()
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
    -- Aggregate total revenue per route
    MERGE INTO ANALYTICS.ROUTE_STATISTICS target
    USING (
        SELECT 
            r.route_id,
            SUM(t.fare) as total_rev,
            COUNT(t.ticket_id) as total_pax
        FROM TRANSPORT.ROUTES r
        JOIN TRANSPORT.BUSES b ON r.route_id = b.assigned_route_id
        JOIN TRANSPORT.SCHEDULES s ON b.bus_id = s.bus_id
        JOIN TRANSPORT.TICKETS t ON s.schedule_id = t.schedule_id
        GROUP BY r.route_id
    ) source
    ON target.route_id = source.route_id
    WHEN MATCHED THEN
        UPDATE SET total_revenue = source.total_rev, total_passengers = source.total_pax, last_updated = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN
        INSERT (route_id, total_revenue, total_passengers, last_updated)
        VALUES (source.route_id, source.total_rev, source.total_pax, CURRENT_TIMESTAMP());

    RETURN 'Route Statistics Refreshed.';
END;
$$;