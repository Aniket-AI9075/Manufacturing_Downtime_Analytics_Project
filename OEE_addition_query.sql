-- =====================================================================
-- ADDITIONAL QUERY (added by Aniket): Performance & OEE per machine
-- The problem statement requires Availability, Performance, Quality,
-- and OEE — but the existing views (vw_daily_machine_kpi,
-- vw_machine_summary_kpi) only calculate Availability, Quality,
-- Downtime %, MTTR and MTBF. Performance and OEE were missing because
-- neither CSV provides an "ideal_cycle_time" column.
--
-- Fix: since no ideal cycle time is available, Performance is
-- approximated as (Produced Units / Planned Units) * 100 — this is a
-- reasonable substitute when cycle-time data isn't captured, and is
-- called out explicitly here as an assumption (interviewers often ask
-- about this exact KPI gap).
-- =====================================================================

CREATE OR REPLACE VIEW vw_machine_oee AS
WITH machine_metrics AS (
    SELECT
        machine_id,
        SUM(run_hours * 60) AS total_run_minutes,
        SUM(planned_units)  AS total_planned,
        SUM(produced_units) AS total_produced,
        SUM(rejected_units) AS total_rejected
    FROM production_log
    GROUP BY machine_id
),
downtime_metrics AS (
    SELECT
        machine_id,
        SUM(downtime_minutes) AS total_downtime_minutes
    FROM machine_downtime
    GROUP BY machine_id
)
SELECT
    m.machine_id,

    -- Availability = Run Time / Planned Production Time
    ROUND(m.total_run_minutes / NULLIF((m.total_run_minutes + COALESCE(d.total_downtime_minutes, 0)), 0) * 100, 2) AS availability_percent,

    -- Performance (proxy) = Produced Units / Planned Units
    -- NOTE: true formula needs Ideal Cycle Time, which isn't in the source data.
    ROUND(m.total_produced / NULLIF(m.total_planned, 0) * 100, 2) AS performance_percent,

    -- Quality = (Produced - Rejected) / Produced
    ROUND((m.total_produced - COALESCE(m.total_rejected, 0)) / NULLIF(m.total_produced, 0) * 100, 2) AS quality_percent,

    -- OEE = Availability x Performance x Quality
    ROUND(
        (m.total_run_minutes / NULLIF((m.total_run_minutes + COALESCE(d.total_downtime_minutes, 0)), 0)) *
        (m.total_produced / NULLIF(m.total_planned, 0)) *
        ((m.total_produced - COALESCE(m.total_rejected, 0)) / NULLIF(m.total_produced, 0)) * 100,
    2) AS oee_percent

FROM machine_metrics m
LEFT JOIN downtime_metrics d ON m.machine_id = d.machine_id
ORDER BY oee_percent ASC;   -- worst OEE first, so it surfaces the machines that need attention

-- Usage:
SELECT * FROM vw_machine_oee;
