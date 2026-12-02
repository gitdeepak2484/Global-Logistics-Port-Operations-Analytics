-----------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE DATABASE Global_Logistics

SELECT DB_NAME() AS CURRENT_DB
-----------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------

-- SECTION 1. CRETAE TABLES
CREATE TABLE Shipments (
    Shipment_ID VARCHAR(50) NOT NULL PRIMARY KEY,
    Shipment_Date DATE NULL,
    Customer_ID VARCHAR(50) NULL,
    Container_ID VARCHAR(50) NULL,
    Carrier_ID VARCHAR(50) NULL,
    Origin_Port_ID VARCHAR(50) NULL,
    Destination_Port_ID VARCHAR(50) NULL,
    Vessel_ID VARCHAR(50) NULL,
    Shipment_Weight DECIMAL(18,2) NULL,
    Shipment_Status VARCHAR(50) NULL,
    Expected_Delivery_Date DATE NULL,
    Actual_Delivery_Date DATE NULL,
    Shipment_Date_Quality VARCHAR(50) NULL,
    Actual_Delivery_Date_Source VARCHAR(100) NULL,
    Origin_Port_Mapping_Status VARCHAR(50) NULL,
    Destination_Port_Mapping_Status VARCHAR(50) NULL
)

CREATE TABLE Container_master (
    Container_ID VARCHAR(50) PRIMARY KEY,
    Container_Number VARCHAR(30) NULL,
    Container_Type VARCHAR(50) NULL,
    Capacity INT NULL,
    Container_Status VARCHAR(30) NULL
)

CREATE TABLE Ports (
    Port_ID VARCHAR(30) NOT NULL PRIMARY KEY,
    Port_Name VARCHAR(100) NULL,
    Country VARCHAR(100) NULL,
    Port_Type VARCHAR(50) NULL,
    Port_Status VARCHAR(30) NULL
)

CREATE TABLE dbo.Vessel_Schedule (
    Vessel_ID VARCHAR(30) NOT NULL,
    Vessel_Name VARCHAR(100) NULL,
    Carrier_ID VARCHAR(30) NULL,
    Origin_Port_ID VARCHAR(30) NULL,
    Destination_Port_ID VARCHAR(30) NULL,
    Departure_Date DATE NULL,
    Arrival_Date DATE NULL,
    Vessel_Status VARCHAR(30) NULL,
    Arrival_Date_Quality VARCHAR(40) NULL,
    Origin_Port_Mapping_Status VARCHAR(40) NULL,
    Destination_Port_Mapping_Status VARCHAR(40) NULL
)

CREATE TABLE Warehouse_master (
    Warehouse_ID VARCHAR(30) NULL,
    Warehouse_Name VARCHAR(100) NULL,
    Warehouse_Location VARCHAR(100) NULL,
    Storage_Capacity INT NULL,
    Warehouse_Type VARCHAR(50) NULL
)

CREATE TABLE Carrier_master (
    Carrier_ID VARCHAR(30) NULL,
    Carrier_Name VARCHAR(100) NULL,
    Carrier_Type VARCHAR(50) NULL,
    Contact_Details VARCHAR(150) NULL,
    Service_Status VARCHAR(30) NULL
)

CREATE TABLE Customer_master (
    Customer_ID VARCHAR(30) NULL,
    Customer_Name VARCHAR(100) NULL,
    Customer_Type VARCHAR(50) NULL,
    Customer_Location VARCHAR(100) NULL,
    Contact_Details VARCHAR(150) NULL,
    Customer_Status VARCHAR(30) NULL
)

CREATE TABLE dbo.Custom_clearance (
    Clearance_ID VARCHAR(30) NULL,
    Shipment_ID VARCHAR(30) NULL,
    Clearance_Status VARCHAR(30) NULL,
    Clearance_Date DATE NULL,
    Customs_Fee DECIMAL(18,2) NULL
)

CREATE TABLE DeleiveryTracking (
    Tracking_ID VARCHAR(30) NULL,
    Shipment_ID VARCHAR(30) NULL,
    Current_Location VARCHAR(100) NULL,
    Delivery_Status VARCHAR(30) NULL,
    Delivery_Date DATE NULL,
    Expected_Delivery_Date DATE NULL,
    Expected_Delivery_Date_Check VARCHAR(50) NULL
)

CREATE TABLE CostAnalysis (
    Cost_ID VARCHAR(30) NULL,
    Shipment_ID VARCHAR(30) NULL,
    Transportation_Cost DECIMAL(18,2) NULL,
    Warehouse_Cost DECIMAL(18,2) NULL,
    Customs_Cost DECIMAL(18,2) NULL,
    Total_Logistics_Cost DECIMAL(18,2) NULL,
    Calculated_Total DECIMAL(18,2) NULL
)
-----------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------

-- SECTION 2. verify all TABLES CREATED
-- In our project, table names and table types are metadata; shipment dates, shipment IDs, and logistics costs are actual data.
-- -- INFORMATION_SCHEMA.TABLES is a built-in SQL Server view that provides metadata about tables and views.

SELECT TABLE_NAME FROM 
INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE='BASE TABLE'
ORDER BY TABLE_NAME


--- VERIFY ROWS COUNT FOR ALL TABLES

SELECT 'Shipments' AS Table_Name, COUNT(*) AS Total_Rows FROM Shipments
UNION ALL
SELECT 'Container_Master', COUNT(*) FROM Container_Master
UNION ALL
SELECT 'Ports', COUNT(*) FROM Ports
UNION ALL
SELECT 'Vessel_Schedule', COUNT(*) FROM Vessel_Schedule
UNION ALL
SELECT 'Warehouse_master', COUNT(*) FROM Warehouse_master
UNION ALL
SELECT 'Carrier_master', COUNT(*) FROM Carrier_master
UNION ALL
SELECT 'Customer_Master', COUNT(*) FROM Customer_Master
UNION ALL
SELECT 'Custom_clearance', COUNT(*) FROM Custom_clearance
UNION ALL
SELECT 'DeleiveryTracking', COUNT(*) FROM DeleiveryTracking
UNION ALL
SELECT 'CostAnalysis', COUNT(*) FROM CostAnalysis

-----------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------
------- SECTION 3 : DATA VALIDATION

--- Check missing and duplicate shipment IDs(SHIPMENTS,DeleiveryTracking,CostAnalysis, Custom_clearance)
SELECT COUNT(*) AS TOTAL_ROWS,
COUNT(SHIPMENT_ID) AS Non_Null_Shipment_IDs,
COUNT(*) - COUNT(SHIPMENT_ID) AS Missing_Shipment_IDs,
count(distinct shipment_id) as Unique_Shipment_IDs
FROM Shipments

-- 3.1 verify the missing and unique SHIPMENT_ID counts in Custom_clearance
SELECT COUNT(*) AS Total_Rows,
COUNT(Shipment_ID) AS Non_Null_Shipment_IDs,
COUNT(*) - COUNT(Shipment_ID) AS Missing_Shipment_IDs,
COUNT(DISTINCT Shipment_ID) AS Unique_Shipment_IDs
FROM Custom_clearance

-- verify the missing and unique SHIPMENT_ID counts in DeleiveryTracking
SELECT COUNT(*) AS Total_Rows,
COUNT(Shipment_ID) AS Non_Null_Shipment_IDs,
COUNT(*) - COUNT(Shipment_ID) AS Missing_Shipment_IDs,
COUNT(DISTINCT Shipment_ID) AS Unique_Shipment_IDs
FROM DeleiveryTracking

-- verify the missing and unique SHIPMENT_ID counts in CostAnalysis
SELECT COUNT(*) AS Total_Rows,
COUNT(Shipment_ID) AS Non_Null_Shipment_IDs,
COUNT(*) - COUNT(Shipment_ID) AS Missing_Shipment_IDs,
COUNT(DISTINCT Shipment_ID) AS Unique_Shipment_IDs
FROM CostAnalysis

--- Do the Shipment IDs actually match IN RESPECTIVE TABLES?
-- LEFT JOIN to find IDs in a related table that don't exist in the main shipment table.
-- CHECK IN CUSTOM_CLEARANCE
SELECT COUNT(DISTINCT C.SHIPMENT_ID) AS Unmatched_Shipment_IDs FROM CUSTOM_CLEARANCE AS C
LEFT JOIN SHIPMENTS AS S ON c.Shipment_ID = s.Shipment_ID
WHERE s.Shipment_ID IS NULL
-- Shipment_ID in dbo.Custom_clearance matches an ID in the main dbo.Shipments table.

-- CHECK IN CostAnalysis
SELECT COUNT(DISTINCT d.Shipment_ID) AS Unmatched_Shipment_IDs FROM CostAnalysis AS d
LEFT JOIN dbo.Shipments AS s ON d.Shipment_ID = s.Shipment_ID
WHERE s.Shipment_ID IS NULL


-- CHECK IN DeleiveryTracking
SELECT COUNT(DISTINCT d.Shipment_ID) AS Unmatched_Shipment_IDs FROM DeleiveryTracking AS d
LEFT JOIN dbo.Shipments AS s ON d.Shipment_ID = s.Shipment_ID
WHERE s.Shipment_ID IS NULL

--- 3.2 Container ID matching (SHIPMENTS -> CONTAINER_MASTER)
--- Container IDs used by shipments are missing from the container master.
SELECT COUNT(DISTINCT S.Container_ID) AS Unmatched_Container_ID FROM Shipments  AS S
LEFT JOIN dbo.Container_Master AS c ON C.Container_ID=S.Container_ID
WHERE s.Container_ID IS NULL

-- 3.3 Carrier ID matching  (SHIPMENTS -> Carrier_master)
SELECT COUNT(DISTINCT S.Carrier_ID) AS UnmatchedCarrier_ID FROM Shipments  AS S
LEFT JOIN Carrier_master AS c ON C.Carrier_ID=S.Carrier_ID
WHERE s.Carrier_ID IS NULL

-- 3.4 Customer ID matching (SHIPMENTS -> Customer_Master)
SELECT COUNT(DISTINCT s.Customer_ID) AS Unmatched_Customer_IDs FROM dbo.Shipments AS s
LEFT JOIN dbo.Customer_Master AS c ON s.Customer_ID = c.Customer_ID
WHERE c.Customer_ID IS NULL


-- 3.5 Origin Port ID matching (SHIPMENTS -> Ports)
SELECT COUNT(DISTINCT s.Origin_Port_ID) AS Unmatched_Origin_Port_IDs FROM dbo.Shipments AS s
LEFT JOIN dbo.Ports AS p ON s.Origin_Port_ID = p.Port_ID
WHERE p.Port_ID IS NULL

-- DISPLAY THOSE 19
SELECT DISTINCT s.Origin_Port_ID AS Unmatched_Origin_Port_IDs FROM dbo.Shipments AS s
LEFT JOIN dbo.Ports AS p ON s.Origin_Port_ID = p.Port_ID
WHERE p.Port_ID IS NULL

-- 3.6 check for Destination_Port_ID  (SHIPMENTS -> Ports)
SELECT COUNT(DISTINCT s.Destination_Port_ID) AS Unmatched_Destination_Port_IDs FROM dbo.Shipments AS s
LEFT JOIN dbo.Ports AS p ON s.Destination_Port_ID = p.Port_ID
WHERE p.Port_ID IS NULL

-- DISPLAY THOS 19
SELECT DISTINCT s.Destination_Port_ID AS Unmatched_Destination_Port_IDs FROM dbo.Shipments AS s
LEFT JOIN dbo.Ports AS p ON s.Destination_Port_ID = p.Port_ID
WHERE p.Port_ID IS NULL

-- 3.7 cHECK Vessel ID matching (SHIPMENTS -> Vessel_Schedule)
SELECT COUNT(DISTINCT s.Vessel_ID) AS Unmatched_Vessel_IDs FROM dbo.Shipments AS s
LEFT JOIN dbo.Vessel_Schedule AS v ON s.Vessel_ID = v.Vessel_ID
WHERE v.Vessel_ID IS NULL

--  3.8 (Vessel_Schedule ->  SHIPMENTS)
SELECT COUNT(DISTINCT v.Vessel_ID) AS Vessel_IDs_Not_IN_Shipments FROM dbo.Vessel_Schedule AS v
LEFT JOIN dbo.Shipments AS s ON v.Vessel_ID = s.Vessel_ID
WHERE s.Vessel_ID IS NULL

-----------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------

----- SECTION 4. BUSSINESS KPIs

-- KPI 1- Total Shipments: How many shipments are recorded in our logistics database. gives of understanding operational volume
SELECT count(DISTINCT SHIPMENT_ID) AS TOTAL_SHIPMENTS FROM SHIPMENTS

-- KPI 2 — On-Time Delivery Percentage: percentage of shipments delivered on or before their expected delivery date.
-- (NO.OF SHIPMENTS ON TIME/TOTAL VALID DATES SHIPMENTS)*100... DELIEVERY PERFORMANCE NEED VALID DATES SHIPMENTS
-- 60 / 80 becomes 0 before SQL Server multiplies it by 100. so use 100 * 60/80
-- include delivered status records because some may say Intansit and haveActual_Delivery_dates
SELECT 
COUNT(DISTINCT CASE WHEN Actual_Delivery_Date <=Expected_Delivery_Date and shipment_status='Delivered' THEN SHIPMENT_ID END) AS ON_TIME_SHIPMENTS,
COUNT(DISTINCT CASE WHEN Actual_Delivery_Date IS NOT NULL AND Expected_Delivery_Date IS NOT NULL THEN SHIPMENT_ID END) AS TOTAL_Shipments_With_Dates,
CAST(100.0 * COUNT(DISTINCT CASE WHEN Actual_Delivery_Date <=Expected_Delivery_Date and shipment_status='Delivered' THEN SHIPMENT_ID END)
        / NULLIF(COUNT(DISTINCT CASE WHEN Actual_Delivery_Date IS NOT NULL AND Expected_Delivery_Date IS NOT NULL THEN SHIPMENT_ID END),0)
        AS DECIMAL(6,2)) AS On_Time_Delivery_Percentage
FROM SHIPMENTS

---- KPI 3 — Shipment Delay Percentage: percentage of shipments delivered after their expected delivery date.
-- LATE_SHIPMENTS/TOTAL SHIPMENTS WITH VALID DATES * 100
-- nullif helps when there are zero shipments itt returns null avoiding error. if not it returns 1st argument.
SELECT 
COUNT(DISTINCT CASE WHEN Actual_Delivery_Date > Expected_Delivery_Date and (shipment_status = 'Delivered' or shipment_status='Delayed') THEN SHIPMENT_ID END) AS LATE_SHIPMENTS,
COUNT(DISTINCT CASE WHEN Actual_Delivery_Date IS NOT NULL AND Expected_Delivery_Date IS NOT NULL THEN SHIPMENT_ID END) AS TOTAL_Shipments_With_Dates,
CAST(100.0 * COUNT(DISTINCT CASE WHEN Actual_Delivery_Date > Expected_Delivery_Date and (shipment_status = 'Delivered' or shipment_status='Delayed') THEN SHIPMENT_ID END)
        / NULLIF(COUNT(DISTINCT CASE WHEN Actual_Delivery_Date IS NOT NULL AND Expected_Delivery_Date IS NOT NULL THEN SHIPMENT_ID END),0)
        AS DECIMAL(6,2)) AS Delay_shipment_Percentage
FROM SHIPMENTS

---KPI 4 — Average Transit Time : average number of days taken for shipments to travel from the start date to the end date.

--Before calculating the average, let's look at individual shipments and understand their transit durations.
SELECT SHIPMENT_ID, SHIPMENT_DATE,ACTUAL_DELIVERY_DATE,
DATEDIFF(DAY,SHIPMENT_DATE,ACTUAL_DELIVERY_DATE) AS TRANSIT_TIME FROM SHIPMENTS
WHERE ACTUAL_DELIVERY_DATE IS NOT NULL AND SHIPMENT_DATE IS NOT NULL
ORDER BY SHIPMENT_DATE

-- calculate Average Transit Time
SELECT COUNT(DISTINCT case when Shipment_date IS NOT NULL AND expected_delivery_date is not null and ACTUAL_DELIVERY_DATE IS NOT NULL AND Shipment_Status in ('Delivered','Delayed') and Shipment_Date_Quality='Valid_given_date'
then SHIPMENT_ID end) AS Shipments_FOR_Transit_Time,
CAST(AVG(CAST(DATEDIFF(DAY,SHIPMENT_DATE,ACTUAL_DELIVERY_DATE) AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Average_Transit_Time_Days FROM SHIPMENTS 
WHERE (SHIPMENT_DATE IS NOT NULL AND ACTUAL_DELIVERY_DATE IS NOT NULL AND Shipment_Status in ('Delivered','Delayed') and Shipment_Date_Quality='Valid_given_date')

/*12,959 shipments took 21.14 days from their recorded shipment date to delivery THEIR SHIPMENT TO CUSTOMER.*/

----- KPI 5: Port Congestion Rate: Port congestion happens when port operations are overloaded or ships and containers experience delays
/* CONGESTION REASONS: 1) port capacity or processing resources are insufficient to handle too many increased shipments
                       2) Vessel waiting time before berthing.(NOT AVAILABLE DATA)
                       3) Time spent waiting for loading or unloading.
                       4) Port capacity utilization(NOT AVAILABLE DATA)
VESSEL_SCHEDULE does not contain separate planned and actual departure/arrival columns, port waiting time, berth occupancy, queue duration, or port capacity.*/

-- display delayed vessels with no.of days from departure to arrival date. note we do not have planned arrival_date of vessel in destination 
SELECT 
    Vessel_ID,Vessel_Name,Vessel_Status,Departure_Date,Arrival_Date,Destination_Port_ID,
    DATEDIFF(DAY, Departure_Date, Arrival_Date) AS Departure_To_Arrival_Days
FROM dbo.Vessel_Schedule
WHERE Vessel_Status = 'Delayed'
ORDER BY Departure_Date;
/*Your delayed-vessel sample has departure-to-arrival intervals of 7–35 days. 
But merely vessel delay doesnt account for congestion rate*/

/*DELAYED VESSEL(ie from departure date to arrival date) NOT AUTOMATICLLY RESULT CONGESTION AT PORT.SO THIS DOESNT SUPPORT DIRECTLY PORT CONGESTION RATE*/

-- Daily recorded departures by origin port
SELECT Origin_Port_ID,
    CAST(Departure_Date AS DATE) AS Departure_Day,
    COUNT(*) AS Recorded_Departures
FROM dbo.Vessel_Schedule
WHERE Departure_Date IS NOT NULL
GROUP BY Origin_Port_ID, CAST(Departure_Date AS DATE)
ORDER BY Recorded_Departures DESC, Departure_Day

/*Supporting analysis available: Daily recorded departures by origin port, and delayed vessel records by origin port*/

/*Recommended additional data: Vessel arrival-at-port 'timestamp', berth-entry timestamp, berth capacity, and berth occupancy.*/


------  KPI 6 — Warehouse Utilization Percentage: measures how much of a warehouse’s available capacity is being used.
--- CAPACITY USED/TOTAL CAPACITY * 100
-- NOTE: THERE IS NO explicit COLUMN FOR  warehouse occupancy/CAPACITY USED AND we do not have measured UNITS how warehouse capacity is measured.

-- 1st we will profile the available capacity PER WAREHOUSE
SELECT WAREHOUSE_NAME,
    SUM(Storage_Capacity) AS Total_Warehouse_Capacity,
    AVG(CAST(Storage_Capacity AS DECIMAL(18,2))) AS Average_Warehouse_Capacity,
    MIN(Storage_Capacity) AS Minimum_Warehouse_Capacity,
    MAX(Storage_Capacity) AS Maximum_Warehouse_Capacity
FROM dbo.Warehouse_master
GROUP BY WAREHOUSE_NAME


/* Check whether When shipment at destination port with name matched the warehouse name at that destination port city
example, destination port is chennai port. So a shipment there goes to a warehouse with warelocation Chennai, India. 
THIS IS ONE POSSIBLE CONNECTION TO WAREHOUSE UTILIZATION ONLY NOT RELIABLE MEASURE*/

-- CHARINDEX() finds the position of a character or text inside another text value.
-- add another comma at last?helps prevent CHARINDEX() from returning zero for that case.
-- 'chennai, India': chennai at 0 position, ',' is at 1 position, 1-1 = 0 so left return chennai
SELECT
    p.Port_ID,p.Port_Name,p.Country AS Port_Country,
    w.Warehouse_ID,w.Warehouse_Name,w.Warehouse_Location,w.Storage_Capacity
FROM dbo.Ports p
INNER JOIN Warehouse_master w
ON p.Port_Name LIKE '%' + LEFT(w.Warehouse_Location, CHARINDEX(',', w.Warehouse_Location + ',') - 1)+ '%'
ORDER BY p.Port_Name, w.Warehouse_Name

-- GROUP SHIPMWNTS BY DESTINATION PORT BY SHIPMENT_STATUS AND COUNT THEIR NUMBER
SELECT Destination_Port_ID,
    Shipment_Status,
    COUNT(*) AS Shipment_Count
FROM Shipments
GROUP BY Destination_Port_ID, Shipment_Status
ORDER BY Destination_Port_ID,Shipment_Status


/*The available database contains warehouse capacity (Storage_Capacity) but does not contain actual occupied warehouse capacity 
or a direct relationship between shipments and the warehouses storing them.
Although we identified possible port-to-warehouse mappings, 
a shipment’s destination port does not confirm that the shipment was stored at the corresponding warehouse
EVEN IF THAT HAPPEN WE DO NOT HAVE actual occupied warehouse capacity. */


---- KPI 7 — Container Utilization Percentage: HOW MUCH OF CONTAINER AVAILABLE CAPACITY IS BEING USED.
-- % = USED CAPACITY / TOTAL CAPACITY * 100

SELECT
    COUNT(*) AS Total_Container_Records,
    COUNT(Capacity) AS Records_With_Capacity,
    MIN(Capacity) AS Minimum_Capacity,
    MAX(Capacity) AS Maximum_Capacity,
    (SELECT COUNT(*) FROM dbo.Shipments) AS Total_Shipments,
    (SELECT COUNT(Shipment_Weight) FROM dbo.Shipments) AS Shipments_With_Weight,
    (SELECT MIN(Shipment_Weight) FROM SHIPMENTS) AS MINIMUN_WEIGHT ,
    (SELECT MAX (Shipment_Weight)  FROM Shipments) AS MAXIMUM_WEIGHT
FROM dbo.Container_Master

-- Let's check how many shipment records match a registered container.
SELECT COUNT(*) AS TOTAL_CHIPMENTS,
COUNT(CM.Container_ID) AS MATCHED_CONTAINER_ID,
-- COUNT(*) counts every shipment row.; COUNT(cm.Container_ID) counts rows with a matched containe
COUNT(*) - COUNT(CM.Container_ID) AS UNMATCHED_CONTAINER_SHIPMENTS,
COUNT(DISTINCT S.Container_ID) AS UNIQUE_CONTAINERS_USED
FROM Shipments S
LEFT JOIN Container_master CM ON S.Container_ID=CM.Container_ID

-- understand how frequently each container appears in the shipment records
SELECT
    s.Container_ID,
    cm.Container_Type,
    cm.Capacity,
    COUNT(*) AS Shipment_Count,
    SUM(s.Shipment_Weight) AS Total_Shipment_Weight
FROM dbo.Shipments s
INNER JOIN dbo.Container_Master cm
    ON s.Container_ID = cm.Container_ID
GROUP BY
    s.Container_ID,
    cm.Container_Type,
    cm.Capacity
ORDER BY Shipment_Count DESC;


-- 
SELECT
    Shipment_Status,
    COUNT(*) AS Shipment_Count,
    COUNT(Container_ID) AS Shipments_With_Container,
    COUNT(Shipment_Weight) AS Shipments_With_Weight
FROM dbo.Shipments
GROUP BY Shipment_Status
ORDER BY Shipment_Count DESC;


/* Container Utilization Percentage: Not directly calculable.
The database contains 500 registered containers with recorded capacity values and 20,000 shipment records, all linked to registered containers.
WE HAVE shipment counts and cumulative shipment weights. 
CONTAINER UTILIZATION NEED: Container-level load measurements or compatible volume data, along with a defined measurement time, are required.*/


----- KPI 8 — Carrier SLA Compliance Percentage: the percentage of shipments handled by carriers that meet the agreed Service Level Agreement (SLA) requirements.
-- SLA is an agreed service standard, such as delivering a shipment by its promised delivery date.
-- SLA Compliance = Shipments meeting SLA/Eligible shipments * 100

-- know how many shipments have the carrier and date information required to compare actual delivery against the expected delivery date.
SELECT
    COUNT(*) AS Total_Shipments,
    COUNT(Carrier_ID) AS Shipments_With_Carrier,
    COUNT(Expected_Delivery_Date) AS Shipments_With_Expected_Date,
    COUNT(Actual_Delivery_Date) AS Shipments_With_Actual_Date,
    COUNT(CASE WHEN Expected_Delivery_Date IS NOT NULL AND Actual_Delivery_Date IS NOT NULL THEN 1 END) AS Shipments_With_Both_Dates
FROM Shipments

/*remaining 7,028 shipments have no actual delivery date, so we should not automatically classify them as SLA failures*/
-- identify delivered, in-transit, cancelled, and other shipments before deciding which records should be included in the SLA compliance denominator.
SELECT Shipment_Status, COUNT(*) AS Shipment_Count FROM Shipments
GROUP BY Shipment_Status
ORDER BY Shipment_Count DESC

-- Check statuses of shipments that have both dates
SELECT Shipment_Status, COUNT(*) AS Shipments_With_Both_Dates
FROM Shipments
WHERE Expected_Delivery_Date IS NOT NULL AND Actual_Delivery_Date IS NOT NULL
GROUP BY Shipment_Status
ORDER BY Shipments_With_Both_Dates DESC

-- Calculate the on-time and late delivered shipments and delivery_date_compliance
-- database does not contain a separate contractual SLA target for each carrier. Therefore, the project uses delivery-date compliance as a proxy
SELECT
    COUNT(*) AS Eligible_Delivered_Shipments,
    SUM(CASE WHEN Actual_Delivery_Date <= Expected_Delivery_Date THEN 1 ELSE 0 END) AS On_Time_Shipments,
    SUM(CASE WHEN Actual_Delivery_Date > Expected_Delivery_Date THEN 1 ELSE 0 END) AS Late_Shipments,
    CAST(100.0 * SUM(CASE WHEN Actual_Delivery_Date <= Expected_Delivery_Date THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS Delivery_Date_Compliance_Percentage
FROM dbo.Shipments
WHERE Shipment_Status = 'Delivered' AND Expected_Delivery_Date IS NOT NULL AND Actual_Delivery_Date IS NOT NULL

/*OF 10,974 DELIVERED SHIPMENTS WITH BOTH DATES PRESENT, 4737 SHIPMENTS DELIVERED ON_TIME AND 6237 DELIVERED LATE
CARRIER SLA % USES EXPECTED_DATE CALCULATION AS SEPERATE CONTRACTUAL AGREEMENT SLA TARGET IS NOT DEFINED IN DATABASE*/


----- KPI 9 — Transportation Cost per Shipment
-- Transportation Cost per Shipment = TOTAL TRANSPORTATION COST / NO.OF SHIPMENTS * 100
--- We need to know how many cost records have valid transportation costs and avoid calculating an average from missing values.

SELECT
    COUNT(*) AS Total_Cost_Records,
    COUNT(Shipment_ID) AS Records_With_Shipment_ID,
    COUNT(Transportation_Cost) AS Records_With_Transportation_Cost,
    SUM(Transportation_Cost) AS Total_Transportation_Cost,
    AVG(Transportation_Cost) AS Average_Transportation_Cost,
    MIN(Transportation_Cost) AS Minimum_Transportation_Cost,
    MAX(Transportation_Cost) AS Maximum_Transportation_Cost
FROM CostAnalysis

-- Check for duplicate shipment cost records
SELECT COUNT(*) AS Total_Cost_Records, COUNT(DISTINCT Shipment_ID) AS Distinct_Shipments,
COUNT(*) - COUNT(DISTINCT Shipment_ID) AS Extra_Records FROM dbo.CostAnalysis

-- identified 47 extra cost records across 47 shipment IDs IE, IDENTIFY REPEATED SHIPMENTS
SELECT Shipment_ID, COUNT(*) AS Cost_Record_Count, SUM(Transportation_Cost) AS Combined_Transportation_Cost
FROM CostAnalysis
GROUP BY Shipment_ID
HAVING COUNT(*) > 1
ORDER BY Cost_Record_Count DESC, Shipment_ID
/*SHP1000346 two transportation costs were: 50,987.30 + 50,293.13=101,280.43 */

-- Inspect the individual cost records OF SHIPMENTS WITH REPEATED SHIPMENTS_IDs
SELECT * FROM CostAnalysis
WHERE Shipment_ID IN 
-- QUERY SHIPMENTS WITH REPEATED SHIPMENTS_IDs
( SELECT Shipment_ID FROM dbo.CostAnalysis GROUP BY Shipment_ID HAVING COUNT(*) > 1)
ORDER BY Shipment_ID, Cost_ID
/*ALL SHIPMENTS_IDs WHICH ARE REAPETED HAVE DIFFERENT TRANSPORTATION AND WAREHOUSE COSTS
EX: SHP1000346 HAD DIFFERENT TRANSPORTATION_COST AND WAREHOUSE_COST BUT SAME CUSTOMS_COST SO WE CANNOT ASSUME WHICH IS DUPLICATE*/

--- Check whether the 47 records were added later BY Investigate the Cost_ID prefixes IE,INSPECT PATTERN OF 47 SHIPMENTS
SELECT LEFT(Cost_ID, 6) AS Cost_ID_Prefix,
    COUNT(*) AS Record_Count,
    COUNT(DISTINCT Shipment_ID) AS Distinct_Shipments,
    SUM(Transportation_Cost) AS Total_Transportation_Cost
FROM dbo.CostAnalysis
-- group the records by ID prefix.
GROUP BY LEFT(Cost_ID, 6)
ORDER BY Cost_ID_Prefix
/*THERE ARE 48 RECORDS WHO'S COST_ID PATTERN STARTS WITH CST102*/

-- 
SELECT Cost_ID, Shipment_ID
FROM dbo.CostAnalysis
WHERE Cost_ID LIKE 'CST102%'
ORDER BY Cost_ID;

/*we wanted to compare one cost record against another record belonging to the same shipment.
A self-join is when a table is joined to itself..*/
SELECT
    c1.Cost_ID AS Original_Cost_ID,
    c1.Shipment_ID,
    c1.Transportation_Cost AS Original_Transportation_Cost,
    c2.Cost_ID AS CST102_Cost_ID,
    c2.Transportation_Cost AS CST102_Transportation_Cost
FROM dbo.CostAnalysis AS c1
INNER JOIN dbo.CostAnalysis AS c2
    ON c1.Shipment_ID = c2.Shipment_ID
WHERE (c1.Cost_ID LIKE 'CST100%' OR c1.Cost_ID LIKE 'CST101%')
  AND c2.Cost_ID LIKE 'CST102%'
ORDER BY c1.Shipment_ID;
/*All 47 repeated shipment pairs have different values in at least one OF 4 cost field. 
Therefore, none of these pairs is an exact duplicate across all four cost fields.
EAXMPLE, shipment SHP1000346 has two transportation costs: 50,987.30 and 50,293.13. We cannot assume one is correct and delete the other*/

--- Calculate transportation cost per shipment
SELECT
    SUM(Transportation_Cost) AS Total_Recorded_Transportation_Cost,
    COUNT(DISTINCT Shipment_ID) AS Distinct_Shipments,
    CAST(SUM(Transportation_Cost) * 1.0/ NULLIF(COUNT(DISTINCT Shipment_ID), 0 AS DECIMAL(18,2)) AS Transportation_Cost_Per_Shipment
FROM dbo.CostAnalysis;


------- KPI 10 — Total Logistics Cost.: total recorded logistics expenditure.
-- CostAnalysis table contains transportation, warehouse, and customs costs = TOTAL LOGISTICS COST
SELECT
    COUNT(*) AS Total_Cost_Records,
    COUNT(Warehouse_Cost) AS Records_With_Warehouse_Cost,
    COUNT(Customs_Cost) AS Records_With_Customs_Cost,
    COUNT(Total_Logistics_Cost) AS Records_With_Total_Logistics_Cost,
    SUM(Transportation_Cost) AS Total_Transportation_Cost,
    SUM(Warehouse_Cost) AS Total_Warehouse_Cost,
    SUM(Customs_Cost) AS Total_Customs_Cost,
    SUM(Total_Logistics_Cost) AS Total_Recorded_Logistics_Cost
FROM dbo.CostAnalysis;

SELECT
    COUNT(*) AS Total_Cost_Records,
    SUM(CASE WHEN ABS(Total_Logistics_Cost - (Transportation_Cost + Warehouse_Cost + Customs_Cost)) <= 0.01 THEN 1 ELSE 0 END) AS Records_Matching_Components,
    SUM(CASE WHEN ABS(Total_Logistics_Cost - (Transportation_Cost + Warehouse_Cost + Customs_Cost)) > 0.01 THEN 1 ELSE 0 END) AS Records_Not_Matching_Components
FROM dbo.CostAnalysis;

/*The CostAnalysis table contains 20,047 records. All records have non-NULL transportation, warehouse, customs, and total logistics cost values.
Validation confirmed that all 20,047 stored totals agree with the sum of their three component costs within a tolerance of 0.01. 
Total recorded logistics cost is 3,748,707,465.66. Result remains subject to validation of the 47 repeated shipment cost records identified during KPI 9.*/



------- KPI 11 — Customs Clearance Time>: how long a shipment takes to complete customs clearance.

--Customs clearance status and date completeness. Understand how many records are cleared, pending, or held, and how many have a clearance date.

SELECT Clearance_Status,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Clearance_Date IS NOT NULL THEN 1 ELSE 0 END) AS Records_With_Clearance_Date,
    SUM(CASE WHEN Clearance_Date IS NULL THEN 1 ELSE 0 END) AS Records_Missing_Date
FROM dbo.Custom_clearance
GROUP BY Clearance_Status
ORDER BY Clearance_Status;
/*SHIPMENTS WITH CLEARED STATUS HAVING CLEARANCE_DATE ARE 10,754. THIS ARE ELIGIBLE FOR CUSTOM_CLEARANCE_TIME CALCULATION*/

--- Identify distinct cleared STATUS shipments with zero, one, or multiple eligible voyages(VESSEL_IDs).
WITH EligibleVoyages AS (SELECT S.Shipment_ID,COUNT(*) AS Eligible_Voyage_Count
FROM dbo.Shipments AS S
INNER JOIN dbo.Vessel_Schedule AS VS ON S.Vessel_ID = VS.Vessel_ID
        AND S.Carrier_ID = VS.Carrier_ID
        AND S.Origin_Port_ID = VS.Origin_Port_ID
        AND S.Destination_Port_ID = VS.Destination_Port_ID
        AND VS.Departure_Date >= S.Shipment_Date
        AND VS.Arrival_Date IS NOT NULL
GROUP BY S.Shipment_ID
),
ClearedShipments AS ( SELECT DISTINCT Shipment_ID FROM dbo.Custom_clearance
    WHERE Clearance_Status = 'Cleared' AND Clearance_Date IS NOT NULL
)
SELECT COUNT(*) AS Distinct_Cleared_Shipment_IDs,
    SUM(CASE WHEN E.Shipment_ID IS NULL THEN 1 ELSE 0 END) AS No_Eligible_Voyage,
    SUM(CASE WHEN E.Eligible_Voyage_Count = 1 THEN 1 ELSE 0 END) AS One_Eligible_Voyage,
    SUM(CASE WHEN E.Eligible_Voyage_Count > 1 THEN 1 ELSE 0 END) AS Multiple_Eligible_Voyages
FROM ClearedShipments AS C
LEFT JOIN EligibleVoyages AS E ON C.Shipment_ID = E.Shipment_ID


-- average number of days between  vesselschedule (arrival_date) with cleared status and customs clearance (clearance_date) for eligible shipments
CREATE OR ALTER VIEW vw_Customs_Clearance_Time_KPI
AS
WITH EligibleVoyages AS ( SELECT S.Shipment_ID,
        MIN(VS.Arrival_Date) AS Arrival_Date,
        COUNT(*) AS Eligible_Voyage_Count FROM dbo.Shipments AS S
    INNER JOIN dbo.Vessel_Schedule AS VS
        ON S.Vessel_ID = VS.Vessel_ID
        AND S.Carrier_ID = VS.Carrier_ID
        AND S.Origin_Port_ID = VS.Origin_Port_ID
        AND S.Destination_Port_ID = VS.Destination_Port_ID
        AND VS.Departure_Date >= S.Shipment_Date
        AND VS.Arrival_Date IS NOT NULL
    GROUP BY S.Shipment_ID
),
OneClearancePerShipment AS ( SELECT Shipment_ID, MIN(Clearance_Date) AS Clearance_Date
    FROM dbo.Custom_clearance
    WHERE Clearance_Status = 'Cleared' AND Clearance_Date IS NOT NULL
    GROUP BY Shipment_ID
    HAVING COUNT(DISTINCT Clearance_Date) = 1
)
SELECT COUNT(*) AS Valid_Shipments,
    CAST(AVG(CAST(DATEDIFF(DAY, E.Arrival_Date, C.Clearance_Date) AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS Avg_Arrival_To_Clearance_Days,
    MIN(DATEDIFF(DAY, E.Arrival_Date, C.Clearance_Date)) AS Min_Days,
    MAX(DATEDIFF(DAY, E.Arrival_Date, C.Clearance_Date)) AS Max_Days
FROM EligibleVoyages AS E
INNER JOIN OneClearancePerShipment AS C ON E.Shipment_ID = C.Shipment_ID
WHERE E.Eligible_Voyage_Count = 1 AND E.Arrival_Date <= C.Clearance_Date

SELECT * FROM vw_Customs_Clearance_Time_KPI


/*The KPI measures the number of days between scheduled vessel arrival and customs clearance date for the records included in the calculation.
Because the source data does not contain an explicit customs-process start date, 
this is an arrival-to-clearance proxy, not a confirmed measure of actual customs processing time.*/



------- KPI 12 — Delivery Success Rate: Delivery Success Rate} = Delivered Shipments / Total Shipments * 100

-- use the status counts to identify successful deliveries and distinguish them from shipments still in transit, booked
SELECT Shipment_Status, COUNT(*) AS Shipment_Count
FROM dbo.Shipments
GROUP BY Shipment_Status
ORDER BY Shipment_Count DESC;

SELECT Delivery_Status, COUNT(*) AS Tracking_Records,COUNT(DISTINCT Shipment_ID) AS Distinct_Shipments
FROM dbo.DeleiveryTracking
GROUP BY Delivery_Status
ORDER BY Tracking_Records DESC


--- let's identify how many shipments marked Delivered in dbo.Shipments also have at least one Delivered tracking record.
SELECT COUNT(*) AS Total_Shipments,
    SUM(CASE WHEN S.Shipment_Status = 'Delivered' THEN 1 ELSE 0 END) AS Shipment_Table_Delivered,
    SUM(CASE WHEN D.Shipment_ID IS NOT NULL THEN 1 ELSE 0 END) AS Delivered_In_Both_Tables,
    SUM(CASE WHEN S.Shipment_Status = 'Delivered' AND D.Shipment_ID IS NULL THEN 1 ELSE 0 END) AS Delivered_Without_Delivered_Tracking,
    SUM(CASE WHEN S.Shipment_Status <> 'Delivered' AND D.Shipment_ID IS NOT NULL THEN 1 ELSE 0 END) AS Tracking_Delivered_But_Other_Shipment_Status
FROM dbo.Shipments AS S
LEFT JOIN ( SELECT DISTINCT Shipment_ID FROM dbo.DeleiveryTracking
WHERE Delivery_Status = 'Delivered'
) AS D ON S.Shipment_ID = D.Shipment_ID

--
SELECT COUNT(*) AS Total_Shipments,
    SUM(CASE WHEN Shipment_Status = 'Delivered' THEN 1 ELSE 0 END) AS Successful_Deliveries,
    CAST(100.0 * SUM(CASE WHEN Shipment_Status = 'Delivered' THEN 1 ELSE 0 END)/ NULLIF(COUNT(*), 0)AS DECIMAL(5,2)) AS Delivery_Success_Rate_Percentage
FROM Shipments

-------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------

--- SECTION 5 : Analytical queries 

--- Analytical Query 5.1: Carrier-wise Shipment Performance
-- A CARRIER handles many shipments. Management wants to compare their performance : HOW MANY SHIPMENTS, ONTIME_DELIVERED, DELAYED, DELIVERY % 
-- A carrire carries multiple shipments - so may have valid dates to perform carrier delivery performance, so shipments may not classify 
ALTER View vw_Carrier_Shipment_Performance
AS
SELECT C.Carrier_Name, COUNT(DISTINCT CASE WHEN S.EXPECTED_DELIVERY_DATE IS NOT NULL AND S.Shipment_Date_Quality='Valid_given_date' THEN S.Shipment_ID END) AS TOTAL_SHIPMENTS,
SUM(CASE WHEN S.Actual_delivery_date<=S.expected_delivery_date and S.Shipment_Status = 'Delivered' and S.Expected_Delivery_Date is not null and S.Actual_Delivery_Date is not null THEN 1 ELSE 0 END ) AS Ontime_Delivered_Shipments,
SUM(CASE WHEN S.Actual_delivery_date>S.expected_delivery_date and S.Shipment_Date_Quality='Valid_given_date' and S.Expected_Delivery_Date is not null and S.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END ) AS Delayed_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Cancelled' and S.Actual_Delivery_Date is null and S.Expected_Delivery_Date is not null and S.Shipment_Date_Quality='Valid_given_date' THEN 1 ELSE 0 END ) AS Cancelled_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Booked' and S.Shipment_Date_Quality='Valid_given_date'  and S.Actual_Delivery_Date is null and S.Expected_Delivery_Date is not null THEN 1 ELSE 0 END ) AS In_Booked_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'In Transit' and S.Actual_Delivery_Date is null and S.Shipment_Date_Quality='Valid_given_date' AND S.Expected_Delivery_Date is not null THEN 1 ELSE 0 END ) AS In_Transit_Shipments,
SUM(CASE WHEN S.Shipment_Status IS NULL THEN 1 ELSE 0 end) AS No_status_shipments,
CAST(100.0*SUM(CASE WHEN S.Actual_delivery_date<=S.expected_delivery_date and S.Shipment_Status = 'Delivered' and S.Expected_Delivery_Date is not null and S.Actual_Delivery_Date is not null THEN 1 ELSE 0 END )  
        / NULLIF(COUNT(*),0) AS DECIMAL(5,2)) AS OnTimeDelivery_percentage,
CAST(100.0 * SUM(CASE WHEN S.Actual_delivery_date>S.expected_delivery_date and S.Shipment_Date_Quality='Valid_given_date' and S.Expected_Delivery_Date is not null and S.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)AS DECIMAL(5,2)) AS Delay_Percentage,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Cancelled' and S.Actual_Delivery_Date is null and S.Expected_Delivery_Date is not null and S.Shipment_Date_Quality='Valid_given_date' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)AS DECIMAL(5,2)) AS Cancelled_Percentage,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Booked' and S.Shipment_Date_Quality='Valid_given_date'  and S.Actual_Delivery_Date is null and S.Expected_Delivery_Date is not null THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)AS DECIMAL(5,2)) AS In_Booked_Percentage,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'In Transit' and S.Actual_Delivery_Date is null and S.Shipment_Date_Quality='Valid_given_date' AND S.Expected_Delivery_Date is not null THEN 1 ELSE 0 END )
            / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS In_Transit_Shipment_percentage
FROM Carrier_master C
INNER JOIN SHIPMENTS S ON S.Carrier_ID=C.Carrier_ID
GROUP BY C.CARRIER_NAME

SELECT * from vw_Carrier_Shipment_Performance
order by Ontime_Delivered_Shipments desc


---  Analytical Query 5.2 — Port-wise shipment performance:
--- Analytical Query 5.2.1 : Origin-Port Shipment Performance

create or alter view vw_Origin_Port_Shipment_Performance
as
SELECT
P.Port_Name AS Origin_Port,
COUNT(*) AS Total_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Delivered' THEN 1 ELSE 0 END) AS Delivered_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Booked' THEN 1 ELSE 0 END) AS Booked_Shipments,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Delivered' THEN 1 ELSE 0 END)/ NULLIF(COUNT(*), 0)AS DECIMAL(5,2)) AS Delivered_Percentage,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END)/ NULLIF(COUNT(*), 0)AS DECIMAL(5,2)) AS Delay_Percentage,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Cancelled' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS Cancellation_Percentage
FROM Shipments AS S
INNER JOIN Ports AS P ON S.Origin_Port_ID = P.Port_ID
GROUP BY P.Port_Name

select * from vw_Origin_Port_Shipment_Performance
order by Cancelled_Shipments desc


--- Analytical Query 5.2.2 — Destination-Port Shipment Performance.
CREATE OR ALTER VIEW vw_Destination_Port_Shipment_Performance
AS
SELECT
P.Port_Name AS Destination_Port,
COUNT(*) AS Total_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Delivered' THEN 1 ELSE 0 END) AS Delivered_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled_Shipments,
SUM(CASE WHEN S.Shipment_Status = 'Booked' THEN 1 ELSE 0 END) AS Booked_Shipments,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Delivered' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS Delivered_Percentage,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS Delay_Percentage,
CAST(100.0 * SUM(CASE WHEN S.Shipment_Status = 'Cancelled' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS DECIMAL(5,2)) AS Cancellation_Percentage
FROM dbo.Shipments AS S
INNER JOIN dbo.Ports AS P ON S.Destination_Port_ID = P.Port_ID
GROUP BY P.Port_Name

SELECT * FROM vw_Destination_Port_Shipment_PerformancE
ORDER BY Cancelled_Shipments DESC


-- -- Analytical Query 5.2.3: Consolidated Port Performance View

CREATE OR ALTER VIEW dbo.vw_Consolidated_Port_Performance
AS
-- this CTE ACTIVITY lets us analyze each port's activity regardless of whether that port was the origin or destination.
WITH PortActivity AS ( SELECT S.Origin_Port_ID AS Port_ID,S.Shipment_ID, S.Shipment_Status FROM dbo.Shipments AS S 
WHERE S.Origin_Port_ID IS NOT NULL AND S.Shipment_Status IS NOT NULL
-- UNION ALL preserves all rows.
UNION ALL
SELECT S.Destination_Port_ID AS Port_ID,  S.Shipment_ID, S.Shipment_Status
FROM dbo.Shipments AS S
WHERE S.Destination_Port_ID IS NOT NULL AND S.Shipment_Status IS NOT NULL
),
-- This is where the combined activity becomes one summary row per port. ie, 1 grain = 1 port
-- The first CTE prepares the activity records. The second CTE summarizes those records by PORT
PortSummary AS (SELECT P.Port_ID,
P.Port_Name,
COUNT(*) AS Total_Shipments_Handled,
SUM(CASE WHEN PA.Shipment_Status = 'Delivered' THEN 1 ELSE 0 END) AS Delivered_Shipments,
SUM(CASE WHEN PA.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Shipments,
SUM(CASE WHEN PA.Shipment_Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled_Shipments,
SUM(CASE WHEN PA.Shipment_Status='In Transit' THEN 1 ELSE 0 END) AS In_Transit_Shipments,
 SUM(CASE WHEN PA.Shipment_Status = 'Booked' THEN 1 ELSE 0 END) AS Booked_Shipments,
SUM(CASE WHEN PA.Shipment_Status = 'Delivered' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS Delivered_Percentage,
SUM(CASE WHEN PA.Shipment_Status = 'Delayed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS Delayed_Percentage,
SUM(CASE WHEN PA.Shipment_Status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS Cancelled_Percentage,
SUM(CASE WHEN PA.Shipment_Status = 'In Transit' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT PA.Shipment_ID), 0) AS In_Transit_Percentage,
SUM(CASE WHEN PA.Shipment_Status = 'Booked' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(DISTINCT PA.Shipment_ID), 0) AS Booked_Percentage
FROM PortActivity AS PA
INNER JOIN dbo.Ports AS P ON PA.Port_ID = P.Port_ID
WHERE PA.Port_ID IS NOT NULL
GROUP BY P.Port_ID, P.Port_Name
)
SELECT
Port_ID,
Port_Name,
Total_Shipments_Handled,
Delivered_Shipments,
Delayed_Shipments,
Cancelled_Shipments,
In_Transit_Shipments,
Booked_Shipments,
CAST(Delivered_Percentage AS DECIMAL(5,2)) AS Delivered_Percentage,
CAST(Delayed_Percentage AS DECIMAL(5,2)) AS Delayed_Percentage,
CAST(Cancelled_Percentage AS DECIMAL(5,2)) AS Cancelled_Percentage,
CAST(In_Transit_Percentage AS DECIMAL(5,2)) AS In_Transit_Percentage,
CAST(Booked_Percentage AS DECIMAL(5,2)) AS Booked_Percentage,
-- Generally we use SUM with GROUP BY to get one sum per group. HERE, SUM WITH EMPTY OVER() TELLS SUM ACROSS ALL ROWS IN PORT SUMMARY CTE. So denominator is OVERALL SHIPMENTS handles by oceanlink
CAST(100.0 * Total_Shipments_Handled / NULLIF(SUM(Total_Shipments_Handled) OVER (), 0) AS DECIMAL(5,2)) AS Shipment_Volume_Contribution_Percentage
FROM PortSummary

select * from vw_Consolidated_Port_Performance

select shipment_status,count(*) from shipments group by shipment_status


----- Analytical Query 5.3 — Vessel Schedule and Route Performance

-- Analytical Query 5.3.1 Route Transit Performance
/*Management needs to know how long shipments typically take on different routes.
Route A: Port of Shanghai → Port of Hong Kong
Route B: Jebel Ali Port → Port of Antwerp-Bruges
tells: How much does transit duration vary on the same route?
       Which routes have the longest/shortest recorded transit times?*/
CREATE OR ALTER VIEW dbo.vw_Route_Transit_Performance
AS
SELECT OP.Port_Name AS Origin_Port, DP.Port_Name AS Destination_Port,
-- we get total no.os schedules operating inthat route
COUNT(*) AS Total_Schedules,
-- whether a transit record is valid
SUM(CASE WHEN VS.Arrival_Date IS NOT NULL AND VS.Arrival_Date >= VS.Departure_Date THEN 1 ELSE 0 END) AS Valid_Transit_Records,
-- average a vessel takes from origin to destinatio port
CAST( AVG(CASE WHEN VS.Arrival_Date IS NOT NULL AND VS.Arrival_Date >= VS.Departure_Date THEN CAST(DATEDIFF(DAY, VS.Departure_Date, VS.Arrival_Date) AS DECIMAL(10,2)) END)AS DECIMAL(10,2)) AS Average_Transit_Days,
-- returns the shortest valid recorded transit duration for the route.
MIN(CASE WHEN VS.Arrival_Date IS NOT NULL AND VS.Arrival_Date >= VS.Departure_Date THEN DATEDIFF(DAY, VS.Departure_Date, VS.Arrival_Date)END) AS Minimum_Transit_Days,
-- returns the longest valid recorded transit duration for the route.
MAX(CASE WHEN VS.Arrival_Date IS NOT NULL AND VS.Arrival_Date >= VS.Departure_Date THEN DATEDIFF(DAY, VS.Departure_Date, VS.Arrival_Date)END) AS Maximum_Transit_Days
FROM dbo.Vessel_Schedule AS VS
-- exclude schedule's origin or destination port ID which does not match a record in Ports
INNER JOIN dbo.Ports AS OP ON VS.Origin_Port_ID = OP.Port_ID
INNER JOIN dbo.Ports AS DP ON VS.Destination_Port_ID = DP.Port_ID
WHERE VS.Departure_Date IS NOT NULL AND Origin_Port_Mapping_Status = 'Matched' AND Destination_Port_Mapping_Status = 'Matched'
GROUP BY OP.Port_Name, DP.Port_Name

select * from  dbo.vw_Route_Transit_Performance




----- Analytical Query 5.4 — Shipment Delay and Delivery Performance.
-- get each delivery record status and how many shipments are present in each. and in that status how many are early/ontime/late
SELECT Shipment_Status,
COUNT(*) AS Total_Shipments,
SUM(CASE WHEN Expected_Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Expected_Date,
SUM(CASE WHEN Actual_Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Actual_Date,
SUM(CASE WHEN Actual_Delivery_Date < Expected_Delivery_Date THEN 1 ELSE 0 END) AS Early_Deliveries,
SUM(CASE WHEN Actual_Delivery_Date = Expected_Delivery_Date THEN 1 ELSE 0 END) AS On_Time_Deliveries,
SUM(CASE WHEN Actual_Delivery_Date > Expected_Delivery_Date THEN 1 ELSE 0 END) AS Late_Deliveries
FROM dbo.Shipments
GROUP BY Shipment_Status
ORDER BY Total_Shipments desc

-- 10,974 shipments marked Delivered, 6,237 have late actual delivery date 
-- All 1,964 shipments marked Delayed have late actual dates.
-- 25 shipments marked In Transit or Booked already have actual delivery dates.
-- find those 25 records
SELECT Shipment_ID,Shipment_Status, Expected_Delivery_Date,Actual_Delivery_Date,
    Shipment_Date_Quality,Actual_Delivery_Date_Source
FROM dbo.Shipments
WHERE Shipment_Status IN ('In Transit', 'Booked') AND Actual_Delivery_Date IS NOT NULL
ORDER BY Shipment_Status, Actual_Delivery_Date;


-- compare records of shipment status with delivery-date classification

SELECT Shipment_Status, COUNT(*) AS Total_Shipments,
    SUM(CASE WHEN Actual_Delivery_Date IS NOT NULL THEN 1 ELSE 0 END) AS Has_Actual_Delivery_Date,
    SUM(CASE WHEN Shipment_Status IN ('Booked', 'In Transit') AND Actual_Delivery_Date IS NOT NULL THEN 1 ELSE 0 END) AS Potential_Status_Mismatches,
    SUM(CASE WHEN Shipment_Status = 'Delivered' AND Actual_Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Delivered_Without_Actual_Date,
    SUM(CASE WHEN Shipment_Status = 'Cancelled' AND Actual_Delivery_Date IS NOT NULL THEN 1 ELSE 0 END) AS Cancelled_With_Actual_Delivery_Date
FROM dbo.Shipments
GROUP BY Shipment_Status
ORDER BY Total_Shipments DESC;

-- establish the complete date-quality picture
SELECT COUNT(*) AS Total_Shipments,
    SUM(CASE WHEN Expected_Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Expected_Date,
    SUM(CASE WHEN Actual_Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Actual_Date,
    SUM(CASE WHEN Expected_Delivery_Date IS NOT NULL AND Actual_Delivery_Date IS NOT NULL AND Actual_Delivery_Date < Expected_Delivery_Date THEN 1 ELSE 0 END) AS Early_Deliveries,
    SUM(CASE WHEN Expected_Delivery_Date IS NOT NULL AND Actual_Delivery_Date IS NOT NULL AND Actual_Delivery_Date = Expected_Delivery_Date THEN 1 ELSE 0 END) AS On_Time_Deliveries,
    SUM(CASE WHEN Expected_Delivery_Date IS NOT NULL AND Actual_Delivery_Date IS NOT NULL AND Actual_Delivery_Date > Expected_Delivery_Date THEN 1 ELSE 0 END) AS Late_Deliveries,
    SUM(CASE WHEN Expected_Delivery_Date IS NOT NULL AND Actual_Delivery_Date IS NOT NULL THEN 1 ELSE 0 END) AS Records_With_Both_Dates
FROM dbo.Shipments

-- the distribution of shipment statuses among the 7,028 records without actual delivery dates.
SELECT
    Shipment_Status,
    COUNT(*) AS Shipments_Without_Actual_Date
FROM dbo.Shipments
WHERE Actual_Delivery_Date IS NULL
GROUP BY Shipment_Status
ORDER BY Shipments_Without_Actual_Date DESC;

/*-- Our proposed view for vw_Shipment_Delay_Performance will support:
- Shipment Delay Analysis in Tableau.
- Shipment Performance in Power BI.
- Executive reporting on delivery timeliness.*/


----- Shipment Delay and Delivery Performance::

CREATE OR ALTER VIEW dbo.vw_Shipment_Delay_Performance
AS
SELECT S.Shipment_ID, S.Shipment_Date,
S.Shipment_Status,
S.Expected_Delivery_Date,
S.Actual_Delivery_Date,
DATEDIFF( DAY, S.Expected_Delivery_Date, S.Actual_Delivery_Date) AS Diff_btw_ActualExpected_Deliveries,
CASE
WHEN S.Actual_Delivery_Date IS NULL THEN 'No Actual_Delivery_Date'
WHEN S.Actual_Delivery_Date < S.Expected_Delivery_Date THEN 'Early'
WHEN S.Actual_Delivery_Date = S.Expected_Delivery_Date THEN 'On Time' ELSE 'Late'
END AS Delivery_Timing,
CASE
WHEN S.Shipment_Status IS NULL THEN 'Missing Shipment Status'
WHEN S.Shipment_Status IN ('Booked', 'In Transit') AND S.Actual_Delivery_Date IS NOT NULL THEN 'InvalidShipment_Status: Actual_Delivery_Date Present'
WHEN S.Shipment_Status = 'Delivered' AND S.Actual_Delivery_Date IS NULL THEN 'InvalidDelivered_Status: No Actual_deliveryDate'
WHEN S.Shipment_Status = 'Cancelled' AND S.Actual_Delivery_Date IS NOT NULL THEN 'InvalidCancelled_Status: Cancelled With Actual_Delivery Date'
WHEN S.Shipment_Status = 'Delayed' AND (S.Actual_Delivery_Date IS NULL OR S.Actual_Delivery_Date <= S.Expected_Delivery_Date) THEN 'InvalidDelay_Status vs Dates' 
ELSE 'Eligible for Shipment/Delivery Performance' END AS Status_Date_Review
FROM dbo.Shipments AS S


SELECT *
FROM vw_Shipment_Delay_Performance
ORDER BY Shipment_ID




---------  Analytical Query 5.5 — Logistics Cost Analysis::
---inspect the cost data by checking how the different cost components and totals are distributed.
SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Transportation_Cost IS NULL THEN 1 ELSE 0 END) AS Missing_Transportation_Cost,
    SUM(CASE WHEN Warehouse_Cost IS NULL THEN 1 ELSE 0 END) AS Missing_Warehouse_Cost,
    SUM(CASE WHEN Customs_Cost IS NULL THEN 1 ELSE 0 END) AS Missing_Customs_Cost,
    SUM(CASE WHEN Total_Logistics_Cost IS NULL THEN 1 ELSE 0 END) AS Missing_Total_Logistics_Cost,
    SUM(CASE WHEN Calculated_Total IS NULL THEN 1 ELSE 0 END) AS Missing_Calculated_Total,
    SUM(CASE WHEN Transportation_Cost < 0 THEN 1 ELSE 0 END) AS Negative_Transportation_Cost,
    SUM(CASE WHEN Warehouse_Cost < 0 THEN 1 ELSE 0 END) AS Negative_Warehouse_Cost,
    SUM(CASE WHEN Customs_Cost < 0 THEN 1 ELSE 0 END) AS Negative_Customs_Cost,
    SUM(CASE WHEN Total_Logistics_Cost < 0 THEN 1 ELSE 0 END) AS Negative_Total_Logistics_Cost
FROM dbo.CostAnalysis;

CREATE OR ALTER VIEW dbo.vw_Logistics_Cost_Analysis
AS
SELECT
    Cost_ID,
    Shipment_ID,
    Transportation_Cost,
    Warehouse_Cost,
    Customs_Cost,
    Total_Logistics_Cost,
    Transportation_Cost + Warehouse_Cost + Customs_Cost AS Calculated_Logistics_Cost,
    Total_Logistics_Cost - (Transportation_Cost + Warehouse_Cost + Customs_Cost) AS Cost_Reconciliation_Difference
FROM dbo.CostAnalysis

SELECT  *
FROM dbo.vw_Logistics_Cost_Analysis
ORDER BY Total_Logistics_Cost desc




-------- Analytical Query 5.6 — Customs Clearance Performance :

/*table contains a Clearance_Date, but no explicit customs submission date or clearance start date in the schema you shared. 
Therefore, this query can profile clearance records and fees, but it cannot by itself calculate how long clearance took.*/


-- understand clearance status wise shipment counts, date ranges, missing values and more
SELECT Clearance_Status,
COUNT(*) AS Total_Clearance_Records,
COUNT(DISTINCT Shipment_ID) AS Unique_Shipments,
SUM(CASE WHEN Clearance_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Clearance_Date,
SUM(CASE WHEN Customs_Fee IS NULL THEN 1 ELSE 0 END) AS Missing_Customs_Fee,
SUM(Customs_Fee) AS Total_Customs_Fees,
AVG(Customs_Fee) AS Average_Customs_Fee,
MIN(Clearance_Date) AS First_Clearance_Date,
MAX(Clearance_Date) AS Last_Clearance_Date
FROM dbo.Custom_clearance
GROUP BY Clearance_Status
ORDER BY Total_Clearance_Records DESC

--- inspect incomplete customs ie, missing value records

SELECT Clearance_ID, Shipment_ID, Clearance_Status,Clearance_Date, Customs_Fee
FROM dbo.Custom_clearance
WHERE Clearance_Date IS NULL OR Customs_Fee IS NULL
ORDER BY Clearance_Status, Clearance_ID;
/*CLR1001823 and CLR1003280 are marked Cleared, but their Clearance_Date is NULL.*/


--- create the customs clearance performance view

CREATE OR ALTER VIEW dbo.vw_Customs_Clearance_Performance
AS
SELECT C.Clearance_ID, C.Shipment_ID, C.Clearance_Status, C.Clearance_Date, C.Customs_Fee,
CASE
WHEN C.Clearance_Status = 'Pending' THEN 'Pending Clearance'
WHEN C.Clearance_Status = 'Held' THEN 'Clearance Held'
WHEN C.Clearance_Status = 'Rejected' THEN 'Clearance Rejected'
WHEN C.Clearance_Status = 'Cleared' AND C.Clearance_Date IS NULL THEN 'Cleared - Missing Date'
WHEN C.Clearance_Status = 'Cleared' THEN 'Cleared Successfully' ELSE 'Unknown Clearance Status' END AS Clearance_Outcome,
CASE 
WHEN C.Clearance_Date IS NULL AND C.Clearance_Status = 'Cleared' THEN 'Cleared_Status_Missing_Date'
WHEN C.Customs_Fee IS NULL THEN 'Missing_Custom_Fee'
ELSE 'No_Clearance_Issue_Detected'
END AS Customs_Data_Quality_Flag,
COUNT(*) OVER () AS Total_Clearance_Records,
SUM(CASE WHEN Clearance_Status = 'Cleared' THEN 1 ELSE 0 END) over() AS ClearedStatus_Count,
CAST( 100.0 * SUM(CASE WHEN Clearance_Status = 'Cleared' THEN 1 ELSE 0 END) over()/ NULLIF(COUNT(*) over(), 0) AS DECIMAL(5,2) ) AS ClearedStatus_Percentage,
SUM(CASE WHEN Clearance_Status = 'Rejected' THEN 1 ELSE 0 END) over() AS RejectedStatus_Count,
CAST(100.0 * SUM(CASE WHEN Clearance_Status = 'Rejected' THEN 1 ELSE 0 END) over() / NULLIF(COUNT(*) over(), 0) AS DECIMAL(5,2)) AS RejectedStatus_Percentage,
SUM(CASE WHEN Clearance_Status = 'Pending' THEN 1 ELSE 0 END) over() AS Pending_Count,
CAST(100.0 * SUM(CASE WHEN Clearance_Status = 'Pending' THEN 1 ELSE 0 END) over() / NULLIF(COUNT(*) over(), 0) AS DECIMAL(5,2)) AS Pending_Percentage,
SUM(CASE WHEN Clearance_Status = 'Held' THEN 1 ELSE 0 END) over() AS Held_Count,
CAST( 100.0 * SUM(CASE WHEN Clearance_Status = 'Held' THEN 1 ELSE 0 END) over()/ NULLIF(COUNT(*) over(), 0) AS DECIMAL(5,2)) AS Held_Percentage
FROM dbo.Custom_clearance AS C


SELECT *
FROM dbo.vw_Customs_Clearance_Performance
ORDER BY Clearance_Status

--- Validate customs clearance outcomes
SELECT Clearance_Outcome, Customs_Data_Quality_Flag,
COUNT(*) AS Clearance_Records,
COUNT(DISTINCT Shipment_ID) AS Unique_Shipments,
SUM(Customs_Fee) AS Total_Customs_Fees
FROM dbo.vw_Customs_Clearance_Performance
GROUP BY Clearance_Outcome, Customs_Data_Quality_Flag
ORDER BY Clearance_Outcome, Customs_Data_Quality_Flag





-------- Analytical Query 5.7 — warehouse and container utilization analysis.
-----Analytical Query 5.7.1 : Container data validation
SELECT
    COUNT(*) AS Total_Shipments,
    COUNT(DISTINCT Container_ID) AS Unique_Containers_Used,
    SUM(CASE WHEN Container_ID IS NULL THEN 1 ELSE 0 END) AS Shipments_Without_Container,
    SUM(CASE WHEN Shipment_Weight IS NULL THEN 1 ELSE 0 END) AS Missing_Shipment_Weight,
    SUM(CASE WHEN Shipment_Weight < 0 THEN 1 ELSE 0 END) AS Negative_Shipment_Weight,
    MIN(Shipment_Weight) AS Minimum_Shipment_Weight,
    MAX(Shipment_Weight) AS Maximum_Shipment_Weight,
    AVG(Shipment_Weight) AS Average_Shipment_Weight
FROM dbo.Shipments;


---Analytical Query 5.7.1 : validate container capacity
SELECT
    COUNT(*) AS Total_Container_Records,
    COUNT(DISTINCT Container_ID) AS Unique_Container_IDs,
    SUM(CASE WHEN Capacity IS NULL THEN 1 ELSE 0 END) AS Missing_Capacity,
    SUM(CASE WHEN Capacity <= 0 THEN 1 ELSE 0 END) AS Non_Positive_Capacity,
    MIN(Capacity) AS Minimum_Capacity,
    MAX(Capacity) AS Maximum_Capacity,
    AVG(CAST(Capacity AS DECIMAL(18,2))) AS Average_Capacity
FROM dbo.Container_master;

/*Data LIMITATION: we don't yet know the unit of Capacity or whether it is comparable with Shipment_Weight
/*Whether Container_capacity is measured in weight, volume, or another unit like METRIC TON.

Whether Shipment_Weight uses that same unit or other unit like KILOGRAM.

Whether multiple shipments assigned to one container represent the combined load inside it.*/*/

--  understand container capacity and its types
SELECT Container_Type,
COUNT(*) AS Total_Containers,
MIN(Capacity) AS MinimumContainer_Capacity,
MAX(Capacity) AS Maximum_container_capacity,
AVG(CAST(Capacity AS DECIMAL(18,2))) AS Average_Capacity
FROM Container_master
group by Container_Type
ORDER BY Total_Containers DESC


--   inspect container assignments and weights together
SELECT CM.Container_ID, cm.Container_Type, SUM(Cm.CAPACITY) AS TOTAL_CAPACITY,
COUNT(*) AS SHipments_count,
SUM(s.SHIPMENT_WEIGHT) AS Total_shipment_weight,
sum(case when s.Shipment_Weight IS NULL THEN 1 ELSE 0 END) AS Missing_shipment_weight
FROM Container_master CM
INNER JOIN Shipments S ON S.Container_ID = CM.Container_ID
GROUP BY CM.Container_ID, cm.Container_Type, Cm.CAPACITY
ORDER BY SHipments_count DESC, CM.Container_ID

/*Due to insufficient data we can not perform container utilization analysis*/


--- 5.7.2 Check warehouse data quality
SELECT
    COUNT(*) AS Total_Warehouse_Records,
    COUNT(DISTINCT Warehouse_ID) AS Unique_Warehouse_IDs,
    SUM(CASE WHEN Warehouse_Name IS NULL OR LTRIM(RTRIM(Warehouse_Name)) = '' THEN 1 ELSE 0 END) AS Missing_Warehouse_Names,
    SUM(CASE WHEN Warehouse_Location IS NULL OR LTRIM(RTRIM(Warehouse_Location)) = '' THEN 1 ELSE 0 END) AS Missing_Warehouse_Locations,
    SUM(CASE WHEN Storage_Capacity IS NULL THEN 1 ELSE 0 END) AS Missing_Storage_Capacity,
    SUM(CASE WHEN Storage_Capacity <= 0 THEN 1 ELSE 0 END) AS Non_Positive_Storage_Capacity,
    SUM(CASE WHEN Warehouse_Type IS NULL OR LTRIM(RTRIM(Warehouse_Type)) = '' THEN 1 ELSE 0 END) AS Missing_Warehouse_Types
FROM dbo.Warehouse_master;

--- Check warehouse capacity by warehouse type

SELECT
    Warehouse_Type,
    COUNT(*) AS Warehouse_Count,
    SUM(Storage_Capacity) AS Total_Recorded_Storage_Capacity,
    AVG(CAST(Storage_Capacity AS DECIMAL(18,2))) AS Average_Recorded_Storage_Capacity,
    MIN(Storage_Capacity) AS Minimum_Storage_Capacity,
    MAX(Storage_Capacity) AS Maximum_Storage_Capacity
FROM dbo.Warehouse_master
GROUP BY Warehouse_Type
ORDER BY Warehouse_Count DESC;

--- Identify warehouses with the highest and warehouses with the lowest recorded capacities
SELECT
    Warehouse_ID,
    Warehouse_Name,
    Warehouse_Location,
    Warehouse_Type,
    Storage_Capacity
FROM dbo.Warehouse_master
ORDER BY Storage_Capacity DESC, Warehouse_ID

/*Warehouse Performance analysis is limited by the available data. Warehouse master records support infrastructure and recorded-capacity comparisons, 
but the database does not provide sufficient information to measure actual warehouse utilization, inventory movement, or warehouse-level operating costs.*/



---------------------------------------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------------------------------------


/* ============================================================
   FINAL SQL-TO-DASHBOARD MAPPING
   Project: Global Logistics & Port Operations Analytics

   PURPOSE:
   Map existing SQL views and previously calculated KPIs
   to the dashboards specified in the BRD.

   NOTE:
   This section is documentation only. It does not recalculate KPIs or recreate existing views.
   ============================================================ */

/* ============================================================
   POWER BI DASHBOARDS — BRD SECTION 10
   ============================================================ */

-- 1. EXECUTIVE OVERVIEW
-- KPI outputs: Total Shipments, On-Time Delivery %,
                -- Shipment Delay %, Average Transit Time,
                -- Port Congestion Rate, Warehouse Utilization %,
                -- Container Utilization %, Carrier SLA Compliance %,
                -- Transportation Cost per Shipment, Total Logistics Cost,
                -- Customs Clearance Time, Delivery Success Rate.
-- Supporting views:
                -- dbo.vw_Shipment_Delay_Performance
                -- dbo.vw_Consolidated_Port_Performance
                -- dbo.vw_Carrier_Shipment_Performance
                -- dbo.vw_Route_Transit_Performance
                -- dbo.vw_Logistics_Cost_Analysis
                -- dbo.vw_Customs_Clearance_Performance
                -- IMPORTANT: Unsupported or proxy KPIs must be clearly labelled.


-- 2. SHIPMENT PERFORMANCE DASHBOARD
-- Primary view:
-- dbo.vw_Shipment_Delay_Performance
-- Supporting data: previously calculated shipment KPIs.
-- Focus: shipment delivery timing, early/on-time/late status,
-- delivery-date variance and shipment data-quality flags.


-- 3. PORT OPERATIONS DASHBOARD
-- Primary views:- dbo.vw_Origin_Port_Shipment_Performance
-- dbo.vw_Destination_Port_Shipment_Performance
-- dbo.vw_Consolidated_Port_Performance
-- Focuses on : shipment volumes by port, origin/destination
-- performance and available port-level comparisons.
-- NOTE: A reliable port congestion rate is not directly established by the available operational data.


-- 4. WAREHOUSE PERFORMANCE DASHBOARD
-- Source:- dbo.Warehouse_master
-- Available analysis: warehouse count, location, type and recorded storage capacity.
-- LIMITATION: Warehouse-level inventory movements,
-- utilization and warehouse-linked cost performance cannot be reliably measured from the available tables.


-- 5. CARRIER PERFORMANCE DASHBOARD
-- Primary view:- dbo.vw_Carrier_Shipment_Performance
-- Focus: shipment volumes and available carrier performance measures, including supported SLA-related results.


-- 6. COST ANALYSIS DASHBOARD
-- Primary view:- dbo.vw_Logistics_Cost_Analysis
-- Focus: transportation cost, warehouse cost, customs cost, total logistics cost and existing cost-reconciliation fields.
-- NOTE: Use the existing validated cost records and measures.


/* ============================================================
   TABLEAU DASHBOARDS — BRD SECTION 11
   ============================================================ */

-- 1. EXECUTIVE SUMMARY
-- Sources:
-- Existing KPI outputs and relevant analytical views:
-- dbo.vw_Shipment_Delay_Performance
-- dbo.vw_Consolidated_Port_Performance
-- dbo.vw_Carrier_Shipment_Performance
-- dbo.vw_Route_Transit_Performance
-- dbo.vw_Logistics_Cost_Analysis
-- dbo.vw_Customs_Clearance_Performance


-- 2. GLOBAL PORT PERFORMANCE
-- Views:- dbo.vw_Origin_Port_Shipment_Performance
           -- dbo.vw_Destination_Port_Shipment_Performance
           -- dbo.vw_Consolidated_Port_Performance


-- 3. SHIPMENT DELAY ANALYSIS
-- Primary view:- dbo.vw_Shipment_Delay_Performance
-- Focus: delivery timing, delay variance and shipment date/status quality indicators.


-- 4. ROUTE PERFORMANCE ANALYSIS
-- Primary view:- dbo.vw_Route_Transit_Performance
-- Focus: available origin-destination route comparisons and average transit duration based on vessel departure and arrival dates.
-- NOTE: Do not infer vessel schedule punctuality from these dates alone.


-- 5. EXECUTIVE RECOMMENDATIONS
-- Use findings from the existing shipment, port, route, carrier, cost and customs analyses.
-- Recommendations must be supported by observed results and documented limitations; do not invent missing metrics.


/* ============================================================
   DATA LIMITATIONS AND REPORTING RULES
   ============================================================ */

-- 1. CONTAINER UTILIZATION:
-- Do not use dbo.vw_Container_Weight_Utilization in dashboards.
-- Container capacity units have not been verified, so a reliable container utilization percentage is unavailable.

-- 2. WAREHOUSE UTILIZATION:
-- Warehouse master data provides infrastructure and recorded capacity, but not sufficient operational data to calculate actual warehouse utilization.

-- 3. PORT CONGESTION:
-- Available port shipment statistics do not directly measure congestion. Do not present shipment volume as congestion.

-- 4. CUSTOMS CLEARANCE TIME:
-- A true processing duration cannot be calculated because customs submission/start timestamps are unavailable.
-- Any previously calculated vessel-arrival-to-clearance duration must be labelled as a PROXY, not actual customs processing time.

-- 5. COST DATA:
-- Use dbo.vw_Logistics_Cost_Analysis for the existing cost analysis. The Calculated_Total field is NULL in the source  records; do not treat it as a validated cost measure.

-- 6. RECORD COUNTS:
-- Route, port, carrier, cost and customs views have different levels of detail. Their row counts are not interchangeable and should not be interpreted as total shipment counts.

-- 7. SCOPE:
-- Performed Analytical Queries for the six Power BI dashboards and five Tableau dashboards specified in the BRD. Reuse existing SQL views and KPI results instead of repeating completed calculations.

/* ================= END OF MAPPING ================= */
