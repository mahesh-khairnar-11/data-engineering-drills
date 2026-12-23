-- =======================================================================================
-- DAY 05 Active Recall Daily Warmup (Recall all Previous Days Topics ) [December 19]
-- =======================================================================================
-- Practice Datasets 
-- =======================================================================================
-- -1- For Topic 1 
CREATE TEMP TABLE datasets (
    dataset_id INT PRIMARY KEY,
    dataset_name TEXT,
    owner_team TEXT,
    retention_days INT
);

INSERT INTO datasets VALUES
    (1, 'raw_clicks',   'core_de',   90),
    (2, 'user_events',  'analytics', 30),
    (3, 'legacy_dump',  NULL,        60),
    (4, 'temp_staging', 'core_de',   NULL),
    (5, 'audit_logs',   'security',  365),
    (6, 'orphan_feed',  NULL,        NULL);

SELECT * FROM datasets;

-- -2- For Topic 2 
CREATE TEMP TABLE data_sources (
    source_id INT PRIMARY KEY,
    source_name TEXT,
    tier TEXT
);

CREATE TEMP TABLE ingest_runs (
    run_id INT PRIMARY KEY,
    source_id INT,
    status TEXT
);

INSERT INTO data_sources VALUES
    (1, 'stripe_api',  'critical'),
    (2, 'shopify_api', 'critical'),
    (3, 'zendesk_api', 'standard'),
    (4, 'legacy_csv',  NULL);

INSERT INTO ingest_runs VALUES
    (101, 1, 'success'),
    (102, 1, 'failed'),
    (103, 2, 'failed'),
    (104, 3, 'success'),
    (105, 4, 'success');

SELECT * FROM data_sources;
SELECT * FROM ingest_runs;

-- -3- For Topic 3 
CREATE TEMP TABLE api_clients (
    client_id INT PRIMARY KEY,
    client_name TEXT
);

CREATE TEMP TABLE webhook_events (
    event_id INT PRIMARY KEY,
    client_id INT,
    event_type TEXT
);

INSERT INTO api_clients VALUES
    (1, 'billing_app'),
    (2, 'mobile_ios'),
    (3, 'partner_portal');

INSERT INTO webhook_events VALUES
    (501, 1,    'payment'),
    (502, 2,    NULL),
    (503, 99,   'payment'),
    (504, NULL, 'refund');

-- -4- For Topic 4 
CREATE TEMP TABLE etl_tasks (
    task_id INT PRIMARY KEY,
    task_name TEXT,
    upstream_task_id INT,
    owner_team TEXT
);

INSERT INTO etl_tasks VALUES
    (50, 'extract_raw',  NULL, 'core_de'),
    (10, 'clean_events', 50,   'core_de'),
    (30, 'build_users',  10,   'analytics'),
    (20, 'build_sales',  10,   NULL),
    (40, 'audit_check',  NULL, NULL);

-- =======================================================================================
--  Topic 1: NULL Three-Valued Logic in WHERE — why != behaves differently around NULLs.

-- 1) Unassigned-Safe Exclusion: Return dataset_name and owner_team for every dataset not owned 
-- by 'analytics', making sure datasets with a missing (NULL) owner_team are still included.
SELECT dataset_name, owner_team 
FROM datasets
WHERE owner_team IS DISTINCT FROM 'analytics';
-- 2) Mixed NULL Rules: Return dataset_name, owner_team, and retention_days for every dataset not
-- owned by 'security' (still keeping rows with an unknown owner) whose retention_days is 
-- strictly greater than 30 (drop rows with unknown retention).
SELECT dataset_name, owner_team, retention_days
FROM datasets
WHERE owner_team IS DISTINCT FROM 'security' AND retention_days > 30;


--  Topic 2: ON vs. WHERE Filter Timing in LEFT JOIN — filtering the right table in WHERE
--  vs. ON, and filtering the left table in ON.
SELECT * FROM data_sources;
SELECT * FROM ingest_runs;
-- 1) All Sources + Successful Runs Only: Return source_id, source_name, and run_id for every
-- data source, attaching only 'success' runs (sources with zero successful runs must still 
-- appear with NULL for run_id).
SELECT d.source_id, d.source_name, i.run_id 
FROM data_sources AS d 
LEFT JOIN  ingest_runs AS i 
ON d.source_id = i.source_id AND i.status = 'success';
-- 2) Critical Sources Only + Successful Runs Only: Return source_id, source_name, and run_id
-- for only 'critical' data sources (drop 'standard' and NULL-tier sources completely), 
-- attaching only 'success' runs while still keeping 'critical' sources that have zero
--  successful runs.
SELECT d.source_id, d.source_name, i.run_id 
FROM data_sources AS d 
LEFT JOIN  ingest_runs AS i 
ON d.source_id = i.source_id AND i.status = 'success'
WHERE d.tier = 'critical';
-- Tweak question above for AND in ON clause 
SELECT d.source_id, d.source_name, i.run_id 
FROM data_sources AS d 
LEFT JOIN  ingest_runs AS i 
ON d.source_id = i.source_id AND i.status = 'success'
AND d.tier = 'critical';


--  Topic 3: Left Anti-Join & Full Outer Anti-Join — checking the right table's PK with
--  IS NULL and isolating unmatched rows from both sides.
SELECT * FROM api_clients;
SELECT * FROM webhook_events;
-- Orphaned Events (No RIGHT JOIN): Using only LEFT JOIN, return event_id and client_id 
-- for every row in webhook_events that has no matching client in api_clients.
SELECT w.event_id, w.client_id 
FROM  webhook_events AS w 
LEFT JOIN api_clients AS a
ON w.client_id = a.client_id 
WHERE a.client_id is NULL;

-- Two-Way Mismatch Audit: Write a single query returning c.client_id, c.client_name,
--  w.event_id, and w.client_id AS event_client_id for both clients with zero events and
--  orphaned events with no matching client (exclude all matched pairs).
SELECT c.client_id, c.client_name, w.event_id, w.client_id AS event_client_id 
FROM api_clients AS c 
FULL JOIN webhook_events AS w 
ON c.client_id = w.client_id 
WHERE w.event_id IS NULL OR c.client_id is NULL;


--  Topic 4: Self-Joins — = symmetry, downstream row fan-out in LEFT JOIN, and NULL keys 
--  in pair matching (this will directly build your Bucket 4 gotchas).
SELECT * FROM etl_tasks;
-- 1) Downstream Dependencies: Return task_name AS task and the direct child's task_name 
-- AS downstream_task for every task in etl_tasks (tasks with no downstream dependents
-- must still appear with NULL).
SELECT e.task_name AS task, c.task_name AS downstream_task
FROM etl_tasks as e 
LEFT JOIN etl_tasks as c 
ON e.task_id = c.upstream_task_id
ORDER BY e.task_id ASC;

-- 2) Unique Same-Team Pairs: Return task_a and task_b (both showing task_name) for
-- every unique pair of distinct tasks owned by the same owner_team, with no self-matches 
-- and no mirrored duplicates.
SELECT a.task_name AS task_a,
       b.task_name AS task_b
FROM etl_tasks AS a
INNER JOIN etl_tasks AS b
ON a.owner_team = b.owner_team
WHERE a.task_id < b.task_id;

SELECT * FROM etl_tasks;

-- ===========================================================================
-- DAY 5 - Arithematic & Expression Primitives 
-- ===========================================================================
-- Topics Covered are :- 
-- 1. Core Arithmetic & Type Rules (+, -, *, /, ^):
--    - Output type follows the input types; INT / INT stays an INT and truncates toward zero.
--    - Cast explicitly (::NUMERIC) or use a decimal literal for exact base-10 fractions (NUMERIC)
--      instead of binary floats (DOUBLE PRECISION).
--
-- 2. Remainder / Modulo (a % b, MOD(a, b)):
--    - Returns the integer remainder of a / b, preserving the sign of a.
--    - Used for divisibility checks, parity (even/odd), and periodic bucketing.
--
-- 3. NULL Propagation & Guards (COALESCE, NULLIF):
--    - Any arithmetic involving NULL evaluates to NULL.
--    - Use COALESCE(x, default) when NULL represents a known baseline (e.g., 0).
--    - Use NULLIF(denom, 0) before dividing to turn a zero denominator into NULL
--      and prevent division-by-zero errors.
--
-- 4. Rounding & Magnitude (ROUND(val, n), FLOOR(), CEIL(), ABS()):
--    - In PostgreSQL, two-argument ROUND(val, n) only accepts NUMERIC, not DOUBLE PRECISION.
--
-- 5. Alias Scope (expr AS alias_name):
--    - FROM and WHERE execute before SELECT.
--    - A SELECT alias works in ORDER BY, never in WHERE or in another expression in the same SELECT.
-- ===========================================================================
-- Create the Practice Table  - FOR TOPIC 1 - 
-- ===========================================================================
DROP TABLE IF EXISTS experiment_runs;

CREATE TEMP TABLE experiment_runs (
    run_id INT PRIMARY KEY,
    model_name TEXT,
    correct_preds INT,
    total_preds INT,
    raw_score INT,          -- strictly bounded on [2, 10]
    bytes_processed BIGINT,
    actual_val NUMERIC(10, 2),
    predicted_val NUMERIC(10, 2),
    temp_delta INT
);

INSERT INTO experiment_runs VALUES
    (1, 'baseline_v1',  7, 10,  8, 2621440, 12.50, 10.00, -7),
    (2, 'logreg_v2',   19, 25,  6, 1048576,  4.20,  4.50,  5),
    (3, 'tree_v3',     45, 50, 10, 5767168,  9.00,  9.00, -3),
    (4, 'nn_alpha',     3,  8,  2,  524288,  1.50,  2.75,  0);


SELECT * FROM experiment_runs;
-- ====================================================================================
-- Practice Questions -- TOPIC 1/5
-- 1. Exact Accuracy Proportion:
--    Return model_name and accuracy (correct_preds / total_preds) as an exact
--    NUMERIC proportion between 0 and 1 (not truncated to 0).
-- ANSI Method ⬇️ (My Preffered Method )
SELECT model_name, 
       CAST(correct_preds AS NUMERIC) / total_preds AS accuracy
FROM experiment_runs; 

-- POSTGRES METHOD ⬇️
SELECT model_name,
       (correct_preds::NUMERIC / total_preds) AS accuracy
FROM experiment_runs;

-- 2. Min-Max Normalized Percentage:
--    Knowing raw_score lies on the scale [2, 10], return model_name and its
--    normalized percentage using ((raw_score - 2) / (10 - 2)) * 100 in exact
--    NUMERIC arithmetic.

SELECT model_name,
       (CAST(raw_score - 2  AS NUMERIC) / (10 - 2) )*100 AS raw_percentage
FROM experiment_runs;

-- 3. Whole Blocks vs. Exact MiB:
--    ON bytes_processed 
--    Using binary megabytes (1 MiB = 1024^2 = 1048576 bytes), return
--    model_name, whole_mib_blocks (count of complete MiB chunks using
--    intentional integer division), and exact_mib (exact fractional MiB as
--    NUMERIC).

SELECT model_name,
       (bytes_processed/1048576) AS whole_mib_blocks,
       (bytes_processed/POWER(CAST(1024 AS NUMERIC),2)) AS exact_mib,
       pg_typeof(bytes_processed/POWER(CAST(1024 AS NUMERIC),2)) AS data_type
FROM experiment_runs;

-- 4. Squared Error & Type Audit:
--    Return model_name, squared_error computed as (actual_val - predicted_val)^2,
--    and error_type using pg_typeof(...) on that expression. Also test
--    pg_typeof(1024 ^ 2) vs. pg_typeof(1024::NUMERIC ^ 2) to observe the ^ rule
--    directly.
SELECT model_name,
       power((actual_val - predicted_val),2) AS squared_error,
       pg_typeof(power((actual_val - predicted_val),2)) AS error_type,
       pg_typeof(power(1024,2)) AS without_numeric,
       pg_typeof(power(CAST(1024 AS NUMERIC),2)) AS with_numeric
FROM experiment_runs;
       
SELECT * FROM experiment_runs;
-- 5. Signed Integer Truncation:
--    Return run_id, temp_delta, int_half (temp_delta / 2), and exact_half
--    (temp_delta divided by 2 as NUMERIC), ordered by run_id.
SELECT run_id, temp_delta, (temp_delta/2) AS int_half, (CAST(temp_delta AS NUMERIC)/2 ) AS exact_half
FROM experiment_runs
ORDER BY run_id;
-- ===========================================================================
-- Create the Practice Table  - FOR TOPIC 2 - 
-- ===========================================================================
DROP TABLE IF EXISTS job_logs;

CREATE TEMP TABLE job_logs (
    job_id INT PRIMARY KEY,
    pipeline_name TEXT,
    launch_year INT,
    duration_sec INT,
    batch_weight_kg NUMERIC(10, 2),
    clock_offset INT
);

INSERT INTO job_logs VALUES
    (101, 'ingest_orders',  2022,  125, 2.50, -7),
    (102, 'clean_clicks',   2023, 3600, 1.30, -4),
    (104, 'build_metrics',  2024,   59, 4.00,  5),
    (107, 'sync_warehouse', 2025,  245, 0.75, -1),
    (112, 'audit_ledger',   2026, 7384, 3.10, 10);

-- PRE INSPECTION QUERIS --> DATA PROFILING 
SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'job_logs' ORDER BY ordinal_position;
-- SELECT * FROM job_logs  LIMIT 5; --> (for large tables)
SELECT COUNT(*) AS total_rows,
       COUNT(batch_weight_kg) AS total_rows_of_col, -- USE this to compare with total_rows to identify null rows count in the column 
       MIN(batch_weight_kg) AS  lowest_value_in_col, -- lowest value in the column
       MAX(batch_weight_kg) AS  highest_value_in_col -- highest value in the column
FROM job_logs;
-- EXPLAIN (ANALYZE, BUFFERS) -- for big datasets or tables or with ACID PROPERTIES 
-- USE pg_typeof(col) -- TO check column data type useful while building queries 
-- ====================================================================================
-- Practice Questions -- TOPIC 2/5
-- 1. Parity Filter (Lesson 9 Pattern):
-- Return pipeline_name and launch_year for pipelines launched in even-numbered years.
SELECT * FROM job_logs;
-- ANSI METHOD -- 
SELECT pipeline_name, launch_year FROM job_logs WHERE MOD(launch_year,2) = 0;
-- POSTGRES SHORTHAND FOR MODULO 
SELECT pipeline_name, launch_year FROM job_logs WHERE launch_year % 2 = 0;

-- 2. Unit Decomposition (/ + MOD):
-- Return pipeline_name, duration_sec, full_minutes (whole minutes), and remaining_sec
-- (leftover seconds under 60), ensuring both columns reconstruct duration_sec via 60 * q + r.
SELECT  pipeline_name, 
        duration_sec,
        (duration_sec/60) AS full_minutes,
        (MOD(duration_sec,60)) AS remaining_sec
FROM job_logs;

-- 3. Deterministic Worker Sharding:
-- You have 4 parallel worker nodes numbered 0 to 3. Return job_id, pipeline_name,
-- and worker_bucket assigning each job deterministically by job_id,
-- ordered by worker_bucket, then job_id.
SELECT job_id, 
       pipeline_name,
       (MOD(job_id,4)) AS worker_bucket
FROM job_logs 
ORDER BY worker_bucket, job_id;

-- 4. Exact Increment Validation (NUMERIC Modulo):
-- Warehouse packaging requires batch_weight_kg to be an exact multiple of 0.25 kg.
-- Return pipeline_name, batch_weight_kg, and remainder_kg only for rows that
-- violate this rule (non-zero remainder).

SELECT pipeline_name,
       batch_weight_kg,
       (MOD(batch_weight_kg,0.25)) AS remainder_kg
FROM job_logs
WHERE MOD(batch_weight_kg,0.25) <> 0;
       

-- 5. Signed Remainder Audit:
-- Return pipeline_name, clock_offset, and offset_mod_4 computed as MOD(clock_offset, 4).

SELECT pipeline_name, 
       clock_offset,
       (MOD(clock_offset,4)) AS offset_mod_4
FROM job_logs;

-- ===========================================================================
-- Create the Practice Table  - FOR TOPIC 3 - 
-- ===========================================================================

-- ============================================================================
-- TOPIC 3/5: NULL Propagation & Guards (COALESCE, NULLIF)
-- Quick rules:
--   1. Any arithmetic with NULL returns NULL (even 0 * NULL).
--   2. COALESCE(a, b, ...) returns the first non-NULL value; 0 is NOT NULL.
--   3. NULLIF(a, b) returns NULL if a = b, otherwise returns a.
-- ============================================================================

DROP TABLE IF EXISTS ad_campaigns;

CREATE TEMP TABLE ad_campaigns (
    campaign_id INT PRIMARY KEY,
    campaign_name TEXT,
    domestic_rev NUMERIC(12, 2),
    intl_rev NUMERIC(12, 2),
    clicks INT,
    impressions INT,
    custom_budget NUMERIC(10, 2),
    default_budget NUMERIC(10, 2),
    latency_ms INT
);

INSERT INTO ad_campaigns VALUES
    (1, 'launch_q1',      120000.00, 80000.00,  450, 10000, 5000.00, 3000.00, 120),
    (2, 'local_promo',     45000.00,     NULL,  120,  4000,    NULL, 2500.00,  85),
    (3, 'paused_test',         0.00,     0.00,    0,     0,    NULL,    NULL,  -1),
    (4, 'beta_push',           NULL, 15000.00,   30,     0, 1000.00, 2000.00, 210),
    (5, 'brand_retarget',  90000.00,     NULL, NULL,  5000,    0.00, 4000.00,  -1);

SELECT * FROM ad_campaigns;

-- Step 0: Run your pre-inspection / profiling queries here first.
SELECT column_name, data_type, is_nullable  FROM information_schema.columns WHERE table_name = 'ad_campaigns' ORDER BY ORDINAL_POSITION;
SELECT * FROM ad_campaigns LIMIT 5; -- (Preview the dataset)
SELECT COUNT(*) AS total_rows, COUNT(custom_budget), MAX(latency_ms) AS MAX_latency, MIN(latency_ms) AS MIN_latency FROM ad_campaigns;
-- USE pg_typeof(column_name) to identify the datatypes of that columns , Use Explain (Analyze, Buffers) For large datasets 
-- ==========================================================================================
-- 1. Additive Guard + Priority Fallback (COALESCE & the 0 Trap):
-- Return campaign_name, total_rev (domestic_rev + intl_rev, treating missing
-- regional revenue as 0), and effective_budget (custom_budget -> default_budget -> 1000.00).
-- Prediction check: Before running, predict effective_budget for 'brand_retarget' and why.
SELECT campaign_name, 
       (COALESCE(domestic_rev,0) + COALESCE(intl_rev,0))  AS total_rev,
       COALESCE(custom_budget,default_budget,1000.00) AS effective_budget
FROM ad_campaigns;

-- 2. Safe Division (NULLIF) + Fallback Trade-Off:
-- Return campaign_name, exact NUMERIC ctr_pct = (clicks / impressions) * 100
-- guarded so impressions = 0 returns NULL, and safe_ctr_pct wrapping that with COALESCE(..., 0).
-- Audit check: Comparing 'paused_test' and 'brand_retarget', what diagnostic info disappears when NULL becomes 0?
SELECT campaign_name,
       (CAST(clicks AS NUMERIC) / NULLIF(impressions, 0))* 100 AS ctr_pct,
       COALESCE((CAST(clicks AS NUMERIC)/NULLIF(impressions,0))* 100,0) AS safe_ctr_pct
FROM ad_campaigns;


-- 3. Sentinel Cleaning Before Math (NULLIF):
-- Failed telemetry probes write -1 into latency_ms. Return campaign_name, latency_ms,
-- and exact NUMERIC latency_sec (dividing by 1000) so -1 evaluates to NULL instead of -0.001.
SELECT campaign_name, 
       latency_ms,
       CAST(NULLIF(latency_ms,-1)AS NUMERIC)/1000 AS latency_sec
FROM ad_campaigns;
SELECT * FROM ad_campaigns;

-- ===========================================================================
-- Create the Practice Table  - FOR TOPIC 4 - 
-- ===========================================================================
-- ============================================================================
-- TOPIC 4/5: Rounding, Truncation & Magnitude (ROUND, CEIL, FLOOR, TRUNC, ABS)
-- ============================================================================

DROP TABLE IF EXISTS billing_ledger;

CREATE TEMP TABLE billing_ledger (
    entry_id INT PRIMARY KEY,
    account_name TEXT,
    usage_gb NUMERIC(10, 4),
    unit_price NUMERIC(10, 4),
    fx_rate DOUBLE PRECISION,
    actual_spend NUMERIC(10, 2),
    budget_spend NUMERIC(10, 2),
    adjustment NUMERIC(10, 2)
);

INSERT INTO billing_ledger VALUES
    (1, 'acme_prod',    12.1000, 0.2500, 83.4567, 105.00, 100.00,  2.50),
    (2, 'beta_dev',      0.0001, 0.2500, 83.4567,  92.50, 100.00, -2.50),
    (3, 'gamma_stage',  12.0000, 0.3333, 83.4567, 100.00, 100.00, -2.30),
    (4, 'delta_ml',     15.8000, 0.2500, 83.4567, 118.40, 100.00,  2.30),
    (5, 'epsilon_test',  3.5000, 0.1450, 83.4567,  80.00, 100.00,  3.50);

SELECT * FROM billing_ledger;
-- Step 0: Profile billing_ledger (check which column is DOUBLE PRECISION).
SELECT column_name, data_type, numeric_scale, numeric_precision 
FROM information_schema.columns 
WHERE table_name = 'billing_ledger' 
ORDER BY ORDINAL_POSITION;
-- fx_rate column is double precision 
SELECT * FROM billing_ledger LIMIT 5;  -- (Preview the dataset)
SELECT COUNT(*) AS total_rows, COUNT(unit_price), MAX(unit_price) AS MAX_unit_price, MIN(unit_price) AS MIN_unit_price FROM billing_ledger;
-- USE pg_typeof(column_name) to identify the datatypes of that columns , Use Explain (Analyze, Buffers) For large datasets 
-- ==================================================================================================================================
-- 1. Billing Tiers (CEIL) + Negative Number Behavior (FLOOR vs. TRUNC vs. ROUND):
-- Storage bills per started whole GB (e.g., 0.0001 GB -> 1 GB, 12.0000 GB -> 12 GB).
-- Return account_name, usage_gb, billed_gb, adjustment,
-- adj_floor, adj_trunc, and adj_round (rounded to 0 decimal places).
-- Prediction check: Before running, predict adj_floor, adj_trunc, and adj_round
-- for 'gamma_stage' (-2.30) and 'beta_dev' (-2.50).
SELECT account_name, 
       usage_gb, 
       CEIL(usage_gb) AS billed_gb, 
       adjustment, 
       FLOOR(adjustment) AS adj_floor, 
       TRUNC(adjustment) AS adj_trunc, 
       ROUND(adjustment) AS adj_round
FROM billing_ledger;

-- 2. The 2-Arg ROUND Float Trap + Final-Boundary Rounding:
-- Compute exact NUMERIC inr_cost = (usage_gb * unit_price * fx_rate) rounded to 2 decimals.
-- Do NOT round intermediate usd_cost before multiplying by fx_rate.
-- Return account_name, inr_cost, and pg_typeof(inr_cost) AS cost_type.
-- Audit check: Why does calling ROUND(usage_gb * unit_price * fx_rate, 2) directly fail?
SELECT account_name,
       ROUND(usage_gb*unit_price*CAST(fx_rate AS NUMERIC),2) AS inr_cost,
       pg_typeof(ROUND(usage_gb*unit_price*CAST(fx_rate AS NUMERIC),2)) AS cost_type
FROM billing_ledger;
SELECT * FROM billing_ledger;

-- 3. Unsigned Variance & Threshold Filtering (ABS + WHERE Alias Scope):
-- Find accounts whose actual_spend differed from budget_spend by STRICTLY more than 5.00
-- in EITHER direction (overspent or underspent).
-- Return account_name, signed variance (actual_spend - budget_spend),
-- abs_variance, and pct_error = ROUND((ABS(actual_spend - budget_spend) / budget_spend) * 100, 2),
-- ordered by abs_variance DESC.
-- Check: Why can't you write WHERE abs_variance > 5.00 ?
SELECT account_name,
       (actual_spend - budget_spend) AS signed_variance,
       ABS(actual_spend - budget_spend) AS abs_variance,
       ROUND((ABS(actual_spend - budget_spend)/ NULLIF(budget_spend,0)) * 100, 2) AS pct_error
FROM billing_ledger
WHERE  ABS(actual_spend - budget_spend)> 5.00
ORDER BY abs_variance DESC;

SELECT * FROM billing_ledger;
-- ============================================================================
-- TOPIC 5/5: Alias Scope (CTEs), GREATEST/LEAST, & CASE WHEN
-- ============================================================================

DROP TABLE IF EXISTS pipeline_sla;

CREATE TEMP TABLE pipeline_sla (
    job_id INT PRIMARY KEY,
    job_name TEXT,
    p95_sec NUMERIC(8, 2),
    sla_limit_sec NUMERIC(8, 2),
    retry_sec NUMERIC(8, 2),
    cost_usd NUMERIC(8, 2)
);

INSERT INTO pipeline_sla VALUES
    (1, 'ingest_orders',   42.50,  60.00,  NULL,  1.20),
    (2, 'transform_rev',  135.00, 120.00, 15.00,  8.50),
    (3, 'export_ml',       60.00,  60.00,  0.00,  3.00),
    (4, 'backfill_logs',  310.00, 120.00, 45.00, 22.00),
    (5, 'audit_check',      NULL,  30.00,  NULL,  0.00);

SELECT * FROM pipeline_sla;

-- Step 0: Profile pipeline_sla cleanly (use billing_ledger lessons: right table & aliases).
SELECT column_name, data_type, numeric_scale, numeric_precision 
FROM information_schema.columns 
WHERE table_name = 'pipeline_sla' 
ORDER BY ORDINAL_POSITION;
SELECT * FROM pipeline_sla LIMIT 5;  -- (Preview the dataset)
SELECT COUNT(*) AS total_rows, COUNT(retry_sec), MAX(retry_sec) AS MAX_retry_sec, MIN(retry_sec) AS MIN_retry_sec FROM pipeline_sla;
-- USE pg_typeof(column_name) to identify the datatypes of that columns , Use Explain (Analyze, Buffers) For large datasets 
-- ============================================================================================================  
SELECT * FROM pipeline_sla;
-- 1. Row-Wise Clamping & NULL Quirk (GREATEST / LEAST):
-- Return job_name, p95_sec, sla_limit_sec, and
-- overage_sec = GREATEST(p95_sec - sla_limit_sec, 0) so non-breaching jobs clamp to 0.
-- Prediction check: What does overage_sec return for 'audit_check' in PostgreSQL,
-- and why is that a portability trap if you move this query to MySQL?
SELECT job_name,
       p95_sec,
       sla_limit_sec,
       GREATEST(p95_sec - sla_limit_sec,0) AS overage_sec
FROM pipeline_sla;
-- postgres will return 0 for audit_check 
-- However, MySQL or ANSI will return NULL because this platform infer that it can;t reason where value are null so return null due to uncertainity of what it the value 
-- 2. Branch Ordering & IS NULL Guard (CASE WHEN):
-- Return job_name, p95_sec, sla_limit_sec, and sla_status:
--   - 'missing_telemetry' when p95_sec IS NULL
--   - 'critical' when p95_sec > sla_limit_sec * 2
--   - 'breached' when p95_sec > sla_limit_sec
--   - 'ok' otherwise
-- Audit check: What bug happens if you place 'breached' above 'critical'?
SELECT job_name,
       p95_sec,
       sla_limit_sec,
       CASE WHEN  p95_sec IS NULL  THEN 'missing_telemetry'
            WHEN  p95_sec > sla_limit_sec * 2  THEN 'critical'
            WHEN  p95_sec > sla_limit_sec  THEN 'breached'
            ELSE 'ok'
       END  AS sla_status
FROM pipeline_sla;
SELECT * FROM pipeline_sla;
-- When evaluating nested, one-sided inequalities along a single continuum, conditional branches
--  must be ordered monotonically from the most restrictive extreme inward toward the baseline. 
-- Because sequential evaluation short-circuits on the first satisfied predicate, positioning a 
-- broader condition ahead of a narrower one allows it to subsume the extreme range—prematurely
--  intercepting qualifying values and relegating the stricter branch to unreachable dead code.
--  Conversely, in SQL, `NULL` resides outside the continuum under three-valued logic 
-- (yielding `UNKNOWN` rather than `TRUE`), so an explicit `IS NULL` check will not conflict 
-- with numeric predicates—yet placing it first remains best practice so a catch-all `ELSE` never 
-- silently absorbs missing data.    

-- 3. Reusing Derived Expressions Cleanly (CTE + Alias Scope):
-- In a CTE named job_metrics, compute:
--   cost_per_min = ROUND(cost_usd / (NULLIF(p95_sec, 0) / 60), 2)
-- In the outer query, select job_name, cost_per_min, and cost_tier
-- ('high' when cost_per_min >= 4.00, 'moderate' otherwise),
-- filter to WHERE cost_per_min >= 2.00, and order by cost_per_min DESC.
-- Check: Why can the outer WHERE and CASE WHEN use cost_per_min directly here?
WITH job_metrics AS (
     SELECT job_name, (ROUND(cost_usd / (NULLIF(p95_sec, 0) / 60), 2)) AS cost_per_min
     FROM pipeline_sla
)
SELECT job_name,
       cost_per_min,
       CASE WHEN cost_per_min >= 4.00 THEN 'high'
            ELSE 'moderate'
       END AS cost_tier
FROM job_metrics
WHERE cost_per_min  >= 2.00  
ORDER BY cost_per_min DESC;
-- In CTE's outer select are allowed to use alias in where 
-- and select whereas non CTE query does not because  temperory table are creates regular input column (alias) for primary selection  

-- =================================================================================================================
-- BASELINE SYNTAX QUERIES — DAY 05 (Warmup Joins/NULLs + Lesson 9 Arithmetic & Expression Primitives)
-- =================================================================================================================

-- -----------------------------------------------------------------------------------------------------------------
-- 0. DATA PROFILING BASELINE (Run first on any unfamiliar table)
-- -----------------------------------------------------------------------------------------------------------------
SELECT column_name, data_type, is_nullable, numeric_precision, numeric_scale
FROM information_schema.columns
WHERE table_name = 'target_table'
ORDER BY ordinal_position;

SELECT * FROM target_table LIMIT 5; -- Preview sample rows

SELECT COUNT(*) AS total_rows,
       COUNT(target_col) AS non_null_rows,       -- Compare with total_rows to spot NULLs
       MIN(target_col) AS min_val,               -- Spot sentinels (e.g., -1, 0)
       MAX(target_col) AS max_val
FROM target_table;

-- Check inferred expression type:  SELECT pg_typeof(expr);
-- Inspect physical plan on scale:  EXPLAIN (ANALYZE, BUFFERS) SELECT ...;


-- -----------------------------------------------------------------------------------------------------------------
-- 1. JOINS, ANTI-JOINS, SELF-JOINS & NULL THREE-VALUED LOGIC (Warmup Topics 1–4)
-- -----------------------------------------------------------------------------------------------------------------

-- 1A. LEFT JOIN Filter Timing (ON vs. WHERE) + NULL-Safe Exclusion (IS DISTINCT FROM)
SELECT l.id,
       l.name,
       r.child_id
FROM left_table AS l
LEFT JOIN right_table AS r
    ON l.id = r.left_id
   AND r.status = 'success'                      -- Filter RIGHT table in ON: keeps unmatched left rows as NULL
-- AND l.tier = 'critical'                       -- Filter LEFT table in ON: keeps non-critical left rows with NULL right cols
WHERE l.tier IS DISTINCT FROM 'excluded'         -- NULL-safe != (keeps NULL rows; standard != drops NULLs)
  AND l.metric > 30;                             -- Standard comparison drops NULL rows (UNKNOWN in 3VL)

-- 1B. Anti-Joins: Left Anti-Join (Orphans, no RIGHT JOIN) & Full Outer Anti-Join (Two-Way Mismatch Audit)
-- Left Anti-Join (rows in A with no match in B — ALWAYS check B's non-nullable PK):
SELECT a.id, a.fk_id
FROM table_a AS a
LEFT JOIN table_b AS b ON a.fk_id = b.id
WHERE b.id IS NULL;

-- Full Outer Anti-Join (unmatched rows from BOTH sides, excluding matched pairs):
SELECT a.id AS a_id, b.id AS b_id
FROM table_a AS a
FULL OUTER JOIN table_b AS b ON a.id = b.a_id
WHERE a.id IS NULL OR b.id IS NULL;

-- 1C. Self-Joins: Hierarchy Fan-Out (Parent -> Child) & Unique Non-Mirrored Pairs
-- Downstream children (LEFT JOIN keeps leaf nodes with NULL child; "=" is symmetric—swap column roles, not sides):
SELECT parent.name AS task,
       child.name AS downstream_task
FROM nodes AS parent
LEFT JOIN nodes AS child
    ON parent.id = child.parent_id;

-- Unique same-group pairs (a.id < b.id blocks self-matches AND mirrored duplicates; NULL keys never match on =):
SELECT a.name AS item_a,
       b.name AS item_b
FROM nodes AS a
INNER JOIN nodes AS b
    ON a.group_col = b.group_col
   AND a.id < b.id;                              -- Equivalent to putting a.id < b.id in WHERE for INNER JOIN


-- -----------------------------------------------------------------------------------------------------------------
-- 2. ARITHMETIC, MODULO, NULL GUARDS, ROUNDING & MAGNITUDE (Lesson 9 Topics 1–4 Combined)
-- -----------------------------------------------------------------------------------------------------------------
SELECT id,

       -- [Topic 1] Intentional INT Division vs. Exact NUMERIC Casting & Exponentiation
       int_a / int_b                                                      AS whole_quotient,     -- Truncates toward 0 (e.g., -7 / 2 = -3)
       CAST(int_a AS NUMERIC) / int_b                                     AS exact_ratio_ansi,   -- ANSI preferred (cast operand BEFORE /)
       int_a::NUMERIC / int_b                                             AS exact_ratio_pg,     -- PostgreSQL shorthand
       POWER(CAST(base_int AS NUMERIC), 2)                                AS exact_pow_ansi,     -- ANSI; raw POWER(int, 2) or 1024^2 returns DOUBLE PRECISION
       (base_int::NUMERIC ^ 2)                                            AS exact_pow_pg,       -- PG shorthand returning NUMERIC

       -- [Topic 2] Modulo & Decomposition (ANSI MOD vs. PG %, works on INT & NUMERIC; preserves dividend sign)
       duration_sec / 60                                                  AS full_minutes,       -- 60 * q + r = duration_sec
       MOD(duration_sec, 60)                                              AS rem_sec_ansi,       -- ANSI; PG shorthand: duration_sec % 60
       MOD(id, 4)                                                         AS worker_bucket,      -- Deterministic 0..N-1 sharding

       -- [Topic 3] NULL Propagation Guards (COALESCE fallback + NULLIF zero-div & sentinel stripping)
       COALESCE(part_a, 0) + COALESCE(part_b, 0)                          AS safe_sum,           -- Guard each operand; 0 is NOT NULL
       COALESCE(custom_val, default_val, 1000.00)                         AS priority_fallback,  -- First non-NULL wins (0.00 stops fallback)
       CAST(num AS NUMERIC) / NULLIF(denom, 0)                            AS safe_div_nullable,  -- Turns 0 -> NULL (preserves audit signal)
       COALESCE(CAST(num AS NUMERIC) / NULLIF(denom, 0), 0)               AS safe_div_zeroed,    -- Coerces NULL -> 0 (hides 0/0 vs NULL/N)
       CAST(NULLIF(raw_ms, -1) AS NUMERIC) / 1000                         AS clean_sentinel_sec, -- Strip sentinel in native type before cast

       -- [Topic 4] Rounding, Truncation & Magnitude (Round ONLY at final boundary; 2-arg ROUND needs NUMERIC in PG)
       CEIL(usage_gb)                                                     AS billed_gb,          -- Toward +inf (-2.3 -> -2, 0.0001 -> 1)
       FLOOR(adjustment)                                                  AS adj_floor,          -- Toward -inf (-2.3 -> -3)
       TRUNC(adjustment)                                                  AS adj_trunc,          -- Toward 0    (-2.3 -> -2)
       ROUND(adjustment)                                                  AS adj_round_0dp,      -- PG NUMERIC: half away from 0 (-2.5 -> -3); FLOAT: half-to-even
       ROUND(num_col * CAST(float_col AS NUMERIC), 2)                     AS exact_2dp_cost,     -- Cast DOUBLE PRECISION -> NUMERIC before 2-arg ROUND
       ABS(actual_val - budget_val)                                       AS abs_variance        -- Unsigned distance for symmetric thresholds

FROM source_metrics
WHERE MOD(year_col, 2) = 0                       -- Parity filter (PG shorthand: year_col % 2 = 0)
  AND MOD(weight_kg, 0.25) <> 0                  -- Exact NUMERIC increment violation check
  AND ABS(actual_val - budget_val) > 5.00        -- Repeat expression in WHERE (runs before SELECT alias exists)
ORDER BY abs_variance DESC;                      -- SELECT alias IS valid in ORDER BY (runs after SELECT)


-- -----------------------------------------------------------------------------------------------------------------
-- 3. ALIAS SCOPE (CTE), ROW-WISE CLAMPING & SHORT-CIRCUIT CASE WHEN (Lesson 9 Topic 5 Combined)
-- -----------------------------------------------------------------------------------------------------------------
-- Logical model: CTE output columns become regular input columns in outer FROM (usable in WHERE, CASE, SELECT, ORDER BY).
-- Physical model (PG 12+): Single-reference non-recursive CTEs are inlined by the planner unless marked AS MATERIALIZED.
WITH derived_metrics AS (
    SELECT job_name,
           p95_sec,
           sla_limit_sec,
           GREATEST(p95_sec - sla_limit_sec, 0)                           AS overage_sec,        -- Row-wise max (PG ignores NULL -> 0; MySQL/Oracle -> NULL)
           LEAST(p95_sec, sla_limit_sec)                                  AS capped_sec,         -- Row-wise min (same PG vs. MySQL NULL trap)
           ROUND(cost_usd / (NULLIF(p95_sec, 0) / 60), 2)                 AS cost_per_min        -- Computed once, reused cleanly below
    FROM pipeline_sla
)
SELECT job_name,
       overage_sec,
       cost_per_min,

       -- Searched CASE WHEN: IS NULL first (avoids ELSE absorbing NULL), then monotonic extreme -> baseline
       CASE
           WHEN p95_sec IS NULL              THEN 'missing_telemetry'    -- Never write CASE col WHEN NULL (= NULL is UNKNOWN)
           WHEN p95_sec > sla_limit_sec * 2  THEN 'critical'             -- Strictest extreme FIRST (prevents subsumption/dead code)
           WHEN p95_sec > sla_limit_sec      THEN 'breached'
           ELSE 'ok'
       END AS sla_status,                                                -- Alias ALWAYS goes after END

       CASE
           WHEN cost_per_min >= 4.00 THEN 'high'
           ELSE 'moderate'
       END AS cost_tier

FROM derived_metrics
WHERE cost_per_min >= 2.00                       -- Legal here because cost_per_min is a column from derived_metrics
ORDER BY cost_per_min DESC;