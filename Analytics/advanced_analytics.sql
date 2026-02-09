USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA TRANSPORT;

-- ==========================================
-- LEVEL 4: SUBQUERIES (Queries inside Queries)
-- Objective: Filter data based on dynamic calculations
-- ==========================================

-- 1. Passengers spending ABOVE the average fare
-- Logic: First calculate avg fare (Inner Query), then compare everyone to it (Outer Query).
SELECT 
    p.name,
    t.fare,
    (SELECT AVG(fare) FROM TICKETS) as system_avg_fare
FROM TICKETS t
JOIN PASSENGERS p ON t.passenger_id = p.passenger_id
WHERE t.fare > (SELECT AVG(fare) FROM TICKETS);

-- 2. Routes that are longer than the average distance
-- Logic: Find routes that are outliers in terms of length.
SELECT 
    route_name,
    distance_km
FROM ROUTES
WHERE distance_km > (SELECT AVG(distance_km) FROM ROUTES)
ORDER BY distance_km DESC;

-- 3. Drivers with more experience than the average driver
SELECT 
    name, 
    experience_years 
FROM DRIVERS 
WHERE experience_years > (SELECT AVG(experience_years) FROM DRIVERS);


-- ==========================================
-- LEVEL 5: WINDOW FUNCTIONS (Analytics without Collapsing Rows)
-- Objective: Rank items and calculate running totals
-- ==========================================

-- 4. Rank Drivers by Experience (Dense Rank)
-- Logic: assign a rank (1, 2, 3...) based on experience.
-- DENSE_RANK() handles ties better than RANK() (e.g., if two drivers are #1, the next is #2, not #3).
SELECT 
    name,
    experience_years,
    DENSE_RANK() OVER (ORDER BY experience_years DESC) as experience_rank
FROM DRIVERS;

-- 5. Cumulative Revenue (Running Total)
-- Logic: Show how money accumulates ticket by ticket.
SELECT 
    ticket_id,
    purchase_time,
    fare,
    SUM(fare) OVER (ORDER BY purchase_time) as running_total_revenue
FROM TICKETS
ORDER BY purchase_time;

-- 6. Rank Routes by Efficiency (Revenue per km)
SELECT 
    r.route_name,
    SUM(t.fare) as total_revenue,
    r.distance_km,
    (SUM(t.fare) / NULLIF(r.distance_km, 0)) as revenue_per_km,
    RANK() OVER (ORDER BY (SUM(t.fare) / NULLIF(r.distance_km, 0)) DESC) as efficiency_rank
FROM TICKETS t
JOIN SCHEDULES s ON t.schedule_id = s.schedule_id
JOIN BUSES b ON s.bus_id = b.bus_id
JOIN ROUTES r ON b.assigned_route_id = r.route_id
GROUP BY r.route_name, r.distance_km;


-- ==========================================
-- LEVEL 6: VIEWS (Phase 5 - Reusable Virtual Tables)
-- Objective: Save complex queries so you don't have to re-type them.
-- ==========================================

USE SCHEMA ANALYTICS;

-- 7. View: Monthly Route Revenue
-- "Business users can just SELECT * FROM this view instead of writing Joins."
CREATE OR REPLACE VIEW vw_monthly_route_revenue AS
SELECT 
    r.route_name,
    MONTHNAME(t.purchase_time) as month,
    COUNT(t.ticket_id) as tickets_sold,
    SUM(t.fare) as total_revenue
FROM TRANSPORT.TICKETS t
JOIN TRANSPORT.SCHEDULES s ON t.schedule_id = s.schedule_id
JOIN TRANSPORT.BUSES b ON s.bus_id = b.bus_id
JOIN TRANSPORT.ROUTES r ON b.assigned_route_id = r.route_id
GROUP BY r.route_name, month;

-- 8. View: Driver Schedule Overview
-- "A helper view for the operations team."
CREATE OR REPLACE VIEW vw_driver_schedule AS
SELECT 
    d.name as driver_name,
    d.license_number,
    s.schedule_date,
    s.departure_time,
    r.route_name,
    b.bus_number
FROM TRANSPORT.SCHEDULES s
JOIN TRANSPORT.DRIVERS d ON s.driver_id = d.driver_id
JOIN TRANSPORT.BUSES b ON s.bus_id = b.bus_id
JOIN TRANSPORT.ROUTES r ON b.assigned_route_id = r.route_id;

SELECT * FROM ANALYTICS.vw_monthly_route_revenue ORDER BY total_revenue DESC;