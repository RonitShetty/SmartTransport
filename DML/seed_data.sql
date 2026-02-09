USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA TRANSPORT;

-- 1. CLEANUP (Start fresh)
TRUNCATE TABLE TICKETS;
TRUNCATE TABLE SCHEDULES;
TRUNCATE TABLE BUSES;
TRUNCATE TABLE DRIVERS;
TRUNCATE TABLE PASSENGERS;
TRUNCATE TABLE ROUTES;

-- ==========================================
-- 2. CURATED ROUTES (50 Rows)
-- Logic: 5 Zones x 10 Types = 50 Unique Route Names
-- ==========================================
INSERT INTO ROUTES (route_id, route_name, start_point, end_point, distance_km)
WITH Zones AS (
    SELECT COLUMN1 as Zone FROM VALUES ('North'), ('South'), ('East'), ('West'), ('Central')
),
Types AS (
    SELECT COLUMN1 as Type, COLUMN2 as BaseDist FROM VALUES 
    ('Express', 25.0), ('Shuttle', 10.0), ('Loop', 5.0), ('Rapid', 15.0), ('Connector', 12.0),
    ('Night', 30.0), ('Link', 8.0), ('Transit', 20.0), ('Line', 18.0), ('Way', 7.0)
)
SELECT 
    ROW_NUMBER() OVER (ORDER BY Z.Zone, T.Type) as route_id,
    Z.Zone || ' ' || T.Type as route_name, -- e.g., "North Express"
    Z.Zone || ' Station',
    T.Type || ' Terminal',
    T.BaseDist + UNIFORM(1, 5, RANDOM(1)) -- Adds slight variance but keeps it realistic
FROM Zones Z, Types T;

-- ==========================================
-- 3. CURATED DRIVERS (50 Rows)
-- Logic: 10 First Names x 5 Last Names = 50 Unique Drivers
-- ==========================================
INSERT INTO DRIVERS (driver_id, name, license_number, experience_years)
WITH FirstNames AS (
    SELECT COLUMN1 as FN FROM VALUES ('James'), ('John'), ('Robert'), ('Michael'), ('William'), ('David'), ('Richard'), ('Joseph'), ('Thomas'), ('Charles')
),
LastNames AS (
    SELECT COLUMN1 as LN FROM VALUES ('Smith'), ('Johnson'), ('Williams'), ('Brown'), ('Jones')
)
SELECT 
    ROW_NUMBER() OVER (ORDER BY LN.LN, FN.FN) as driver_id,
    FN.FN || ' ' || LN.LN as name,
    'DL-' || LPAD(ROW_NUMBER() OVER (ORDER BY LN.LN, FN.FN)::VARCHAR, 5, '0'), -- DL-00001
    UNIFORM(1, 20, RANDOM(2))
FROM FirstNames FN, LastNames LN;

-- ==========================================
-- 4. CURATED PASSENGERS (50 Rows)
-- Logic: 10 First Names x 5 Last Names = 50 Unique Passengers
-- ==========================================
INSERT INTO PASSENGERS (passenger_id, name, gender, age)
WITH FirstNames AS (
    SELECT COLUMN1 as FN, COLUMN2 as Gender FROM VALUES 
    ('Mary', 'F'), ('Patricia', 'F'), ('Jennifer', 'F'), ('Linda', 'F'), ('Elizabeth', 'F'),
    ('James', 'M'), ('John', 'M'), ('Robert', 'M'), ('Michael', 'M'), ('William', 'M')
),
LastNames AS (
    SELECT COLUMN1 as LN FROM VALUES ('Miller'), ('Davis'), ('Garcia'), ('Rodriguez'), ('Wilson')
)
SELECT 
    ROW_NUMBER() OVER (ORDER BY LN.LN, FN.FN) as passenger_id,
    FN.FN || ' ' || LN.LN,
    FN.Gender,
    UNIFORM(18, 65, RANDOM(3))
FROM FirstNames FN, LastNames LN;

-- ==========================================
-- 5. CURATED BUSES (50 Rows)
-- Logic: 1 Bus per Route ID (1-50)
-- ==========================================
INSERT INTO BUSES (bus_id, bus_number, capacity, assigned_route_id)
SELECT 
    route_id + 200, -- Bus IDs start at 201
    'BUS-' || (route_id + 1000), -- BUS-1001
    CASE WHEN MOD(route_id, 2) = 0 THEN 50 ELSE 30 END, -- Even IDs = Big Bus, Odd = Small Bus
    route_id -- Assign Bus 1 to Route 1 directly
FROM ROUTES;

-- ==========================================
-- 6. CURATED SCHEDULES (50 Rows)
-- Logic: 1 Schedule per Bus/Driver pair
-- ==========================================
INSERT INTO SCHEDULES (schedule_id, bus_id, driver_id, departure_time, arrival_time, schedule_date)
SELECT 
    SEQ4() + 1000 as schedule_id,
    r.route_id + 200 as bus_id, -- Matches the Bus IDs generated above
    r.route_id as driver_id,    -- Matches Driver IDs (1-50)
    DATEADD(HOUR, 8, '2023-11-01'::TIMESTAMP) as dep_time, -- All start 8 AM
    DATEADD(HOUR, 9, '2023-11-01'::TIMESTAMP) as arr_time, -- All end 9 AM
    '2023-11-01'::DATE
FROM ROUTES r;

-- ==========================================
-- 7. CURATED TICKETS (50 Rows)
-- Logic: 1 Ticket per Passenger
-- ==========================================
INSERT INTO TICKETS (ticket_id, passenger_id, schedule_id, fare, purchase_time)
SELECT 
    p.passenger_id + 5000, -- Ticket IDs 5001+
    p.passenger_id,
    p.passenger_id + 999,  -- Maps Passenger 1 to Schedule 1000 (roughly)
    10.50, -- Flat fare for now (we update this in analytics later)
    CURRENT_TIMESTAMP()
FROM PASSENGERS p;