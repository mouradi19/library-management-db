-- =====================================================================
--  04_queries.sql - demonstration queries Q1-Q9 and integrity tests
--  Read-only queries.  The integrity tests are commented out; uncomment
--  ONE line at a time and re-run the file to see the expected error.
-- =====================================================================

USE library_db;

-- ---------------------------------------------------------------------
-- Q1  Full book catalogue with authors, category, publisher and copies
-- ---------------------------------------------------------------------
SELECT book_id, title, authors, category, publisher, publication_year,
       total_copies, available_copies
FROM v_available_books
ORDER BY title;

-- ---------------------------------------------------------------------
-- Q2  Current loans (borrowed or overdue) with member and book details
-- ---------------------------------------------------------------------
SELECT loan_id, member_name, book_title, copy_code, loan_date, due_date,
       days_overdue, status, fine_amount
FROM v_member_loans
WHERE status IN ('borrowed','overdue')
ORDER BY due_date;

-- ---------------------------------------------------------------------
-- Q3  Books that have never been borrowed
-- ---------------------------------------------------------------------
SELECT b.book_id, b.title, c.name AS category
FROM books b
JOIN categories c ON c.category_id = b.category_id
WHERE NOT EXISTS (
    SELECT 1
    FROM book_copies bc
    JOIN loans l ON l.copy_id = bc.copy_id
    WHERE bc.book_id = b.book_id
)
ORDER BY b.title;

-- ---------------------------------------------------------------------
-- Q4  Top 10 most borrowed titles (aggregation-heavy query)
--     The correlated subquery is evaluated per book; its speed depends on
--     the index on loans(copy_id).  This is the query studied in Section 4.
-- ---------------------------------------------------------------------
SELECT b.book_id,
       b.title,
       (SELECT COUNT(*)
          FROM book_copies bc
          JOIN loans l ON l.copy_id = bc.copy_id
         WHERE bc.book_id = b.book_id) AS loan_count
FROM books b
ORDER BY loan_count DESC, b.title
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q5  Overdue loans with the estimated late fee
-- ---------------------------------------------------------------------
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
ORDER BY days_overdue DESC;

-- ---------------------------------------------------------------------
-- Q6  Reservations that are ready for pickup (not expired)
-- ---------------------------------------------------------------------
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
ORDER BY r.expiry_date;

-- ---------------------------------------------------------------------
-- Q7  Members with more than two loans of their own
-- ---------------------------------------------------------------------
SELECT m.member_id,
       CONCAT(m.first_name, ' ', m.last_name) AS member_name,
       COUNT(l.loan_id) AS loan_count
FROM members m
JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.first_name, m.last_name
HAVING COUNT(l.loan_id) > 2
ORDER BY loan_count DESC, member_name;

-- ---------------------------------------------------------------------
-- Q8  Publishers and the number of titles / copies they supplied
-- ---------------------------------------------------------------------
SELECT p.publisher_id,
       p.name AS publisher,
       COUNT(b.book_id) AS book_count,
       COALESCE(SUM(b.total_copies), 0) AS total_copies
FROM publishers p
LEFT JOIN books b ON b.publisher_id = p.publisher_id
GROUP BY p.publisher_id, p.name
ORDER BY book_count DESC, p.name;

-- ---------------------------------------------------------------------
-- Q9  Category summary: titles, copies, available copies and loans
-- ---------------------------------------------------------------------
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
ORDER BY c.category_id;

-- =====================================================================
-- INTEGRITY TESTS
-- Each block should produce an error when uncommented.  Uncomment one
-- block at a time, run the script, then comment it out again.
-- =====================================================================

-- TEST 1 - duplicate ISBN must fail with error 1062 (duplicate entry)
-- INSERT INTO books (isbn, title, publication_year, category_id, publisher_id, total_copies)
-- VALUES ('9780000001001', 'Duplicate ISBN Test', 2026, 1, 1, 1);

-- TEST 2 - negative total_copies must fail with error 3819 (check constraint)
-- INSERT INTO books (isbn, title, publication_year, category_id, publisher_id, total_copies)
-- VALUES ('9780000009997', 'Invalid Copies Test', 2026, 1, 1, -1);

-- TEST 3 - due date before loan date must fail with error 3819
-- INSERT INTO loans (copy_id, member_id, loan_date, due_date, status)
-- VALUES (2, 2, '2026-12-20', '2026-12-10', 'borrowed');

-- TEST 4 - issuing a copy that is already on loan must fail through sp_issue_book
-- CALL sp_issue_book(1, 1, 14);

-- TEST 5 - returning an already returned loan must fail through sp_return_book
-- CALL sp_return_book(21);

-- TEST 6 - marking a reservation ready without an available copy must fail
-- through trg_reservation_ready_check (book 8 has both copies on loan)
-- UPDATE reservations SET status = 'ready' WHERE reservation_id = 11;
