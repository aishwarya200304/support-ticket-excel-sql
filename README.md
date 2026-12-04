# Support Ticket Analysis (Excel + SQL)

Step 2 of my data project ladder: the same support-ticket analysis as project 1, rebuilt in **Excel** and cross-checked in **SQL** — so the same questions are now answered three ways (Excel formulas, SQL queries, and a Python check script), and all three agree.

> ⚠️ **Honest note about the data:** `tickets.csv` is **sample / practice data that I created for this learning project** (120 fictional tickets, November 2026). It is **not** data from any employer or real ticketing system. The point of the project is to practise and demonstrate the analysis method — the same formulas and queries would be run on real ticket exports.

## Questions I asked

1. How many tickets were there, and what was the overall average resolution time?
2. Which categories create the most tickets?
3. How does volume split by priority, by contact channel (phone / email / portal), and by weekday?
4. What is the average resolution time by priority? (Does triage work — do High-priority tickets get fixed fastest?)
5. What is the average resolution time by category? (Which problems take longest?)
6. What percentage of tickets are resolved within 24 hours, overall and by priority?

## Method

- **`support-ticket-analysis.xlsx`** — the workbook (7 sheets):
  - **Findings** — one-page summary; every number is a live formula linked to the other sheets.
  - **Raw Data** — the 120 tickets as a formatted Excel Table, plus two helper columns (`=WEEKDAY` and `=TEXT(...,"dddd")`).
  - **By Category / By Priority / By Channel / By Weekday** — summary tables built with live `COUNTIF`, `COUNTIFS` and `AVERAGEIF` formulas (no hard-coded totals), with a bar chart for tickets by category, a bar chart for average resolution by priority, and a pie chart for channel share.
  - **Ticket Lookup** — type any ticket ID and `INDEX` + `MATCH` pulls back its category, priority, status, channel, resolution time and date.
- **`analysis.sql`** — the same nine questions answered in SQLite (same queries as project 1).
- **`verify.py`** — a Python script using only the standard library that recomputes the headline findings from the CSV, so the Excel and SQL results are cross-checked by an independent tool. Its output is saved in **`findings.txt`**.
- I ran all three: the workbook was recalculated, the SQL queries were run, and the Python check was run — **the Excel, SQL and Python numbers agree exactly**.

## Key findings (from the verified run)

- **120 tickets** across November 2026; overall average resolution time **17.1 hours**.
- **Top category: POS/Ordering — 38 tickets (31.7%)**, ahead of Network (19), Hardware (18), Password/Access (17), Software (16) and Email/Outlook (12).
- **Triage is working in the data:** average resolution time rises as priority falls — **High 3.4 hours, Medium 13.4 hours, Low 30.8 hours**. 100% of High-priority tickets were resolved within 24 hours.
- **Slowest categories to resolve:** Software (24.7 hours on average) and Hardware (23.9 hours). Fastest: Password/Access (6.4 hours).
- **Phone is still the main channel:** 54 tickets (45.0%), then Email 47 (39.2%) and Portal 19 (15.8%).
- **Weekdays dominate:** Thursday was busiest (31 tickets); only 9 tickets arrived across all weekends combined.
- **76.7% of tickets (92 of 120) were resolved within 24 hours** — but only 52.8% of Low-priority tickets made that mark, which is where a backlog would quietly build.

## Skills demonstrated

- **Advanced Excel** — `COUNTIF` / `COUNTIFS` / `AVERAGEIF`, `INDEX` + `MATCH` lookups, helper columns with `WEEKDAY` / `TEXT`, Excel Tables, charts, formula-linked summary sheets
- **SQL** — `GROUP BY` aggregation, `CASE` expressions, subqueries, percentage calculations, and date functions (`strftime`) in SQLite
- **Python** — reading and analysing CSV data with the standard library only; cross-validating results between tools
- **Data analysis** — turning raw operational data into business questions, findings, and practical next actions
- **Reporting** — documenting method and results so someone else can reproduce them

## Files in this project

| File | What it is |
|---|---|
| `support-ticket-analysis.xlsx` | The workbook: Findings, Raw Data, 4 summary sheets with charts, Ticket Lookup |
| `tickets.csv` | Sample dataset (120 fictional help-desk tickets, Nov 2026) |
| `analysis.sql` | Commented SQLite queries answering the business questions |
| `verify.py` | Python (stdlib-only) script recomputing the headline findings |
| `findings.txt` | Actual output of running `verify.py` |
| `README.md` | This file |

## How to run it yourself

```bash
# Python check (no installs needed — standard library only)
python3 verify.py

# SQL queries (needs the sqlite3 command-line tool)
sqlite3 tickets.db "CREATE TABLE tickets (ticket_id TEXT, created_date TEXT, category TEXT, priority TEXT, status TEXT, channel TEXT, resolution_hours REAL);"
sqlite3 tickets.db ".import --csv --skip 1 tickets.csv tickets"
sqlite3 tickets.db < analysis.sql

# Excel: open support-ticket-analysis.xlsx — all summary numbers are live
# formulas. Change a value on Raw Data and the summaries update.
```
