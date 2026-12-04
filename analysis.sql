-- ============================================================================
-- Support Ticket Data Analysis — SQL queries
-- Project: Support Ticket Analysis (Excel + SQL) — practice project D2
-- (Same dataset and questions as project D1, answered in Excel and SQL.)
--
-- IMPORTANT: tickets.csv is SAMPLE / PRACTICE data created for learning.
-- It does not come from any real employer or ticketing system.
--
-- Dialect: SQLite (works with the sqlite3 CLI and Python's sqlite3 module).
--
-- How to run (from this folder, using the sqlite3 command-line tool):
--   sqlite3 tickets.db "CREATE TABLE tickets (ticket_id TEXT,
--     created_date TEXT, category TEXT, priority TEXT, status TEXT,
--     channel TEXT, resolution_hours REAL);"
--   sqlite3 tickets.db ".import --csv --skip 1 tickets.csv tickets"
--   sqlite3 tickets.db < analysis.sql
-- or load the CSV into any SQLite tool, then run the queries below.
-- The table is expected to be named "tickets" with columns:
--   ticket_id, created_date, category, priority, status, channel,
--   resolution_hours
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Q0. Overview: how many tickets, over what period, and the overall average
--     resolution time?
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                        AS total_tickets,
    MIN(created_date)                               AS first_ticket,
    MAX(created_date)                               AS last_ticket,
    ROUND(AVG(resolution_hours), 1)                 AS avg_resolution_hours
FROM tickets;


-- ----------------------------------------------------------------------------
-- Q1. Which categories create the most tickets?
--     (Where does support demand come from?)
-- ----------------------------------------------------------------------------
SELECT
    category,
    COUNT(*)                                        AS ticket_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM tickets), 1)
                                                    AS pct_of_total
FROM tickets
GROUP BY category
ORDER BY ticket_count DESC;


-- ----------------------------------------------------------------------------
-- Q2. How does ticket volume split by priority?
-- ----------------------------------------------------------------------------
SELECT
    priority,
    COUNT(*)                                        AS ticket_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM tickets), 1)
                                                    AS pct_of_total
FROM tickets
GROUP BY priority
ORDER BY ticket_count DESC;


-- ----------------------------------------------------------------------------
-- Q3. Which channel do users contact support through most?
-- ----------------------------------------------------------------------------
SELECT
    channel,
    COUNT(*)                                        AS ticket_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM tickets), 1)
                                                    AS pct_of_total
FROM tickets
GROUP BY channel
ORDER BY ticket_count DESC;


-- ----------------------------------------------------------------------------
-- Q4. Average resolution time by priority.
--     (High priority should resolve fastest if triage is working.)
-- ----------------------------------------------------------------------------
SELECT
    priority,
    COUNT(*)                                        AS ticket_count,
    ROUND(AVG(resolution_hours), 1)                 AS avg_resolution_hours,
    ROUND(MIN(resolution_hours), 1)                 AS fastest_hours,
    ROUND(MAX(resolution_hours), 1)                 AS slowest_hours
FROM tickets
GROUP BY priority
ORDER BY avg_resolution_hours;


-- ----------------------------------------------------------------------------
-- Q5. Average resolution time by category.
--     (Which kinds of problems take the longest to fix?)
-- ----------------------------------------------------------------------------
SELECT
    category,
    COUNT(*)                                        AS ticket_count,
    ROUND(AVG(resolution_hours), 1)                 AS avg_resolution_hours
FROM tickets
GROUP BY category
ORDER BY avg_resolution_hours DESC;


-- ----------------------------------------------------------------------------
-- Q6. Which weekdays are busiest?
--     strftime('%w', ...) returns 0 = Sunday ... 6 = Saturday in SQLite.
-- ----------------------------------------------------------------------------
SELECT
    CASE strftime('%w', created_date)
        WHEN '0' THEN 'Sunday'
        WHEN '1' THEN 'Monday'
        WHEN '2' THEN 'Tuesday'
        WHEN '3' THEN 'Wednesday'
        WHEN '4' THEN 'Thursday'
        WHEN '5' THEN 'Friday'
        WHEN '6' THEN 'Saturday'
    END                                             AS weekday,
    COUNT(*)                                        AS ticket_count
FROM tickets
GROUP BY weekday
ORDER BY ticket_count DESC;


-- ----------------------------------------------------------------------------
-- Q7. What percentage of tickets are resolved within 24 hours?
--     (A common first-response / SLA-style measure for a support desk.)
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                        AS total_tickets,
    SUM(CASE WHEN resolution_hours <= 24 THEN 1 ELSE 0 END)
                                                    AS within_24h,
    ROUND(
        SUM(CASE WHEN resolution_hours <= 24 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 1)                      AS pct_within_24h
FROM tickets;


-- ----------------------------------------------------------------------------
-- Q8. The same 24-hour measure, broken down by priority.
-- ----------------------------------------------------------------------------
SELECT
    priority,
    COUNT(*)                                        AS ticket_count,
    ROUND(
        SUM(CASE WHEN resolution_hours <= 24 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 1)                      AS pct_within_24h
FROM tickets
GROUP BY priority
ORDER BY pct_within_24h DESC;
