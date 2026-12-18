-- =====================================================================
--  03_views_triggers_procedures.sql
--  Adds 3 views, 3 triggers and 2 stored procedures to library_db.
--  Run this file AFTER 02_sample_data.sql.
-- =====================================================================

USE library_db;

-- ---------------------------------------------------------------------
-- Views
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS v_available_books;
DROP VIEW IF EXISTS v_member_loans;
DROP VIEW IF EXISTS v_most_borrowed;

CREATE VIEW v_available_books AS
SELECT
    b.book_id,
    b.title,
    (SELECT GROUP_CONCAT(CONCAT(a.first_name, ' ', a.last_name)
                        ORDER BY a.last_name, a.first_name SEPARATOR ', ')
       FROM authors_books ab
       JOIN authors a ON a.author_id = ab.author_id
      WHERE ab.book_id = b.book_id) AS authors,
    c.name AS category,
    p.name AS publisher,
    b.publication_year,
    b.total_copies,
    (SELECT COUNT(*)
       FROM book_copies bc
      WHERE bc.book_id = b.book_id
        AND bc.status = 'available') AS available_copies
FROM books b
JOIN categories c ON c.category_id = b.category_id
LEFT JOIN publishers p ON p.publisher_id = b.publisher_id;

CREATE VIEW v_member_loans AS
SELECT
    l.loan_id,
    m.member_id,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.email,
    b.title AS book_title,
    bc.copy_code,
    l.loan_date,
    l.due_date,
    l.return_date,
    l.status,
    l.fine_amount,
    GREATEST(DATEDIFF(CURDATE(), l.due_date), 0) AS days_overdue
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN book_copies bc ON bc.copy_id = l.copy_id
JOIN books b ON b.book_id = bc.book_id;

CREATE VIEW v_most_borrowed AS
SELECT
    b.book_id,
    b.title,
    COUNT(l.loan_id) AS loan_count,
    (SELECT COUNT(*)
       FROM book_copies bc2
      WHERE bc2.book_id = b.book_id
        AND bc2.status = 'available') AS available_copies
FROM books b
JOIN book_copies bc ON bc.book_id = b.book_id
JOIN loans l ON l.copy_id = bc.copy_id
GROUP BY b.book_id, b.title;

-- ---------------------------------------------------------------------
-- Triggers
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_loan_copy_status;
DROP TRIGGER IF EXISTS trg_loan_return_copy;
DROP TRIGGER IF EXISTS trg_reservation_ready_check;

DELIMITER //

-- 1. A new loan immediately changes the copy status to on_loan.
CREATE TRIGGER trg_loan_copy_status
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    UPDATE book_copies
       SET status = 'on_loan'
     WHERE copy_id = NEW.copy_id;
END //

-- 2. When a loan is returned, the copy becomes available again.
CREATE TRIGGER trg_loan_return_copy
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NOT NULL AND OLD.return_date IS NULL THEN
        UPDATE book_copies
           SET status = 'available'
         WHERE copy_id = NEW.copy_id;
    END IF;
END //

-- 3. A reservation can only be marked ready when an available copy exists,
--    and a ready reservation gets a 3-day pickup deadline.
CREATE TRIGGER trg_reservation_ready_check
BEFORE UPDATE ON reservations
FOR EACH ROW
BEGIN
    IF NEW.status = 'ready' THEN
        IF (SELECT COUNT(*)
              FROM book_copies
             WHERE book_id = NEW.book_id
               AND status = 'available') = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Cannot mark reservation ready: no available copy';
        END IF;

        IF NEW.expiry_date IS NULL THEN
            SET NEW.expiry_date = DATE_ADD(CURDATE(), INTERVAL 3 DAY);
        END IF;
    END IF;
END //

DELIMITER ;

-- ---------------------------------------------------------------------
-- Stored procedures
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_issue_book;
DROP PROCEDURE IF EXISTS sp_return_book;

DELIMITER //

-- Issue a copy to a member after checking membership, availability and
-- the 5-active-loan limit.  The copy status is changed by trg_loan_copy_status.
CREATE PROCEDURE sp_issue_book(
    IN p_member_id INT,
    IN p_copy_id   INT,
    IN p_days      INT
)
BEGIN
    DECLARE v_member_status VARCHAR(20);
    DECLARE v_copy_status   VARCHAR(20);
    DECLARE v_active        INT;
    DECLARE v_loan_id       INT;

    IF p_days IS NULL OR p_days <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Loan period must be a positive number of days';
    END IF;

    SELECT status INTO v_member_status
      FROM members
     WHERE member_id = p_member_id;

    IF v_member_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member not found';
    END IF;

    IF v_member_status <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member is not active';
    END IF;

    SELECT status INTO v_copy_status
      FROM book_copies
     WHERE copy_id = p_copy_id;

    IF v_copy_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy not found';
    END IF;

    IF v_copy_status <> 'available' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy is not available';
    END IF;

    SELECT COUNT(*) INTO v_active
      FROM loans
     WHERE member_id = p_member_id
       AND status IN ('borrowed','overdue');

    IF v_active >= 5 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member has reached the maximum of 5 active loans';
    END IF;

    INSERT INTO loans (copy_id, member_id, loan_date, due_date, status)
    VALUES (p_copy_id, p_member_id, CURDATE(),
            DATE_ADD(CURDATE(), INTERVAL p_days DAY), 'borrowed');

    SET v_loan_id = LAST_INSERT_ID();

    SELECT v_loan_id AS loan_id,
           p_copy_id AS copy_id,
           p_member_id AS member_id,
           p_days AS loan_days;
END //

-- Return a loan, compute the late fee (0.50 per day), close the loan and
-- let trg_loan_return_copy make the copy available again.
CREATE PROCEDURE sp_return_book(IN p_loan_id INT)
BEGIN
    DECLARE v_copy_id      INT;
    DECLARE v_due_date     DATE;
    DECLARE v_days_overdue INT;
    DECLARE v_fine         DECIMAL(6,2);

    SELECT copy_id, due_date
      INTO v_copy_id, v_due_date
      FROM loans
     WHERE loan_id = p_loan_id
       AND status IN ('borrowed','overdue');

    IF v_copy_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found or already returned';
    END IF;

    SET v_days_overdue = GREATEST(DATEDIFF(CURDATE(), v_due_date), 0);
    SET v_fine = v_days_overdue * 0.50;

    UPDATE loans
       SET return_date = CURDATE(),
           status = 'returned',
           fine_amount = v_fine
     WHERE loan_id = p_loan_id;

    SELECT v_fine AS fine_amount, v_copy_id AS copy_id;
END //

DELIMITER ;

-- ---------------------------------------------------------------------
-- Checks
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS table_count
  FROM information_schema.tables
 WHERE table_schema = 'library_db' AND table_type = 'BASE TABLE';

SELECT COUNT(*) AS view_count
  FROM information_schema.views
 WHERE table_schema = 'library_db';

SELECT COUNT(*) AS trigger_count
  FROM information_schema.triggers
 WHERE trigger_schema = 'library_db';

SELECT COUNT(*) AS procedure_count
  FROM information_schema.routines
 WHERE routine_schema = 'library_db' AND routine_type = 'PROCEDURE';
