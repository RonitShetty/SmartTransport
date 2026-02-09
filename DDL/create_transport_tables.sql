USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA TRANSPORT;

-- 1. Routes: Defines the physical paths
CREATE OR REPLACE TABLE ROUTES (
    route_id INT PRIMARY KEY,
    route_name STRING NOT NULL,
    start_point STRING,
    end_point STRING,
    distance_km DECIMAL(10, 2)
);

-- 2. Buses: The assets
CREATE OR REPLACE TABLE BUSES (
    bus_id INT PRIMARY KEY,
    bus_number STRING NOT NULL,
    capacity INT,
    assigned_route_id INT,
    -- Note: Snowflake constraints are informational
    CONSTRAINT fk_bus_route FOREIGN KEY (assigned_route_id) REFERENCES ROUTES(route_id)
);

-- 3. Drivers: The employees
CREATE OR REPLACE TABLE DRIVERS (
    driver_id INT PRIMARY KEY,
    name STRING NOT NULL,
    license_number STRING UNIQUE,
    experience_years INT
);

-- 4. Schedules: The planned trips (The 'Bridge' table)
CREATE OR REPLACE TABLE SCHEDULES (
    schedule_id INT PRIMARY KEY,
    bus_id INT,
    driver_id INT,
    departure_time TIMESTAMP,
    arrival_time TIMESTAMP,
    schedule_date DATE,
    CONSTRAINT fk_sched_bus FOREIGN KEY (bus_id) REFERENCES BUSES(bus_id),
    CONSTRAINT fk_sched_driver FOREIGN KEY (driver_id) REFERENCES DRIVERS(driver_id)
);

-- 5. Passengers: The customers
CREATE OR REPLACE TABLE PASSENGERS (
    passenger_id INT PRIMARY KEY,
    name STRING,
    gender STRING,
    age INT
);

-- 6. Tickets: The transactions (Fact Table)
CREATE OR REPLACE TABLE TICKETS (
    ticket_id INT PRIMARY KEY,
    passenger_id INT,
    schedule_id INT,
    fare DECIMAL(10, 2),
    purchase_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
    CONSTRAINT fk_tkt_passenger FOREIGN KEY (passenger_id) REFERENCES PASSENGERS(passenger_id),
    CONSTRAINT fk_tkt_schedule FOREIGN KEY (schedule_id) REFERENCES SCHEDULES(schedule_id)
);