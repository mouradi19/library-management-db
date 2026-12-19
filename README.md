# Library Management System — Course Project

Relational database design, SQL implementation, trigger/procedure logic, demonstration queries
and a performance benchmark for a small library management system.

**Team:** MOURAD LILI (202453080020) and HAMSATE MOHAMED AMINE (202453080006)
**School:** School of Computer Science, Nanjing University of Information Science & Technology
**Submission date:** 20 December 2026
**Report:** `report/Course_Report_Library_Management_System.docx` (and `.pdf`)
**Database dump:** `library_db_dump.sql` (MySQL 8.0.44, verified by restore)

## What is in this repository

```
library-management-system/
├── sql/
│   ├── 01_schema.sql                         # database + 10 base tables
│   ├── 02_sample_data.sql                    # 22 books, 32 copies, 15 members, 60 loans, 12 reservations
│   ├── 03_views_triggers_procedures.sql      # 3 views, 3 triggers, 2 procedures
│   └── 04_queries.sql                        # Q1-Q9 + commented integrity tests
├── performance/
│   ├── run_performance_test.py               # builds library_perf and runs the benchmark
│   ├── make_figures.py                       # creates the two report figures
│   └── results.json                          # measured benchmark results
├── report/
│   ├── Course_Report_Library_Management_System.docx
│   └── Course_Report_Library_Management_System.pdf
├── docs/
│   ├── er_diagram.png                        # Figure 1
│   └── figure2_performance.png               # Figure 2
├── library_db_dump.sql                       # complete MySQL dump (schema + data + objects)
└── README.md
```

## Requirements

- MySQL 8.0 or later (MariaDB 10.11 is compatible with the core DDL; the report uses MySQL 8.0.44)
- MySQL client / Workbench for running the SQL scripts
- Python 3.9+ with `pymysql` for the benchmark
- Python 3.9+ with `python-docx`, `matplotlib` and `pymysql` to rebuild the report/figures

The local test instance used for this project runs on port **3307** with an unprivileged data
directory and the `root` account with no password. A normal MySQL Workbench installation uses
port 3306 and a password set during setup. Adjust the connection settings if yours differ.

## Quick start

1. Start MySQL and make sure the server is reachable.
2. Run the four scripts **in this order** (MySQL Workbench: File → Open SQL Script, then the
   lightning-bolt button; or use the `mysql` client):

   ```bash
   mysql -u root -p < sql/01_schema.sql
   mysql -u root -p < sql/02_sample_data.sql
   mysql -u root -p < sql/03_views_triggers_procedures.sql
   mysql -u root -p < sql/04_queries.sql
   ```

3. Check the objects:

   ```sql
   USE library_db;
   SHOW TABLES;                     -- 10 base tables
   SELECT COUNT(*) FROM information_schema.views
     WHERE table_schema = 'library_db';        -- 3 views
   SELECT COUNT(*) FROM information_schema.triggers
     WHERE trigger_schema = 'library_db';      -- 3 triggers
   SELECT COUNT(*) FROM information_schema.routines
     WHERE routine_schema = 'library_db'
       AND routine_type = 'PROCEDURE';         -- 2 procedures
   ```

4. Run the queries in `sql/04_queries.sql`. The integrity tests at the bottom are commented out;
   uncomment one block at a time to see the expected error.

5. (Optional) Re-run the benchmark:

   ```bash
   python -m pip install pymysql
   python performance/run_performance_test.py
   python performance/make_figures.py
   ```

   The test creates `library_perf` (800 books, 2,400 copies, 500 members, 40,000 loans, 2,000
   reservations), times Q1–Q9, and temporarily drops the index on `loans(copy_id)` — and the
   foreign key that index supports — to measure Q4 without it. It then restores the index and
   foreign key. Results are written to `performance/results.json`.

6. Rebuild the report:

   ```bash
   python report/build_report.py
   ```

   The report reads `performance/results.json`, so it uses the measured numbers.

## Measured results (MySQL 8.0.44)

| Query | With index (ms) | Without index (ms) |
|---|---|---|
| Q1 catalogue | 29.76 | — |
| Q2 current loans | 16.13 | — |
| Q3 never-borrowed titles | 7.81 | — |
| Q4 top ten borrowed | 23.74 | 51,464.91 |
| Q5 overdue loans/fines | 22.43 | — |
| Q6 ready reservations | 7.36 | — |
| Q7 members with >2 loans | 54.01 | — |
| Q8 publisher summary | 2.34 | — |
| Q9 category summary | 24.29 | — |

Q4 is about **2,168× slower** without the index on `loans(copy_id)`. The full machine-readable
results are in `performance/results.json`.

Timings vary from run to run on the same machine (a repeat run gave 23.37 ms for Q4 with the
index and 64,784.97 ms without it, a speedup of about 2,772×). The table, the figures and the
report all use the numbers from the run stored in `performance/results.json`.

## Submission checklist

- [x] Repository created and pushed: <https://github.com/mouradi19/library-management-db> (public).
- [x] Partner `moaminne` invited as a collaborator with write access.
- [x] GitHub URL is included in the report (cover table and Sections 3 and 5) and in this README.
- [x] Report rebuilt with the 20 December 2026 submission date; `.docx` and `.pdf` are current.
- [x] Database dump restored into a clean MySQL 8.0.44 instance and the SQL scripts re-run.
- [x] Partner `moaminne` is a collaborator on the repository (write access, invitation accepted).
- [ ] Email the `.docx` to `202512491206@nuist.edu.cn` with names, student IDs, class and the
      GitHub link in the body; keep the sent copy (draft: `report/SUBMISSION_EMAIL.md`).
- [ ] Print the report, staple it, and hand it to the class monitor for Room 509, Building 3,
      Meteor Valley (deadline: next Wednesday, 23 December 2026).

## Notes

- `library_db_dump.sql` was produced with `mysqldump --routines --triggers --events` and was
  verified by dropping `library_db` and re-importing the dump: 10 tables, 3 views, 3 triggers,
  2 procedures, 22 books, 32 copies, 60 loans and 12 reservations.
- The benchmark uses a separate `library_perf` schema so the sample `library_db` is not changed.
- The repository is public at `https://github.com/mouradi19/library-management-db`, and the
  report uses that URL.
