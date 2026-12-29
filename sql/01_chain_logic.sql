-- Unlike a textbook drill, none of the requirements below will name SQL functions 
-- or point to gotchas—you have to read the raw data and business rules, diagnose 
-- the traps yourself, and choose the right PostgreSQL mechanisms from scratch in a blank
-- ======================================================================================
-- Scenario: VoltGrid EV Fast-Charging — Settlement & Telemetry Audit
-- ======================================================================================
-- You just joined VoltGrid as a Data Engineer. Each night, fast-charging 
-- stations dump raw session logs into a staging table before finance 
-- calculates billing and reliability engineers flag faulty chargers. 
-- Yesterday's billing pipeline crashed on one station, silently mispriced 
-- promo sessions, and routed a legacy test charger to an invalid worker shard.
-- Your job is to profile the raw batch first, then write a single chained
--  multi-step query that produces a clean, type-safe settlement and anomaly audit table.

-- Task WorkFlow
-- Phase 0: Setup,5 min,Idempotent session-only table creation + seed load
-- Phase 1: Blind Profiling,20 min,5-query profiling sweep + 4 diagnostic findings
-- Phase 2: Chained Audit Pipeline,60 min,Multi-CTE transformation query meeting all 10 business rules
-- Phase 3: Runtime & Type Audits,20 min,"Runtime type audit, query plan check, and negative-rounding probe"
-- Phase 4: Interview Curveballs,15 min,4 live-screen architecture/edge-case questions (no code)

DROP TABLE IF EXISTS raw_charge_sessions;

CREATE TEMP TABLE raw_charge_sessions (
    session_id          INT,
    charger_id          INT,
    session_ts          TIMESTAMP,
    raw_telemetry_bytes BIGINT,
    duration_sec        INT,
    energy_kwh          NUMERIC(10, 3),
    expected_kwh        NUMERIC(10, 3),
    ambient_temp_c      INT,
    clock_drift_sec     NUMERIC(6, 2),
    override_fee_usd    NUMERIC(8, 2),
    base_fee_usd        NUMERIC(8, 2)
);

INSERT INTO raw_charge_sessions VALUES
    (1001,  12, '2026-12-26 08:15:00', 5242880, 3725, 45.500, 44.000, 30,  1.40, NULL,  5.00),
    (1002,  -7, '2026-12-26 09:00:00', 2621440, 1800, 20.000, 25.000, 18, -2.50, 0.00,  5.00),
    (1003,  15, '2026-12-26 09:30:00', 1572864,   -1, 18.750, 16.000, 42, -2.30, 12.50, 5.00),
    (1004,  18, '2026-12-26 10:00:00',  524288,    0,  0.000,  0.000, 22,  0.00, NULL,  2.00),
    (1005,  21, '2026-12-26 10:45:00', 7864320, 2465, 31.300, 20.000, 38,  6.80, -3.00, 5.00),
    (1006,  24, '2026-12-26 11:10:00', 3145728,  900,   NULL, 15.000, 26,  NULL, 45.00, 5.00),
    (1007,  27, '2026-12-26 11:25:00', 1048576,  600,  0.000, 10.000, 20, -5.40, NULL,  NULL),
    (1008,  31, '2026-12-26 11:40:00', 4194304, 3600, 60.000, 50.000, 34,  5.00, 10.00, 5.00),
    (1001,  12, '2026-12-26 08:15:00', 5242880, 3725, 45.500, 44.000, 30,  1.40, NULL,  5.00);

SELECT * FROM raw_charge_sessions;
-- PHASE 1 Profiling --
-- Query 1 -- Schema Check -- Data types and Numeric Scale
-- 1A -- 
SELECT 
      table_schema,
      column_name,
      data_type,
      numeric_precision,
      numeric_scale,
      is_nullable -- this line was forgotten 
FROM information_schema.columns 
WHERE table_name = 'raw_charge_sessions'
ORDER BY ORDINAL_POSITION;
-- 1B -- Enforced Constraints 
-- Part 1  ANSI view -- 
SELECT 
      tc.table_schema,
      tc.table_name,
      tc.constraint_name,
      tc.constraint_type,
      kcu.column_name
FROM information_schema.table_constraints AS tc 
LEFT JOIN information_schema.key_column_usage AS kcu
ON tc.constraint_name = kcu.constraint_name
AND tc.table_schema = kcu.table_schema 
-- forget below two lines 
AND tc.table_name = kcu.table_name
WHERE tc.table_name = 'raw_charge_sessions';

-- Part 2 PG view --
SELECT 
      conname                      AS constraint_name,
      contype                      AS constraint_type,
      pg_get_constraintdef(oid)    AS exact_definition
FROM pg_constraint                 -- wrote your table name instead pg_constraint here 
WHERE conrelid = 'raw_charge_sessions'::regclass; 

-- Query 2 -- Null & dummy placeholders 
-- For Null records -- Specifically in Postgres
-- PG shortcut for track all null records --
SELECT * FROM raw_charge_sessions AS rcs WHERE NOT(rcs IS NOT NULL);
-- Identify null percentage for specific columns -- 
SELECT 
      COUNT(*)                         AS total_rows,
      COUNT(*) - COUNT(clock_drift_sec)       AS num_nulls,
      -- COUNT(*) - COUNT(cat_cols)       AS cat_nulls,
      ROUND(100.0*(CAST(COUNT(*) - COUNT(clock_drift_sec) AS NUMERIC)/NULLIF(COUNT(*),0)),2) AS num_null_pct
FROM raw_charge_sessions;
-- NON null placeholder --
SELECT 
      MIN(duration_sec)              AS min_duration,
      MAX(duration_sec)              AS max_duration,
      MIN(override_fee_usd)          AS min_override,
      ROUND(AVG(override_fee_usd),2) AS Avg_override,
      MAX(override_fee_usd)          AS max_override,
      MIN(session_ts)                AS earliest_session,
      MAX(session_ts)                AS latest_session
FROM raw_charge_sessions;
-- Preview -- 
SELECT * FROM raw_charge_sessions LIMIT 10;

-- Null Percent Count -- 
SELECT 
      COUNT(*)   AS total_rows,
      COUNT(*) - COUNT(override_fee_usd) AS num_null_col,
   -- COUNT(*) - COUNT(cat_cols)
      ROUND(100.0*(CAST(COUNT(*) - COUNT(override_fee_usd) AS NUMERIC)/NULLIF(COUNT(*),0)),2) AS num_null_pct
FROM raw_charge_sessions;

-- Query 3 Duplicate records and MIN MAX timestamp
SELECT 
      COUNT(*)                              AS total_rows,
      COUNT(DISTINCT session_id)            AS unique_rows,
      COUNT(*) - COUNT(DISTINCT session_id) AS duplicate_rows
FROM raw_charge_sessions; 
SELECT 
      MIN(duration_sec)              AS min_duration,
      MAX(duration_sec)              AS max_duration,
      MIN(override_fee_usd)          AS min_override,
      ROUND(AVG(override_fee_usd),2) AS Avg_override,
      MAX(override_fee_usd)          AS max_override,
      MIN(session_ts)                AS earliest_session,
      MAX(session_ts)                AS latest_session
FROM raw_charge_sessions;

-- Query 4 
SELECT 
      MIN(ambient_temp_c)       AS MIN_temp,
      MAX(ambient_temp_c)       AS MAX_temp
FROM raw_charge_sessions;
-- [10 min bound and 50 max bound with min max scaling to 
-- noramlize temp in range 0-100 % ]

-- 5B. Top Values / Frequency Distribution (Categories & Sentinel Spikes)
-- Use: Exposes mixed casing ('USA' vs. 'usa'), typos, trailing whitespace,
-- category skew, NULL bucket size (all NULLs group together), and repeated
-- placeholder/sentinel values (-1, -999, 0, 'UNKNOWN', 'N/A').

-- Columns needed: Low-to-medium cardinality text/status/flag columns and
-- discrete numeric columns where sentinel codes might repeat (avoid continuous
-- decimals/bytes/timestamps, which usually have too many unique values to spike).

-- Key watch-out: ORDER BY row_count DESC works because SQL evaluates ORDER BY 
-- after SELECT aliases are created (unlike WHERE). And remember: no trailing
-- comma after the last expression before FROM.

-- SQL
-- SELECT
--     cat_col,
--     COUNT(*) AS row_count
-- FROM your_table
-- GROUP BY cat_col
-- ORDER BY row_count DESC
-- LIMIT 10;

-- ============================================================
-- PHASE 1 PROFILE SUMMARY (raw_charge_sessions | 2026-12-26)
-- Schema/Constraints : pg_temp_*, 11 cols all nullable, 0 constraints
-- Grain & Freshness  : 9 rows, 8 unique session_ids (dup: 1001) | 08:15–11:40
-- NULLs              : energy_kwh (1006), clock_drift_sec (1006),
--                      override_fee_usd (1001x2,1004,1007), base_fee_usd (1007)
-- Sentinels & Traps  : duration_sec = -1 (1003), duration_sec = 0 (1004),
--                      expected_kwh = 0.000 (1004), charger_id = -7 (1002),
--                      override_fee_usd = -3.00 (1005) / 45.00 (1006)
-- Domain Bounds      : ambient_temp_c obs [18, 42] -> normalize on rated [10, 50]
-- ============================================================

-- PHASe 2 - Chained Audit Pipeline 
-- Remove corrections when active recall done 2 more time on this chain_logic_cte query 🚩🚩🚩
DROP TABLE IF EXISTS voltgrid;
CREATE TEMP TABLE voltgrid AS 
WITH
cte_1_clean AS (
    SELECT
        session_id,
        charger_id,
        session_ts,
        raw_telemetry_bytes,
        duration_sec,
        NULLIF(duration_sec, -1) AS clean_duration_sec,
        energy_kwh,
        expected_kwh,
        ambient_temp_c,
        clock_drift_sec,
        -- [CHANGED] Removed ABS() so variance_pct keeps its +/- sign (under-delivery stays negative); changed 100 to 100.0
        100.0 * ((energy_kwh - expected_kwh) / NULLIF(expected_kwh, 0)) AS variance_pct,
        -- [ADDED] Compute raw_effective_fee once here (DRY) instead of repeating COALESCE twice in cte_2_metrics
        COALESCE(override_fee_usd, base_fee_usd) AS raw_effective_fee
    FROM raw_charge_sessions
),
cte_2_metrics AS (
    SELECT
        session_id,
        session_ts,
        charger_id,
        clean_duration_sec / 60 AS whole_minutes,
        MOD(clean_duration_sec, 60) AS leftover_seconds,
        raw_telemetry_bytes / POWER(CAST(1024 AS NUMERIC), 2) AS telemetry_mib,
        energy_kwh / (CAST(NULLIF(clean_duration_sec, 0) AS NUMERIC) / 3600) AS avg_kw,
        -- [CHANGED] Removed ROUND(..., 2) from this CTE (moved to final outer SELECT) and used 100.0
        100.0 * (CAST(ambient_temp_c - 10 AS NUMERIC) / (50 - 10)) AS thermal_load_pct,
        CASE
            WHEN energy_kwh IS NULL THEN NULL
            -- [CHANGED] Replaced Postgres-only % with ANSI MOD(); fixed shortcut comment below
            WHEN MOD(energy_kwh, 0.25) <> 0 THEN TRUE
            ELSE FALSE
        END AS is_tick_violation,
        -- [CHANGED] Corrected fast-alternate comment: (MOD(energy_kwh, 0.25) <> 0) AS is_tick_violation
        -- [CHANGED] Fixed alias typo: shared_group -> shard_group
        charger_id / 4 AS shard_group,
        MOD(charger_id, 4) AS worker_shard,
        variance_pct,
        CASE
            WHEN variance_pct IS NULL THEN 'UNMEASURED'
            -- [CHANGED] Added ABS(variance_pct) on all tier checks now that variance_pct is signed
            WHEN ABS(variance_pct) >= 50 THEN 'SEVERE'
            WHEN ABS(variance_pct) >= 20 THEN 'HIGH'
            WHEN ABS(variance_pct) >= 10 THEN 'MODERATE'
            ELSE 'NORMAL'
        END AS variance_tier,
        -- [CHANGED] Fixed boundary operator: >= 5 -> > 5.00 (exact 5.00 on session 1008 is compliant)
        (ABS(clock_drift_sec) > 5.00) AS is_drift_breach,
        -- [CHANGED] Reused raw_effective_fee from cte_1_clean and used 0.00 / 25.00 decimal bounds
        CASE
            WHEN raw_effective_fee IS NULL THEN NULL
            ELSE GREATEST(0.00, LEAST(25.00, raw_effective_fee))
        END AS final_fee_usd,
        clock_drift_sec
    FROM cte_1_clean
)
SELECT
    session_id,
    session_ts,
    charger_id,
    whole_minutes,
    leftover_seconds,
    ROUND(telemetry_mib, 2) AS telemetry_mib,         -- [ADDED] Missing column alias (otherwise outputs "round")
    ROUND(avg_kw, 2) AS avg_kw,                       -- [ADDED] Missing column alias
    -- [REMOVED] pg_typeof(avg_kw) AS avg_kw_type (move to Phase 3 Type Audit query)
    ROUND(thermal_load_pct, 2) AS thermal_load_pct,   -- [ADDED] Moved ROUND(..., 2) here from cte_2_metrics
    is_tick_violation,
    shard_group,                                      -- [CHANGED] Fixed typo: shared_group -> shard_group
    worker_shard,
    ROUND(variance_pct, 2) AS variance_pct,           -- [ADDED] Missing column alias
    variance_tier,
    is_drift_breach,
    ROUND(final_fee_usd, 2) AS final_fee_usd,       -- [ADDED] Final-boundary rounding so 0 and 25.0 display as 0.00 / 25.00
    clock_drift_sec
FROM cte_2_metrics
-- Toggle ON to isolate the 6 audit-actionable rows (1002, 1004, 1005, 1006, 1007, 1008):
-- WHERE variance_tier IN ('SEVERE', 'HIGH', 'UNMEASURED') OR is_tick_violation = TRUE OR is_drift_breach = TRUE
ORDER BY session_id ASC, session_ts ASC;
SELECT * FROM raw_charge_sessions;

-- Phase 3 Runtime Verification Probes 
-- Type Audit -- 
SELECT 
    pg_typeof(telemetry_mib) As datatype_telemetry_mib,
    pg_typeof(avg_kw) AS datatype_avg_kw,
    pg_typeof(thermal_load_pct) AS datatype_thermal_load_pct,
    pg_typeof(variance_pct) AS datatype_variance_pct
FROM voltgrid LIMIT 1;
-- Signed_Direction_Probe -- 
SELECT 
      clock_drift_sec AS raw,
      FLOOR(clock_drift_sec),
      TRUNC(clock_drift_sec),
      CEIL(clock_drift_sec),
      ROUND(clock_drift_sec)
FROM voltgrid WHERE clock_drift_sec < 0;
-- ROUND(-2.50) = -3 in PostgreSQL (NUMERIC uses round half away from zero: -2.5 -> -3, +2.5 -> +3)
-- round(-2.5)  = -2 in Python (uses round half to even / banker's rounding: -2.5 -> -2, -3.5 -> -4)
-- Execution Plan Check is added on actual query so i will copy the actual query and run exectuion plan on top of it 
EXPLAIN (ANALYZE, BUFFERS)
WITH
cte_1_clean AS MATERIALIZED  (
    SELECT
        session_id,
        charger_id,
        session_ts,
        raw_telemetry_bytes,
        duration_sec,
        NULLIF(duration_sec, -1) AS clean_duration_sec,
        energy_kwh,
        expected_kwh,
        ambient_temp_c,
        clock_drift_sec,
        -- [CHANGED] Removed ABS() so variance_pct keeps its +/- sign (under-delivery stays negative); changed 100 to 100.0
        100.0 * ((energy_kwh - expected_kwh) / NULLIF(expected_kwh, 0)) AS variance_pct,
        -- [ADDED] Compute raw_effective_fee once here (DRY) instead of repeating COALESCE twice in cte_2_metrics
        COALESCE(override_fee_usd, base_fee_usd) AS raw_effective_fee
    FROM raw_charge_sessions
),
cte_2_metrics AS (
    SELECT
        session_id,
        session_ts,
        clean_duration_sec / 60 AS whole_minutes,
        MOD(clean_duration_sec, 60) AS leftover_seconds,
        raw_telemetry_bytes / POWER(CAST(1024 AS NUMERIC), 2) AS telemetry_mib,
        energy_kwh / (CAST(NULLIF(clean_duration_sec, 0) AS NUMERIC) / 3600) AS avg_kw,
        -- [CHANGED] Removed ROUND(..., 2) from this CTE (moved to final outer SELECT) and used 100.0
        100.0 * (CAST(ambient_temp_c - 10 AS NUMERIC) / (50 - 10)) AS thermal_load_pct,
        CASE
            WHEN energy_kwh IS NULL THEN NULL
            -- [CHANGED] Replaced Postgres-only % with ANSI MOD(); fixed shortcut comment below
            WHEN MOD(energy_kwh, 0.25) <> 0 THEN TRUE
            ELSE FALSE
        END AS is_tick_violation,
        -- [CHANGED] Corrected fast-alternate comment: (MOD(energy_kwh, 0.25) <> 0) AS is_tick_violation
        -- [CHANGED] Fixed alias typo: shared_group -> shard_group
        charger_id / 4 AS shard_group,
        MOD(charger_id, 4) AS worker_shard,
        variance_pct,
        CASE
            WHEN variance_pct IS NULL THEN 'UNMEASURED'
            -- [CHANGED] Added ABS(variance_pct) on all tier checks now that variance_pct is signed
            WHEN ABS(variance_pct) >= 50 THEN 'SEVERE'
            WHEN ABS(variance_pct) >= 20 THEN 'HIGH'
            WHEN ABS(variance_pct) >= 10 THEN 'MODERATE'
            ELSE 'NORMAL'
        END AS variance_tier,
        -- [CHANGED] Fixed boundary operator: >= 5 -> > 5.00 (exact 5.00 on session 1008 is compliant)
        (ABS(clock_drift_sec) > 5.00) AS is_drift_breach,
        -- [CHANGED] Reused raw_effective_fee from cte_1_clean and used 0.00 / 25.00 decimal bounds
        CASE
            WHEN raw_effective_fee IS NULL THEN NULL
            ELSE GREATEST(0.00, LEAST(25.00, raw_effective_fee))
        END AS final_fee_usd,
        clock_drift_sec
    FROM cte_1_clean
)
SELECT
    session_id,
    session_ts,
    whole_minutes,
    leftover_seconds,
    ROUND(telemetry_mib, 2) AS telemetry_mib,         -- [ADDED] Missing column alias (otherwise outputs "round")
    ROUND(avg_kw, 2) AS avg_kw,                       -- [ADDED] Missing column alias
    -- [REMOVED] pg_typeof(avg_kw) AS avg_kw_type (move to Phase 3 Type Audit query)
    ROUND(thermal_load_pct, 2) AS thermal_load_pct,   -- [ADDED] Moved ROUND(..., 2) here from cte_2_metrics
    is_tick_violation,
    shard_group,                                      -- [CHANGED] Fixed typo: shared_group -> shard_group
    worker_shard,
    ROUND(variance_pct, 2) AS variance_pct,           -- [ADDED] Missing column alias
    variance_tier,
    is_drift_breach,
    ROUND(final_fee_usd, 2) AS final_fee_usd,       -- [ADDED] Final-boundary rounding so 0 and 25.0 display as 0.00 / 25.00
    clock_drift_sec
FROM cte_2_metrics
-- Toggle ON to isolate the 6 audit-actionable rows (1002, 1004, 1005, 1006, 1007, 1008):
-- WHERE variance_tier IN ('SEVERE', 'HIGH', 'UNMEASURED') OR is_tick_violation = TRUE OR is_drift_breach = TRUE
ORDER BY session_id ASC, session_ts ASC;

-- ============================================================
-- PHASE 4 — INTERVIEW CURVEBALLS
-- ============================================================

-- 1. Negative Modulo (charger_id = -7) & Safe 0..3 Sharding:
--    PostgreSQL/ANSI SQL truncates integer division toward zero (-7 / 4 = -1),
--    so MOD(-7, 4) = -7 - (4 * -1) = -3 (keeps the dividend's sign).
--    Python floors division toward negative infinity (-7 // 4 = -2),
--    so -7 % 4 = -7 - (4 * -2) = 1 (keeps the divisor's sign).
--    Safe SQL 0..3 bucket formula: MOD(MOD(charger_id, 4) + 4, 4)
--    (guarantees non-negative 0..3 matching Python wrap-around;
--    MOD(ABS(charger_id), 4) also stays 0..3 if wrap-around continuity is not needed).

-- 2. Why ROUND(CAST(energy_kwh AS NUMERIC) * 1.15::DOUBLE PRECISION, 2) Crashes:
--    Multiplying NUMERIC by DOUBLE PRECISION promotes the result to DOUBLE PRECISION.
--    PostgreSQL only defines 2-arg ROUND(numeric, integer) and 1-arg ROUND(double precision);
--    because no ROUND(double precision, integer) overload exists, the query crashes.
--    Fix: keep both operands NUMERIC or cast the full product with CAST(... AS NUMERIC)
--    before passing it to ROUND(..., 2).

-- 3. NULL Clamping on session_id = 1007 (PostgreSQL vs. MySQL / Oracle):
--    Both override_fee_usd and base_fee_usd are NULL, so raw_effective_fee is NULL.
--    PostgreSQL GREATEST/LEAST ignore NULL unless all arguments are NULL, so blindly running
--    GREATEST(0.00, LEAST(25.00, NULL)) evaluates LEAST -> 25.00, then GREATEST -> 25.00
--    (silently billing $25.00). Guarding with CASE WHEN raw_effective_fee IS NULL THEN NULL
--    prevents this. In MySQL and Oracle, GREATEST/LEAST propagate NULL automatically
--    (any NULL input returns NULL).

-- 4. Filtering variance_tier in Outer WHERE (CTE) vs. Same-Query WHERE:
--    Logical SQL execution runs FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY,
--    so a SELECT alias does not exist yet when the same query's WHERE runs.
--    Defining variance_tier inside a CTE executes the CTE's SELECT first, making
--    variance_tier an existing column when the outer query reads it in FROM,
--    which allows the outer WHERE clause to filter on it.

