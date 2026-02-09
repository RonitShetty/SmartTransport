USE DATABASE SMART_TRANSPORTATION_SYSTEM;
USE SCHEMA TRANSPORT;

CALL sp_add_ticket(1, 1001, -5.00);
-- Output: "Error: Fare cannot be negative."

CALL sp_add_ticket(1, 1001, 25.50);
-- Output: "Success: Ticket [ID] added."

CALL sp_calculate_driver_bonus();
CALL sp_refresh_route_stats();

SELECT * FROM ANALYTICS.DRIVER_PERFORMANCE;
SELECT * FROM ANALYTICS.ROUTE_STATISTICS;
SELECT * FROM SECURITY.AUDIT_LOG;

