-- ===========================================================================
-- DAY 02 Active Recall Daily Warmup (Dec 2 2026) 
-- ===========================================================================
-- Practice Queries Start 
-- Problem 1:
-- Return a unique list of countries that have a city whose name contains
-- the letter "m" anywhere inside it (ignoring uppercase or lowercase),
-- sorted in reverse alphabetical order (Z to A).
SELECT DISTINCT country FROM north_american_cities
WHERE city ILIKE '%m%'
ORDER BY country DESC;
SELECT * FROM north_american_cities;

-- Problem 2:
-- Pull the city, country, population, and longitude of every city located
-- strictly west of Chicago (longitude -87.629798) with a population of
-- at least 1,700,000. Sort alphabetically by country (A to Z), and within
-- each country sort from largest population to smallest.
SELECT city, country, population, longitude FROM north_american_cities
WHERE longitude < -87.629798 AND population >= 1700000
ORDER BY country ASC, population DESC;


-- Problem 3:
-- Pull the city, country, and population of the 2nd, 3rd, and 4th most
-- populous cities whose name does not contain a lowercase letter "a"
-- anywhere inside it (case-sensitive).
-- Practice Queries End 
SELECT city, country, population FROM north_american_cities
WHERE city NOT LIKE '%a%'
ORDER BY population DESC
LIMIT 3 OFFSET 1;

-- ===========================================================================
-- DRILL 1 DAY 3 - JOINS (Entity Data, Shared Relationship, Data Normalization)
-- ===========================================================================

-- ===========================================================================
-- STEP 1 : Create the Practice Table 
-- ===========================================================================
CREATE TABLE buildings (
building_name TEXT NOT NULL,
capacity INT);

INSERT INTO buildings (building_name, capacity)
VALUES 
('1e',24),
('1w',32),
('2e',16),
('2w',20);

SELECT * FROM buildings;

DROP TABLE IF EXISTS employees;
CREATE TABLE employees (
role TEXT NOT NULL,
Name TEXT NOT NULL,
building TEXT,
year_employed INT);

INSERT INTO employees(role,name,building,year_employed)
VALUES
('Engineer', 'Becky A.',   '1e', 4),
('Engineer', 'Dan B.',     '1e', 2),
('Engineer', 'Sharon F.',  '1e', 6),
('Engineer', 'Dan M.',     '1e', 4),
('Engineer', 'Malcom S.',  '1e', 1),
('Artist',   'Tylar S.',   '2w', 2),
('Artist',   'Sherman D.', '2w', 8),
('Artist',   'Jakob J.',   '2w', 6),
('Artist',   'Lillia A.',  '2w', 7),
('Artist',   'Brandon J.', '2w', 7),
('Manager',  'Scott K.',   '1e', 9),
('Manager',  'Shirlee M.', '1e', 3),
('Manager',  'Daria O.',   '2w', 6),
('Intern', 'Alex P.', NULL, 1);



-- ===========================================================================
-- STEP 2 : BASELINE Query  (INNER/LEFT/RIGHT/FULL JOINS)
-- ===========================================================================
/*
SELECT column, another_column, …
FROM mytable
INNER/LEFT/RIGHT/FULL JOIN another_table 
    ON mytable.id = another_table.matching_id
WHERE condition(s)
ORDER BY column, … ASC/DESC
LIMIT num_limit OFFSET num_offset;
*/
-- ==========================================
-- Step 3: CIFC Deliberate Variations
-- ==========================================
-- Problem 1:
-- Pull the employee name, role, building name, and building capacity for every
-- employee who has been employed for at least 5 years. Sort by building capacity
-- from smallest to largest, and within the same capacity sort alphabetically
-- by employee name (A to Z).
SELECT name,role,building_name,capacity FROM employees
LEFT JOIN buildings
ON employees.building = buildings.building_name
WHERE year_employed >= 5 
ORDER BY capacity ASC,name ASC;

-- Problem 2:
-- Pull the building name and capacity of every building that currently has
-- no employees assigned to it. Sort by capacity from largest to smallest.
SELECT building_name, capacity FROM buildings
LEFT JOIN employees
ON employees.building = buildings.building_name
WHERE name IS NULL
ORDER BY capacity DESC;

-- Problem 3:
-- Pull every building's name, its capacity, and the unique employee roles
-- working in that building (including empty buildings). Sort alphabetically
-- by building name (A to Z), then by role (A to Z), and return only the
-- 2nd, 3rd, and 4th rows.
SELECT DISTINCT building_name,capacity,role FROM buildings
LEFT JOIN employees
ON employees.building = buildings.building_name
ORDER BY building_name ASC , role ASC
LIMIT 3 OFFSET 1;

-- Problem 4:
-- Pull every building's name and capacity alongside the names of any Engineers
-- working in that building. Every building must appear in your output—even
-- buildings that have no Engineers assigned to them. Sort alphabetically by
-- building name (A to Z), then by employee name (A to Z).
SELECT building_name, capacity, name FROM buildings
LEFT JOIN employees
ON employees.building = buildings.building_name AND employees.role = 'Engineer'
-- WHERE role = 'Engineer'
ORDER BY building_name ASC, name ASC;

SELECT * FROM employees;
-- Problem 5:
-- Pull the employee name, role, building name, and building capacity for the
-- 2nd and 3rd longest-employed staff members who are NOT Managers, whose name
-- does not contain a lowercase "a" (case-sensitive), and who are assigned to
-- a building with a capacity of at least 20. Break any ties in tenure
-- alphabetically by employee name (A to Z).
SELECT name, role, building,capacity FROM employees
LEFT JOIN buildings
ON employees.building = buildings.building_name
WHERE role NOT LIKE 'Manager' AND name NOT LIKE '%a%' AND capacity >= 20 
ORDER BY year_employed DESC, name ASC
LIMIT 2 OFFSET 1;

-- Problem 6:
-- In a single query, pull every "unmatched" record across both tables: any
-- building that has no employees assigned AND any employee who has no building
-- assigned. Return the building name, employee name, and role, sorted
-- alphabetically by building name (A to Z), then employee name (A to Z).
SELECT building_name,name, role FROM employees
FULL JOIN buildings
ON employees.building = buildings.building_name
WHERE name IS NULL OR building_name IS NULL
ORDER BY building_name ASC, name ASC;

-- ===========================================================================
-- DAY 03 Active Recall Daily Warmup (Dec 3 2026) 
-- ===========================================================================
-- Global Fulfillment & Freight Network

CREATE TABLE fulfillment_hubs (
hub_id INT PRIMARY KEY,
hub_name TEXT,
region TEXT, 
tier TEXT, 
capacity_tons INT,
latitude NUMERIC(8,6));

INSERT INTO fulfillment_hubs(hub_id,hub_name,region,tier,capacity_tons,latitude)
VALUES 
(101, 'NorthGate Alpha', 'North America', 'Gold', 1200, 40.712776),
(102, 'northstar Depot', 'North America', NULL, 850, 41.878114),
(103, 'Pacific Core', 'North America', 'Silver', 500, 34.052235),
(104, 'NORTHBAY Hub', 'Europe', 'Gold', 500, 51.507351),
(105, 'Rhine Logistics', 'Europe', 'Gold', 1450, 50.110924),
(106, 'Nordic Vault', 'Europe', NULL, 1200, 59.329323),
(107, 'Tokyo Annex', 'Asia-Pacific', 'Silver', 900, 35.676192),
(108, 'Sydney Port', 'Asia-Pacific', NULL, 420, -33.868820);

SELECT * FROM fulfillment_hubs;
DROP TABLE IF EXISTS freight_shipments;
CREATE TABLE freight_shipments (
shipment_id INT PRIMARY KEY,
hub_id INT NOT NULL,
carrier TEXT NOT NULL, 
status TEXT NOT NULL, 
cargo_tons NUMERIC(8,4) NOT NULL,
cost_usd NUMERIC(8,4) NOT NULL);

INSERT INTO freight_shipments (shipment_id, hub_id, carrier, status, cargo_tons, cost_usd)
VALUES
(5001, 101, 'AeroFreight', 'DELIVERED', 120.50, 4820.00),
(5002, 101, 'AeroFreight', 'DELAYED', 85.00, 3100.50),
(5003, 102, 'OceanLine', 'DELIVERED', 210.00, 6400.00),
(5004, 103, 'RailCore', 'DELAYED', 95.75, 2750.25),
(5005, 104, 'AeroFreight', 'CANCELLED', 40.00, 1200.00),
(5006, 105, 'OceanLine', 'DELAYED', 310.25, 9850.75),
(5007, 106, 'RailCore', 'DELIVERED', 180.00, 5120.00),
(5008, 199, 'AeroFreight', 'DELAYED', 60.00, 2100.00),
(5009, 205, 'OceanLine', 'DELIVERED', 150.00, 4950.00);

SELECT * FROM freight_shipments;

-- ==================================================================
-- 
/*
Question 1: The operations team needs a shortlist of hubs for a northern expansion audit. 
Return the hub name, tier, and storage capacity for hubs that meet all of these rules:
Assigned to the Gold tier, or currently have no tier assigned.
Storage capacity is from 500 through 1200 tons (inclusive).
Hub name starts with "north", regardless of letter casing.
Sort the matching hubs from highest capacity to lowest, and return only the top 2 results.
*/
-----------------------------------------------------------------------------------------------
SELECT hub_name, tier, capacity_tons FROM fulfillment_hubs
WHERE (tier = 'Gold' OR tier IS NULL) 
AND capacity_tons BETWEEN 500 AND 1200 and hub_name ILIKE 'north%'
ORDER BY capacity_tons DESC
LIMIT 2 ;
-----------------------------------------------------------------------------------------------
/*
Question 2: An operations dashboard lists all hubs with a storage capacity of at least 500 tons. 
The list is ordered alphabetically by region (A–Z), and within each region from largest capacity 
to smallest.Because the interface shows 3 hubs per page, write a query returning the hub name, 
region, and capacity for page 2 only.
*/
-- --------------------------------------------------------------------------------------------
SELECT hub_name, region, capacity_tons FROM fulfillment_hubs
WHERE capacity_tons >= 500
ORDER BY region ASC, capacity_tons DESC
LIMIT 3 OFFSET 3 ;
-- --------------------------------------------------------------------------------------------
/*
Question 3: The carrier audit team needs a report from freight_shipments showing every unique 
combination of carrier and status for shipments whose status is either DELAYED or DELIVERED, 
excluding all shipments handled by RailCore.
*/
-- --------------------------------------------------------------------------------------------
SELECT DISTINCT carrier, status FROM freight_shipments
WHERE status IN ('DELAYED','DELIVERED') AND carrier != 'RailCore';
-- --------------------------------------------------------------------------------------------
/*
Question 4: Operations needs a master report listing every hub in fulfillment_hubs 
(hub_name and region) alongside the shipment_id and cost_usd of any DELAYED shipments linked to that hub. 
Hubs that have zero delayed shipments must still remain in the report with empty shipment details.
SELECT * FROM freight_shipments;
*/
-- --------------------------------------------------------------------------------------------
SELECT hub_name, region, shipment_id, cost_usd, status FROM fulfillment_hubs
LEFT JOIN  freight_shipments
ON fulfillment_hubs.hub_id = freight_shipments.hub_id AND freight_shipments.status = 'DELAYED';
-- --------------------------------------------------------------------------------------------
/*
Question 5: The logistics audit team wants to identify completely idle facilities.
 Return the hub_id, hub_name, and region of every hub in fulfillment_hubs that has
 zero matching records in freight_shipments.
*/
-- --------------------------------------------------------------------------------------------
SELECT fulfillment_hubs.hub_id, hub_name, region FROM fulfillment_hubs
LEFT JOIN freight_shipments
ON fulfillment_hubs.hub_id = freight_shipments.hub_id
WHERE freight_shipments.hub_id IS NULL;

-- -------------------------------------------------------------------------------------------
/*
Question 6: The data quality team wants a full reconciliation audit across both tables to
catch every broken link in a single query. Return the hub ID and hub name from fulfillment_hubs,
alongside the shipment ID and hub ID from freight_shipments, for only the records that have no
match on the opposite side (both idle hubs and orphan shipments).
*/
-- -------------------------------------------------------------------------------------------
/*
Solution  Method 🚩 not using alias easy to write hard to parse downstream
SELECT fulfillment_hubs.hub_id, hub_name, shipment_id,freight_shipments.hub_id FROM fulfillment_hubs
FULL JOIN freight_shipments
ON fulfillment_hubs.hub_id = freight_shipments.hub_id
WHERE freight_shipments.hub_id IS NULL OR fulfillment_hubs.hub_id IS NULL;
*/
SELECT
    h.hub_id AS expected_hub_id,
    h.hub_name,
    s.shipment_id,
    s.hub_id AS shipment_hub_id
FROM fulfillment_hubs AS h
FULL JOIN freight_shipments AS s
    ON h.hub_id = s.hub_id
WHERE s.hub_id IS NULL OR h.hub_id IS NULL;
-- -------------------------------------------------------------------------------------------
/*
Question 7: You open a brand-new .sql tab in VS Code, paste your working Question 6 query,
 hit run, and PostgreSQL immediately throws ERROR: relation "fulfillment_hubs" does not exist. 
 Your tables were never dropped. Why did this happen, and what exact change in VS Code fixes it?
 */
-- -------------------------------------------------------------------------------------------
/*
I guess the answer is i did not conncet to database sql_practice where the relation(fullfilment_hubs) lives or
may be i connect to the default database postgres
*/
-- -------------------------------------------------------------------------------------------
SELECT 
      h.hub_id as hub_ref_id,
      h.hub_name as facility_name,
      s.shipment_id as orphan_shipment_id,
      s.hub_id as shipment_hub_id,
      s.status as shipment_status,
      s.cost_usd as at_risk_cost
FROM fulfillment_hubs AS h 
FULL JOIN freight_shipments AS s 
ON h.hub_id = s.hub_id AND s.status = 'DELAYED'
WHERE s.hub_id IS NULL OR (h.hub_id IS NULL AND s.status = 'DELAYED')
ORDER BY at_risk_cost DESC;

SELECT * FROM freight_shipments;
SELECT * FROM fulfillment_hubs;
