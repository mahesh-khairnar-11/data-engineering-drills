-- ==================================================================================
-- DAY 04 Active Recall Daily Warmup (Recall all Previous Days) [December 12/12/2026]
-- ==================================================================================

-- ==================================================================================
-- Clarification Practice AND in ON vs Where In ON (For Joins)
-- ==================================================================================
SELECT * FROM employees;
SELECT * FROM buildings;

SELECT * FROM buildings b 
FULL JOIN employees e 
ON b.building_name = e.building;

SELECT * FROM buildings b 
LEFT JOIN employees e
ON b.building_name = e.building;

SELECT * FROM buildings b 
LEFT JOIN employees e
ON b.building_name = e.building AND e.role = 'Engineer'

SELECT * FROM buildings b 
LEFT JOIN employees e
ON b.building_name = e.building 
WHERE e.role = 'Engineer';

-- ==================================================================================
-- Practice Question on above ( AND vs WHERE filters in JOINS)
-- ==================================================================================
DROP TABLE IF EXISTS support_tickets;
DROP TABLE IF EXISTS cloud_clients;

CREATE TABLE cloud_clients (
    client_id INT PRIMARY KEY,
    company_name TEXT NOT NULL,
    plan_tier TEXT,
    region TEXT NOT NULL,
    monthly_spend NUMERIC(10, 2) NOT NULL
);

INSERT INTO cloud_clients (client_id, company_name, plan_tier, region, monthly_spend) VALUES
(1, 'Apex Analytics',  'Enterprise', 'US-East',  12000.00),
(2, 'apex retail',     NULL,         'US-East',   4500.00),
(3, 'NovaTech Labs',   'Enterprise', 'EU-West',  15000.00),
(4, 'Vertex Cloud',    'Pro',        'EU-West',   7500.00),
(5, 'APEX Systems',    'Pro',        'AP-South',  5000.00),
(6, 'Orbit Media',     'Starter',    'US-East',   1800.00),
(7, 'Pulse Data',      NULL,         'AP-South',  8000.00),
(8, 'Zenith Bio',      'Pro',        'EU-West',   9500.00),
(9, 'Kestrel FinTech', 'Starter',    'US-East',   3200.00);

CREATE TABLE support_tickets (
    ticket_id INT PRIMARY KEY,
    client_id INT NOT NULL,
    severity TEXT NOT NULL,
    status TEXT NOT NULL,
    resolution_hours NUMERIC(5, 2) NOT NULL
);

INSERT INTO support_tickets (ticket_id, client_id, severity, status, resolution_hours) VALUES
(501, 1,   'CRITICAL', 'OPEN',   14.50),
(502, 1,   'LOW',      'CLOSED',  2.00),
(503, 2,   'LOW',      'CLOSED',  3.25),
(504, 4,   'HIGH',     'OPEN',    8.00),
(505, 4,   'CRITICAL', 'CLOSED',  6.50),
(506, 5,   'CRITICAL', 'OPEN',   19.75),
(507, 6,   'CRITICAL', 'OPEN',   11.00),
(508, 901, 'CRITICAL', 'OPEN',   24.00),
(509, 902, 'LOW',      'CLOSED',  1.50),
(510, 8,   'HIGH',     'OPEN',    5.00),
(511, 9,   'LOW',      'OPEN',    4.00),
(512, 903, 'HIGH',     'OPEN',   12.25);

SELECT * FROM support_tickets;
SELECT * FROM cloud_clients;
-- =======================================================================
-- Pre Inspection Query 
-- =======================================================================
SELECT  
    c.client_id AS client_tbl_id,
    c.company_name,
    s.client_id AS ticket_tbl_id,
    s.severity,
    s.status
FROM cloud_clients AS c
FULL JOIN support_tickets AS s
  ON c.client_id = s.client_id
ORDER BY c.client_id ASC, s.client_id ASC;
-- =======================================================================
/* 
📋 Problem 1: Leadership wants a report of all clients whose monthly_spend
 is from 4500 through 15000 (inclusive) AND who are either on the 'Enterprise'
  plan or currently have no plan tier assigned. Return each qualifying client's 
  company_name, plan_tier, and monthly_spend, alongside the ticket_id and 
  resolution_hours of any OPEN tickets with CRITICAL severity. Qualifying 
  clients with zero open critical tickets must still appear in the output.
   Sort by monthly_spend from highest to lowest, breaking ties alphabetically
    by company_name (A–Z).
*/
SELECT * FROM cloud_clients;
SELECT * FROM support_tickets;

SELECT c.company_name, c.plan_tier, c.monthly_spend, s.ticket_id, s.resolution_hours, s.status, s.severity
FROM cloud_clients AS c 
LEFT JOIN support_tickets AS s 
ON c.client_id = s.client_id  AND s.status = 'OPEN' AND s.severity = 'CRITICAL'
WHERE c.monthly_spend BETWEEN 4500 AND 15000 AND (c.plan_tier =  'Enterprise' OR c.plan_tier IS NULL) 
ORDER BY c.monthly_spend DESC, c.company_name ASC ;

-- =======================================================================
/* 
📋 Problem 2: Engineering needs to audit clients that have zero CRITICAL 
tickets (whether open or closed), excluding any company whose name starts with
'apex' (ignoring letter case). Return each qualifying client's client_id, company_name,
 and region. Sort alphabetically by region (A–Z), then by monthly_spend from 
 largest to smallest, and return only the 2nd and 3rd rows.
 */
 SELECT c.client_id, c.company_name, c.region, s.severity, s.status
 FROM cloud_clients c
 LEFT JOIN  support_tickets AS s 
 ON c.client_id = s.client_id  AND  s.severity = 'CRITICAL'
 WHERE c.company_name NOT ILIKE 'apex%' AND s.severity IS NULL
 ORDER BY c.region ASC, c.monthly_spend DESC 
 -- LIMIT 2 OFFSET 1;
 SELECT * FROM support_tickets;
 SELECT * FROM cloud_clients;
-- =======================================================================
/*
 📋 Problem 3: Security wants a single reconciliation query focused strictly 
on OPEN tickets.Return every client that has zero OPEN tickets AND every orphan 
OPEN ticket whose client_id does not exist in cloud_clients (no matched pairs
 and no CLOSED orphan tickets). Return client_id from cloud_clients (aliased as account_id), 
 company_name, ticket_id (aliased as orphan_ticket_id), client_id from support_tickets 
 (aliased as ticket_client_id), and resolution_hours. Sort by resolution_hours from 
 highest to lowest.
*/

SELECT c.client_id AS account_id ,c.company_name, s.ticket_id AS orphan_ticket_id, s.client_id AS ticket_client_id , s.resolution_hours, s.status
FROM cloud_clients c 
FULL JOIN support_tickets s 
ON c.client_id = s.client_id AND s.status = 'OPEN'
WHERE (c.client_id IS NULL AND s.status = 'OPEN') OR s.ticket_id IS NULL
ORDER BY resolution_hours DESC;

SELECT * FROM support_tickets;
SELECT * FROM cloud_clients;

-- =======================================================================
-- JOIN BASE ANTI JOIN PATTERNS 
-- =======================================================================
-- =======================================================================
DROP TABLE IF EXISTS payouts;
DROP TABLE IF EXISTS merchants;

CREATE TABLE merchants (
    merchant_id INT PRIMARY KEY,
    merchant_name TEXT NOT NULL,
    category TEXT NOT NULL,
    country TEXT NOT NULL,
    tier TEXT
);

INSERT INTO merchants (merchant_id, merchant_name, category, country, tier) VALUES
(10, 'NovaPay Retail',  'Retail',     'India', 'Platinum'),
(20, 'apex logistics',  'Logistics',  'US',    NULL),
(30, 'Vanguard SaaS',   'Software',   'UK',    'Gold'),
(40, 'Helios Health',   'Healthcare', 'India', 'Silver'),
(50, 'APEX Gaming',     'Gaming',     'US',    'Platinum'),
(60, 'Cobalt Energy',   'Energy',     'UK',    NULL),
(70, 'Zenith Travel',   'Travel',     'India', 'Gold');

CREATE TABLE payouts (
    payout_id INT PRIMARY KEY,
    merchant_id INT NOT NULL,
    status TEXT NOT NULL,
    channel TEXT NOT NULL,
    amount_usd NUMERIC(10, 2) NOT NULL
);

INSERT INTO payouts (payout_id, merchant_id, status, channel, amount_usd) VALUES
(9001, 10,  'FAILED',  'WIRE',   12500.00),
(9002, 10,  'SETTLED', 'ACH',     4200.50),
(9003, 20,  'SETTLED', 'WIRE',    8900.00),
(9004, 40,  'PENDING', 'WIRE',    3100.00),
(9005, 40,  'FAILED',  'ACH',     6400.75),
(9006, 50,  'FAILED',  'WIRE',   15000.00),
(9007, 70,  'PENDING', 'CRYPTO',  2750.00),
(9008, 801, 'FAILED',  'WIRE',   18400.00),
(9009, 802, 'SETTLED', 'WIRE',    9500.00),
(9010, 803, 'FAILED',  'ACH',     5300.00),
(9011, 804, 'PENDING', 'WIRE',   11200.00);
-- =================================================================================================
SELECT * FROM merchants;
SELECT * FROM payouts;
-- =================================================================================================
/*
Problem 1: Finance wants a single reconciliation audit scoped strictly to FAILED payouts.
Return every merchant that has zero FAILED payouts AND every orphan FAILED payout whose
merchant_id does not exist in merchants (no matched pairs, and no SETTLED or PENDING orphan payouts).
Return merchant_id from merchants (aliased as registered_merchant_id), merchant_name,
payout_id (aliased as orphan_payout_id), merchant_id from payouts (aliased as payout_merchant_id),
and amount_usd. Sort by amount_usd from highest to lowest with NULL amounts at the bottom,
breaking ties alphabetically by merchant_name (A–Z).
*/
SELECT m.merchant_id as registered_merchant_id, m.merchant_name, p.payout_id as orphan_payout_id, p.merchant_id as payout_merchant_id, p.amount_usd, p.status 
FROM payouts p 
FULL JOIN merchants m
ON p.merchant_id = m.merchant_id AND p.status = 'FAILED'
WHERE (m.merchant_id IS NULL AND p.status = 'FAILED') OR p.payout_id IS NULL 
ORDER BY p.amount_usd DESC NULLS LAST , m.merchant_name ASC;
-- ==================================================================================================
/*
Problem 2: Risk Operations wants a single reconciliation audit scoped strictly to WIRE payouts that 
are not 'SETTLED' (only FAILED or PENDING WIRE payouts count). Return every merchant that has zero
 unsettled WIRE payouts AND every orphan unsettled WIRE payout whose merchant_id does not exist in merchants 
 (no matched pairs, no SETTLED orphans, and no non-WIRE orphans). Return merchant_id from merchants 
 (aliased as account_merchant_id), merchant_name, country, payout_id (aliased as unlinked_payout_id),
  status, and amount_usd. Sort by amount_usd from highest to lowest with NULLs last, then alphabetically 
  by country (A–Z), then by merchant_name (A–Z), and return only the 2nd, 3rd, and 4th rows.
  */
  SELECT m.merchant_id AS account_merchant_id, m.merchant_name, m.country, p.payout_id AS unlinked_payout_id, p.status,p.channel, p.amount_usd
  FROM payouts p
  FULL JOIN merchants m
  ON p.merchant_id = m.merchant_id AND (p.channel = 'WIRE' AND p.status != 'SETTLED')
  WHERE (m.merchant_id IS NOT NULL AND p.payout_id IS NULL)  OR (p.status != 'SETTLED' AND p.channel = 'WIRE' AND m.merchant_id IS NULL)
  ORDER BY p.amount_usd DESC NULLS LAST, m.country ASC, m.merchant_name ASC
  LIMIT 3 OFFSET 1;