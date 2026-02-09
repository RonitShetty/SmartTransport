USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA TRANSPORT;

-- ==========================================
-- LEVEL 1: BASIC SELECTS (The "Hello World")
-- Objective: Simple filtering and sorting
-- ==========================================

-- 1. List all buses assigned to routes (Basic Filtering)
-- "Which buses are driving long distances?"
SELECT * FROM ROUTES 
WHERE distance_km > 20 
ORDER BY distance_km DESC;

-- 2. Display schedules for a specific date
-- "Show me everything happening on Nov 1st, 2023"
SELECT * FROM SCHEDULES 
WHERE schedule_date = '2023-11-01'
ORDER BY departure_time ASC;

-- 3. Find Passengers with specific criteria
-- "Find all male passengers over 40"
SELECT passenger_id, name, age 
FROM PASSENGERS 
WHERE gender = 'M' AND age > 40;


-- ==========================================
-- LEVEL 2: JOIN-BASED TASKS (Connecting the dots)
-- Objective: Link tables to see the full picture
-- ==========================================

-- 4. Full Ticket Details (The "Master View")
-- "Show me the Ticket ID, Passenger Name, Route Name, and Fare"
SELECT 
    t.ticket_id,
    p.name AS passenger_name,
    r.route_name,
    t.fare,
    t.purchase_time
FROM TICKETS t
JOIN PASSENGERS p ON t.passenger_id = p.passenger_id
JOIN SCHEDULES s ON t.schedule_id = s.schedule_id
JOIN BUSES b ON s.bus_id = b.bus_id
JOIN ROUTES r ON b.assigned_route_id = r.route_id;

-- 5. Driver Schedules (Who is driving what?)
-- "List every driver and the bus they are assigned to"
SELECT 
    d.name AS driver_name,
    b.bus_number,
    r.route_name,
    s.departure_time
FROM SCHEDULES s
JOIN DRIVERS d ON s.driver_id = d.driver_id
JOIN BUSES b ON s.bus_id = b.bus_id
JOIN ROUTES r ON b.assigned_route_id = r.route_id
ORDER BY s.departure_time;


-- ==========================================
-- LEVEL 3: AGGREGATE TASKS (Summarizing Data)
-- Objective: Grouping data to find totals and averages
-- ==========================================

-- 6. Total Revenue per Route
-- "Which route makes the most money?"
SELECT 
    r.route_name,
    COUNT(t.ticket_id) AS total_tickets_sold,
    SUM(t.fare) AS total_revenue
FROM TICKETS t
JOIN SCHEDULES s ON t.schedule_id = s.schedule_id
JOIN BUSES b ON s.bus_id = b.bus_id
JOIN ROUTES r ON b.assigned_route_id = r.route_id
GROUP BY r.route_name
ORDER BY total_revenue DESC;

-- 7. Average Passengers per Bus Capacity
-- "Are we underutilizing our buses?"
SELECT 
    b.bus_number,
    b.capacity,
    COUNT(t.ticket_id) AS passengers_booked,
    (COUNT(t.ticket_id) / b.capacity) * 100 AS utilization_percentage
FROM BUSES b
LEFT JOIN SCHEDULES s ON b.bus_id = s.bus_id
LEFT JOIN TICKETS t ON s.schedule_id = t.schedule_id
GROUP BY b.bus_number, b.capacity;

-- 8. Monthly Ticket Count (Time-based aggregation)
-- "How many tickets did we sell in November?"
SELECT 
    MONTHNAME(purchase_time) AS month,
    COUNT(*) AS tickets_sold,
    SUM(fare) AS revenue
FROM TICKETS
GROUP BY MONTHNAME(purchase_time);