USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA ANALYTICS;

-- ==========================================
-- REPORT 1: Top 5 Busiest Routes
-- Insight: Where is the highest demand?
-- ==========================================
SELECT TOP 5
    r.route_name,
    COUNT(t.ticket_id) AS total_tickets,
    SUM(t.fare) AS total_revenue
FROM TRANSPORT.TICKETS t
JOIN TRANSPORT.SCHEDULES s ON t.schedule_id = s.schedule_id
JOIN TRANSPORT.BUSES b ON s.bus_id = b.bus_id
JOIN TRANSPORT.ROUTES r ON b.assigned_route_id = r.route_id
GROUP BY r.route_name
ORDER BY total_tickets DESC;

-- ==========================================
-- REPORT 2: Least Utilized Buses (Efficiency Check)
-- Insight: Which buses are running empty?
-- ==========================================
SELECT 
    b.bus_number,
    r.route_name,
    COUNT(t.ticket_id) AS passengers_carried,
    b.capacity
FROM TRANSPORT.BUSES b
LEFT JOIN TRANSPORT.SCHEDULES s ON b.bus_id = s.bus_id
LEFT JOIN TRANSPORT.TICKETS t ON s.schedule_id = t.schedule_id
JOIN TRANSPORT.ROUTES r ON b.assigned_route_id = r.route_id
GROUP BY b.bus_number, r.route_name, b.capacity
HAVING passengers_carried < 5  -- Threshold for "Low Utilization"
ORDER BY passengers_carried ASC;

-- ==========================================
-- REPORT 3: Peak Travel Hours
-- Insight: When do we need more buses?
-- ==========================================
SELECT 
    HOUR(s.departure_time) AS hour_of_day,
    COUNT(t.ticket_id) AS total_passengers,
    CASE 
        WHEN HOUR(s.departure_time) BETWEEN 7 AND 9 THEN 'Morning Rush'
        WHEN HOUR(s.departure_time) BETWEEN 17 AND 19 THEN 'Evening Rush'
        ELSE 'Off-Peak'
    END AS time_category
FROM TRANSPORT.TICKETS t
JOIN TRANSPORT.SCHEDULES s ON t.schedule_id = s.schedule_id
GROUP BY 1
ORDER BY 2 DESC;

-- ==========================================
-- REPORT 4: Passenger Demographics (Age Group Analysis)
-- Insight: Who is our target audience?
-- ==========================================
SELECT 
    CASE 
        WHEN age < 18 THEN 'Under 18'
        WHEN age BETWEEN 18 AND 25 THEN 'Young Adult (18-25)'
        WHEN age BETWEEN 26 AND 40 THEN 'Adult (26-40)'
        WHEN age BETWEEN 41 AND 60 THEN 'Middle Age (41-60)'
        ELSE 'Senior (60+)'
    END AS age_group,
    COUNT(passenger_id) AS passenger_count,
    ROUND(AVG(age), 1) AS avg_age_in_group
FROM TRANSPORT.PASSENGERS
GROUP BY 1
ORDER BY 2 DESC;