#!/usr/bin/env python3
"""Cross-check for project 2: recompute the headline findings from
tickets.csv with the Python standard library only, so the Excel
formulas and the SQL queries can be checked against an independent tool.

Run:  python3 verify.py
"""
import csv
from collections import Counter, defaultdict
from datetime import date

with open("tickets.csv", newline="") as f:
    rows = list(csv.DictReader(f))

print(f"Total tickets: {len(rows)}")
dates = [r["created_date"] for r in rows]
print(f"Date range: {min(dates)} to {max(dates)}")
avg = sum(float(r["resolution_hours"]) for r in rows) / len(rows)
print(f"Average resolution time: {avg:.1f} hours")

for field in ("category", "priority", "channel"):
    print(f"\nBy {field}:")
    counts = Counter(r[field] for r in rows)
    for key, n in counts.most_common():
        sub = [float(r["resolution_hours"]) for r in rows if r[field] == key]
        within = sum(1 for r in rows if r[field] == key and float(r["resolution_hours"]) <= 24)
        print(f"  {key:<16} {n:>3} tickets ({100*n/len(rows):.1f}%)  "
              f"avg {sum(sub)/len(sub):.1f}h  within 24h: {within}/{n}")

weekday = Counter()
for r in rows:
    y, m, d = (int(x) for x in r["created_date"].split("-"))
    weekday[date(y, m, d).strftime("%A")] += 1
print("\nBy weekday:")
for day in ("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"):
    print(f"  {day:<10} {weekday[day]} tickets")

within = sum(1 for r in rows if float(r["resolution_hours"]) <= 24)
print(f"\nResolved within 24 hours: {within} of {len(rows)} ({100*within/len(rows):.1f}%)")
