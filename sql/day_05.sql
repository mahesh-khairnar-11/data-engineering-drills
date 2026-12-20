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
-- ORDER BY e.task_id ASC;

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







-- =================================================================================================================
-- Baseline Query 
-- =================================================================================================================
