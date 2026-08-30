
# Manufacturing Downtime & Production Analytics — SQL Project

End-to-end SQL analytics project for a simulated manufacturing plant (XYZ Precision Manufacturing), covering 10 machines across 3 production lines and 2 plants (Pune & Nagpur). Built in MySQL, joining production and maintenance data to calculate industry-standard manufacturing KPIs (OEE, MTTR, MTBF).

## 📁 Project Structure

| File | Description |
|---|---|
| `Manufacturing_Downtime___Production_Analytics.sql` | Full schema, data cleaning, 25+ queries, 2 KPI views, 2 stored procedures |
| `OEE_addition_query.sql` | Added Performance & OEE view (identified as missing from the original KPI requirements) |
| `production_log.csv` | Shift-level production data (1,390 rows) |
| `machine_downtime.csv` | Downtime event log (964 rows) |
| `Problem_Statement_Manufacturing_Downtime_Analytics.docx` | Original business problem statement |
| `Manufacturing_Insight_Report.docx` | Business insight report with key findings and recommendations |

## 🗂 Data Model

Two datasets joined on a composite key (`machine_id`, `date`, `shift`):
- **production_log** — one row per machine, per shift, per day (planned vs. actual output)
- **machine_downtime** — one row per downtime event (a shift may have zero, one, or multiple events)

A LEFT JOIN from `production_log` to `machine_downtime` is required so that shifts with no downtime are correctly treated as zero, not excluded.

## 🛠 Skills Demonstrated

- **Data cleaning & validation:** NULL checks, duplicate detection, referential consistency checks
- **Joins:** INNER JOIN and LEFT JOIN on a composite key
- **Aggregation:** GROUP BY, HAVING, multi-level rollups
- **Subqueries & CTEs:** correlated subqueries, multi-step CTEs
- **Window functions:** RANK, running totals, LAG for shift-over-shift comparison
- **Views:** reusable KPI views (`vw_daily_machine_kpi`, `vw_machine_summary_kpi`, `vw_machine_oee`)
- **Stored procedures:** parameterized weekly downtime and machine performance reports

## 📊 Key KPIs Calculated

| KPI | Formula | Result |
|---|---|---|
| Availability | Run Time ÷ Planned Production Time | 94.47% |
| Performance* | Produced Units ÷ Planned Units | 87.92% |
| Quality | (Produced − Rejected) ÷ Produced | 97.10% |
| OEE | Availability × Performance × Quality | 80.65% |
| Downtime % | Downtime Minutes ÷ Total Time | 5.53% |
| MTTR | Downtime Minutes ÷ Downtime Events | 36.7 min |
| MTBF | Run Time ÷ Downtime Events | 626.8 min |

*Performance is approximated as produced/planned units since the source data has no ideal cycle time — noted explicitly in `OEE_addition_query.sql`.

## 📈 Key Insights

- No single downtime reason dominates — all 10 categories fall between 7–12% of total downtime minutes, pointing to a process-discipline issue rather than one mechanical fix.
- Critical-severity events cause 40% of all downtime minutes from just 12% of events — disproportionately costly per incident.
- M003 (Injection Molder 01) and M006 (Welding Robot 01) have the fleet's lowest OEE and highest total downtime — top candidates for a maintenance review.
- 38% of all downtime tickets (Pending + In Progress) are still unresolved, inflating MTTR.

Full analysis in `Manufacturing_Insight_Report.docx`.

## ▶️ How to Run

1. Run `Manufacturing_Downtime___Production_Analytics.sql` in MySQL Workbench to create the schema, load and clean the data, and run the core queries, views, and stored procedures.
2. Run `OEE_addition_query.sql` to add the Performance/OEE view.
3. Call the stored procedures with a date range, e.g. `CALL sp_weekly_downtime_report('2025-07-01', '2025-07-07');`

---
**Author:** Aniket Kalushe

