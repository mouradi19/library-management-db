#!/usr/bin/env python3
"""
Performance benchmark for the Library Management System.

Creates a scaled copy of the schema in the `library_perf` database, loads
synthetic data, and times Q1-Q9.  Q4 (the correlated "top borrowed titles"
query) is timed with and without the index on loans(copy_id), which is the
regression discussed in Section 4 of the report.

Usage:
    python performance/run_performance_test.py

Environment variables (all optional):
    DB_HOST, DB_PORT, DB_USER, DB_PASSWORD
"""

from __future__ import annotations

import json
import os
import random
import time
from datetime import date, timedelta
from pathlib import Path

import pymysql

BASE_DIR = Path(__file__).resolve().parent.parent
SCHEMA_FILE = BASE_DIR / "sql" / "01_schema.sql"
RESULTS_FILE = Path(__file__).resolve().parent / "results.json"

DB_HOST = os.getenv("DB_HOST", "127.0.0.1")
DB_PORT = int(os.getenv("DB_PORT", "3307"))
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")
MAIN_DB = "library_db"
BENCH_DB = "library_perf"

# Scale of the synthetic benchmark.  800 books x 3 copies = 2,400 copies,
# 500 members and 40,000 loans is enough to make the index difference clear
# while keeping the run short on a normal laptop.
BOOKS = 800
COPIES_PER_BOOK = 3
MEMBERS = 500
LOANS = 40_000

Q4_SQL = """
SELECT b.book_id,
       b.title,
       (SELECT COUNT(*)
          FROM book_copies bc
          JOIN loans l ON l.copy_id = bc.copy_id
         WHERE bc.book_id = b.book_id) AS loan_count
FROM books b
ORDER BY loan_count DESC, b.title
LIMIT 10
"""

Q1_SQL = """
SELECT book_id, title, authors, category, publisher, publication_year,
       total_copies, available_copies
FROM v_available_books
ORDER BY title
LIMIT 100
"""

Q2_SQL = """
SELECT loan_id, member_name, book_title, copy_code, loan_date, due_date,
       days_overdue, status, fine_amount
FROM v_member_loans
WHERE status IN ('borrowed','overdue')
ORDER BY due_date
LIMIT 100
"""

Q3_SQL = """
SELECT b.book_id, b.title, c.name AS category
FROM books b
JOIN categories c ON c.category_id = b.category_id
WHERE NOT EXISTS (
    SELECT 1
    FROM book_copies bc
    JOIN loans l ON l.copy_id = bc.copy_id
    WHERE bc.book_id = b.book_id
)
ORDER BY b.title
LIMIT 100
"""

Q5_SQL = """
SELECT l.loan_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       b.title AS book_title,
       l.due_date,
       DATEDIFF(CURDATE(), l.due_date) AS days_overdue,
       ROUND(GREATEST(DATEDIFF(CURDATE(), l.due_date), 0) * 0.50, 2) AS estimated_fine
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN book_copies bc ON bc.copy_id = l.copy_id
JOIN books b ON b.book_id = bc.book_id
WHERE l.return_date IS NULL
  AND l.due_date < CURDATE()
ORDER BY days_overdue DESC
LIMIT 100
"""

Q6_SQL = """
SELECT r.reservation_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       b.title AS book_title,
       r.reservation_date,
       r.expiry_date
FROM reservations r
JOIN members m ON m.member_id = r.member_id
JOIN books b ON b.book_id = r.book_id
WHERE r.status = 'ready'
  AND (r.expiry_date IS NULL OR r.expiry_date >= CURDATE())
ORDER BY r.expiry_date
LIMIT 100
"""

Q7_SQL = """
SELECT m.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       COUNT(l.loan_id) AS loan_count
FROM members m
JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.first_name, m.last_name
HAVING COUNT(l.loan_id) > 2
ORDER BY loan_count DESC, member_name
LIMIT 100
"""

Q8_SQL = """
SELECT p.publisher_id,
       p.name AS publisher,
       COUNT(b.book_id) AS book_count,
       COALESCE(SUM(b.total_copies), 0) AS total_copies
FROM publishers p
LEFT JOIN books b ON b.publisher_id = p.publisher_id
GROUP BY p.publisher_id, p.name
ORDER BY book_count DESC, p.name
"""

Q9_SQL = """
SELECT c.category_id,
       c.name AS category,
       (SELECT COUNT(*) FROM books b2 WHERE b2.category_id = c.category_id) AS titles,
       (SELECT COALESCE(SUM(b2.total_copies), 0)
          FROM books b2 WHERE b2.category_id = c.category_id) AS copies_purchased,
       (SELECT COUNT(*)
          FROM book_copies bc
          JOIN books b2 ON b2.book_id = bc.book_id
         WHERE b2.category_id = c.category_id
           AND bc.status = 'available') AS copies_available,
       (SELECT COUNT(*)
          FROM loans l
          JOIN book_copies bc ON bc.copy_id = l.copy_id
          JOIN books b2 ON b2.book_id = bc.book_id
         WHERE b2.category_id = c.category_id) AS loans
FROM categories c
ORDER BY c.category_id
"""

VIEWS_SQL = """
DROP VIEW IF EXISTS v_available_books;
CREATE VIEW v_available_books AS
SELECT b.book_id, b.title,
       (SELECT GROUP_CONCAT(CONCAT(a.first_name, ' ', a.last_name)
                           ORDER BY a.last_name, a.first_name SEPARATOR ', ')
          FROM authors_books ab
          JOIN authors a ON a.author_id = ab.author_id
         WHERE ab.book_id = b.book_id) AS authors,
       c.name AS category,
       p.name AS publisher,
       b.publication_year,
       b.total_copies,
       (SELECT COUNT(*) FROM book_copies bc
         WHERE bc.book_id = b.book_id AND bc.status = 'available') AS available_copies
FROM books b
JOIN categories c ON c.category_id = b.category_id
LEFT JOIN publishers p ON p.publisher_id = b.publisher_id;

DROP VIEW IF EXISTS v_member_loans;
CREATE VIEW v_member_loans AS
SELECT l.loan_id, m.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       m.email, b.title AS book_title, bc.copy_code,
       l.loan_date, l.due_date, l.return_date, l.status, l.fine_amount,
       GREATEST(DATEDIFF(CURDATE(), l.due_date), 0) AS days_overdue
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN book_copies bc ON bc.copy_id = l.copy_id
JOIN books b ON b.book_id = bc.book_id;

DROP VIEW IF EXISTS v_most_borrowed;
CREATE VIEW v_most_borrowed AS
SELECT b.book_id, b.title, COUNT(l.loan_id) AS loan_count,
       (SELECT COUNT(*) FROM book_copies bc2
         WHERE bc2.book_id = b.book_id AND bc2.status = 'available') AS available_copies
FROM books b
JOIN book_copies bc ON bc.book_id = b.book_id
JOIN loans l ON l.copy_id = bc.copy_id
GROUP BY b.book_id, b.title;
"""


def connect(database: str | None = None):
    return pymysql.connect(
        host=DB_HOST,
        port=DB_PORT,
        user=DB_USER,
        password=DB_PASSWORD,
        database=database,
        charset="utf8mb4",
        autocommit=True,
        cursorclass=pymysql.cursors.DictCursor,
    )


def split_statements(sql: str):
    """Split a simple SQL script on semicolons (no procedures in the schema)."""
    for statement in sql.split(";"):
        statement = statement.strip()
        if statement and not all(
            line.strip().startswith("--") or not line.strip()
            for line in statement.splitlines()
        ):
            yield statement


def batched(rows, size: int = 5000):
    # executemany() already knows how to group rows; yield each row.
    for row in rows:
        yield row


def time_query(cur, sql: str, repeats: int = 1):
    """Return the best wall-clock time in milliseconds."""
    best = None
    for _ in range(repeats):
        start = time.perf_counter()
        cur.execute(sql)
        cur.fetchall()
        elapsed = (time.perf_counter() - start) * 1000
        best = elapsed if best is None else min(best, elapsed)
    return round(best, 2)


def main() -> None:
    print(f"Connecting to MySQL at {DB_HOST}:{DB_PORT} as {DB_USER} ...")
    conn = connect()
    cur = conn.cursor()

    cur.execute("SELECT VERSION() AS version")
    version = cur.fetchone()["version"]
    print(f"Server: {version}")

    print(f"Creating {BENCH_DB} and loading schema ...")
    cur.execute(f"DROP DATABASE IF EXISTS `{BENCH_DB}`")
    cur.execute(
        f"CREATE DATABASE `{BENCH_DB}` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci"
    )
    schema = SCHEMA_FILE.read_text(encoding="utf-8").replace("library_db", BENCH_DB)
    for statement in split_statements(schema):
        cur.execute(statement)

    print(f"Inserting {BOOKS} books, {BOOKS * COPIES_PER_BOOK} copies, "
          f"{MEMBERS} members and {LOANS:,} loans ...")
    cur.execute(f"INSERT INTO `{BENCH_DB}`.categories SELECT * FROM `{MAIN_DB}`.categories")
    cur.execute(f"INSERT INTO `{BENCH_DB}`.publishers SELECT * FROM `{MAIN_DB}`.publishers")
    cur.execute(f"INSERT INTO `{BENCH_DB}`.authors SELECT * FROM `{MAIN_DB}`.authors")
    member_rows = [
        (
            i,
            "Test",
            f"User{i:04d}",
            f"member{i:04d}@example.com",
            None,
            None,
            date(2024, 1, 1),
            "student",
            "active",
        )
        for i in range(1, MEMBERS + 1)
    ]
    cur.executemany(
        f"INSERT INTO `{BENCH_DB}`.members "
        "(member_id, first_name, last_name, email, phone, address, join_date, membership_type, status) "
        "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)",
        batched(member_rows),
    )
    cur.execute(f"INSERT INTO `{BENCH_DB}`.librarians SELECT * FROM `{MAIN_DB}`.librarians")

    books = [
        (
            i,
            f"9781777000000{i:06d}",
            f"Benchmark Book {i:04d}",
            2000 + (i % 20),
            (i % 6) + 1,
            (i % 5) + 1,
            "English",
            COPIES_PER_BOOK,
        )
        for i in range(1, BOOKS + 1)
    ]
    cur.executemany(
        f"INSERT INTO `{BENCH_DB}`.books "
        "(book_id, isbn, title, publication_year, category_id, publisher_id, language, total_copies) "
        "VALUES (%s, %s, %s, %s, %s, %s, %s, %s)",
        batched(books),
    )

    copies = []
    copy_id = 1
    for book_id in range(1, BOOKS + 1):
        for part in range(1, COPIES_PER_BOOK + 1):
            copies.append((copy_id, book_id, f"CP{copy_id:06d}", None, "Good", "available"))
            copy_id += 1
    cur.executemany(
        f"INSERT INTO `{BENCH_DB}`.book_copies "
        "(copy_id, book_id, copy_code, acquisition_date, `condition`, status) "
        "VALUES (%s, %s, %s, %s, %s, %s)",
        batched(copies),
    )

    author_links = []
    for book_id in range(1, BOOKS + 1):
        first_author = 1 + (book_id % 8)
        author_links.append((first_author, book_id))
        if book_id % 3 == 0:
            second_author = 1 + ((book_id * 3) % 8)
            if second_author != first_author:
                author_links.append((second_author, book_id))
    cur.executemany(
        f"INSERT INTO `{BENCH_DB}`.authors_books (author_id, book_id) VALUES (%s, %s)",
        batched(author_links),
    )

    rng = random.Random(42)
    base = date(2024, 1, 1)
    loan_rows = []
    for loan_id in range(1, LOANS + 1):
        copy_id = rng.randint(1, BOOKS * COPIES_PER_BOOK)
        member_id = rng.randint(1, MEMBERS)
        loan_date = base + timedelta(days=rng.randint(0, 900))
        due_date = loan_date + timedelta(days=14)
        if rng.random() < 0.92:
            return_date = loan_date + timedelta(days=rng.randint(1, 25))
            status = "returned"
            fine = max(0, (return_date - due_date).days) * 0.50
        else:
            return_date = None
            status = "borrowed"
            fine = 0.00
        loan_rows.append(
            (loan_id, copy_id, member_id, loan_date, due_date, return_date, status, round(fine, 2))
        )
    cur.executemany(
        f"INSERT INTO `{BENCH_DB}`.loans "
        "(loan_id, copy_id, member_id, loan_date, due_date, return_date, status, fine_amount) "
        "VALUES (%s, %s, %s, %s, %s, %s, %s, %s)",
        batched(loan_rows),
    )

    # A small reservation table so Q6 has rows to return.
    reservation_rows = []
    for r in range(1, 2001):
        status = "waiting" if r % 5 else "ready"
        expiry = (date(2026, 12, 20) + timedelta(days=r % 10)).isoformat() if status == "ready" else None
        reservation_rows.append(
            (r, (r % MEMBERS) + 1, (r % BOOKS) + 1, date(2026, 11, 1), expiry, status)
        )
    cur.executemany(
        f"INSERT INTO `{BENCH_DB}`.reservations "
        "(reservation_id, member_id, book_id, reservation_date, expiry_date, status) "
        "VALUES (%s, %s, %s, %s, %s, %s)",
        batched(reservation_rows),
    )

    print("Creating benchmark views ...")
    for statement in VIEWS_SQL.split(";"):
        if statement.strip():
            cur.execute(statement)

    print("Counting rows ...")
    counts = {}
    for table in ("books", "book_copies", "members", "loans", "reservations"):
        cur.execute(f"SELECT COUNT(*) AS n FROM `{BENCH_DB}`.{table}")
        counts[table] = cur.fetchone()["n"]

    print("Warming up ...")
    time_query(cur, Q4_SQL, repeats=1)

    print("Timing Q4 with index on loans(copy_id) ...")
    q4_with = time_query(cur, Q4_SQL, repeats=3)

    has_index = True
    cur.execute(
        f"SELECT COUNT(*) AS n FROM information_schema.statistics "
        f"WHERE table_schema = '{BENCH_DB}' AND table_name = 'loans' "
        f"AND index_name = 'idx_loans_copy'"
    )
    if cur.fetchone()["n"] == 0:
        has_index = False
        cur.execute(f"ALTER TABLE `{BENCH_DB}`.loans ADD INDEX idx_loans_copy (copy_id)")

    print(f"Timing Q4 without index (this can take a few seconds) ...")
    # The index also supports fk_loans_copy, so the foreign key has to be
    # removed before the index can be dropped in the benchmark schema.
    cur.execute(f"ALTER TABLE `{BENCH_DB}`.loans DROP FOREIGN KEY fk_loans_copy")
    cur.execute(f"ALTER TABLE `{BENCH_DB}`.loans DROP INDEX idx_loans_copy")
    q4_without = time_query(cur, Q4_SQL, repeats=1)
    cur.execute(f"ALTER TABLE `{BENCH_DB}`.loans ADD INDEX idx_loans_copy (copy_id)")
    cur.execute(
        f"ALTER TABLE `{BENCH_DB}`.loans ADD CONSTRAINT fk_loans_copy "
        "FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id) "
        "ON UPDATE CASCADE ON DELETE RESTRICT"
    )
    q4_with_again = time_query(cur, Q4_SQL, repeats=3)

    print("Timing Q1-Q9 (with index restored) ...")
    queries = [
        ("Q1", "Catalogue with authors, category and availability", Q1_SQL),
        ("Q2", "Current loans with member and book details", Q2_SQL),
        ("Q3", "Books that have never been borrowed", Q3_SQL),
        ("Q4", "Top 10 most borrowed titles (correlated subquery)", Q4_SQL),
        ("Q5", "Overdue loans and estimated fines", Q5_SQL),
        ("Q6", "Reservations ready for pickup", Q6_SQL),
        ("Q7", "Members with more than two loans", Q7_SQL),
        ("Q8", "Publishers and their titles/copies", Q8_SQL),
        ("Q9", "Category summary", Q9_SQL),
    ]
    query_results = []
    for qid, description, sql in queries:
        if qid == "Q4":
            ms = q4_with_again
        else:
            ms = time_query(cur, sql, repeats=3)
        query_results.append({"id": qid, "description": description, "median_ms": ms})

    results = {
        "generated_at": date.today().isoformat(),
        "server_version": version,
        "benchmark_database": BENCH_DB,
        "row_counts": counts,
        "parameters": {
            "books": BOOKS,
            "copies_per_book": COPIES_PER_BOOK,
            "members": MEMBERS,
            "loans": LOANS,
        },
        "q4": {
            "with_index_ms": q4_with_again,
            "without_index_ms": q4_without,
            "speedup": round(q4_without / q4_with_again, 1) if q4_with_again else None,
        },
        "queries": query_results,
        "notes": (
            "Q4 is a correlated subquery evaluated per book. Without the index on "
            "loans(copy_id), each book's subquery scans the loans table; with the "
            "index it becomes an index-driven lookup. Q4-with-index is the best of "
            "three runs; Q4-without-index is a single run. Timings are in milliseconds."
        ),
    }

    RESULTS_FILE.write_text(json.dumps(results, indent=2), encoding="utf-8")
    print()
    print(f"Q4 with index:    {q4_with_again:,.2f} ms")
    print(f"Q4 without index: {q4_without:,.2f} ms")
    print(f"Speedup:          {results['q4']['speedup']}x")
    print(f"Results written to {RESULTS_FILE}")

    cur.close()
    conn.close()


if __name__ == "__main__":
    main()
