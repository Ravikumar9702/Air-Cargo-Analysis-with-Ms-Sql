-- ============================================================
-- AirCargo Analysis - Converted to MS SQL Server (T-SQL)
-- ============================================================

CREATE DATABASE aircargo;
GO

USE aircargo;
GO


-- #3. Display all passengers who have traveled on routes 01 to 25
SELECT 
    *
FROM passengers_on_flights
WHERE route_id BETWEEN 1 AND 25;
GO


-- #4. Number of passengers and total revenue in business class
SELECT 
    customer_id,
    COUNT(customer_id)                      AS [No. of Passengers],
    SUM(no_of_tickets * Price_per_ticket)   AS [Total Revenue]
FROM ticket_details
WHERE class_id = 'Business'
GROUP BY customer_id;
GO


-- #5. Full name of each customer (first + last name)
SELECT 
    CONCAT(first_name, ' ', last_name) AS Name
FROM customer;
GO


-- #6. Customers who have registered AND booked a ticket
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    t.aircraft_id,
    t.class_id,
    t.brand
FROM customer c
INNER JOIN ticket_details t
    ON c.customer_id = t.customer_id;
GO


-- #7. Customers who flew with Emirates (first & last name)
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    t.brand
FROM customer c
INNER JOIN ticket_details t
    ON c.customer_id = t.customer_id
WHERE t.brand = 'Emirates';
GO


-- #8. Customers who traveled in Economy Plus class
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    p.aircraft_id,
    p.class_id,
    p.flight_num
FROM customer c
INNER JOIN passengers_on_flights p
    ON c.customer_id = p.customer_id
WHERE p.class_id = 'Economy Plus';
GO


-- #9. Determine whether total revenue has crossed 10,000
SELECT 
    CASE 
        WHEN SUM(no_of_tickets * price_per_ticket) > 10000 
            THEN 'Revenue has crossed 10000'
        ELSE 'Revenue is 10000 or below'
    END AS Revenue_Status
FROM ticket_details;
GO


-- #10. Create a new login/user and grant database access
-- Note: MS SQL Server uses CREATE LOGIN + CREATE USER (not MySQL's CREATE USER)
CREATE LOGIN mohit
    WITH PASSWORD = 'Kailash@10';
GO

USE aircargo;
GO

CREATE USER mohit FOR LOGIN mohit;
GO

-- Grant all permissions on the database
ALTER ROLE db_owner ADD MEMBER mohit;
GO


-- #11. Maximum ticket price for each class using window functions
SELECT DISTINCT
    class_id,
    MAX(price_per_ticket) OVER (PARTITION BY class_id) AS [Classwise Max Price]
FROM ticket_details;
GO


-- #12. Create an index on route_id for faster lookup, then query route 4
CREATE INDEX route4_passengers
    ON passengers_on_flights(route_id);
GO

SELECT 
    *
FROM passengers_on_flights
WHERE route_id = 4;
GO

-- View execution plan in MS SQL Server (use SET STATISTICS or SHOWPLAN)
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT 
    *
FROM passengers_on_flights
WHERE route_id = 4;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- To see graphical execution plan: use SSMS > Query > Include Actual Execution Plan
-- Or use: 
-- SET SHOWPLAN_ALL ON; 
-- GO
-- SELECT * FROM passengers_on_flights WHERE route_id = 4;
-- GO
-- SET SHOWPLAN_ALL OFF;

DROP INDEX route4_passengers
    ON passengers_on_flights;
GO


-- #13. View execution plan for route_id = 4 (repeat for reference)
-- Use SSMS "Include Actual Execution Plan" (Ctrl+M) and run:
SELECT 
    *
FROM passengers_on_flights
WHERE route_id = 4;
GO


-- #14. Total ticket price per customer per aircraft, with subtotals (ROLLUP)
-- Note: MS SQL Server uses ISNULL() instead of MySQL's IFNULL()
SELECT 
    ISNULL(CAST(customer_id AS VARCHAR(20)), 'Grand Total') AS Customer,
    ISNULL(CAST(aircraft_id AS VARCHAR(20)), 'Subtotal')    AS Aircraft_ID,
    SUM(price_per_ticket)                                   AS Total_Revenue
FROM ticket_details
GROUP BY ROLLUP(customer_id, aircraft_id);
GO


-- #15. Create a view for Business class customers and airline brand
CREATE VIEW v_ticket_details
AS
    SELECT
        customer_id,
        class_id,
        brand
    FROM ticket_details
    WHERE class_id = 'Business';
GO

SELECT * FROM v_ticket_details;
GO


-- #16. Stored procedure: routes with distance > 2000 miles
-- Note: MS SQL Server uses CREATE PROCEDURE (no DELIMITER needed)
CREATE PROCEDURE routes_more_than_2000
AS
BEGIN
    SELECT * 
    FROM routes
    WHERE distance_miles > 2000;
END;
GO

EXEC routes_more_than_2000;
GO


-- #17. Total tickets purchased and total price paid per customer
SELECT
    customer_id,
    SUM(no_of_tickets)                      AS Ticket_Purchased,
    SUM(no_of_tickets * price_per_ticket)   AS Total_Price_Paid
FROM ticket_details
GROUP BY customer_id;
GO


-- #18. Average number of passengers per flight route
SELECT
    route_id,
    ROUND(AVG(CAST(passenger_count AS FLOAT)), 2) AS Avg_Passengers
FROM (
    SELECT
        r.flight_num,
        r.route_id,
        COUNT(p.customer_id) AS passenger_count
    FROM routes r
    INNER JOIN passengers_on_flights p
        ON r.route_id = p.route_id
    GROUP BY r.route_id, r.flight_num
) AS route_details
GROUP BY route_id;
GO
