-- =====================================================================
--  Library Management System - 01_schema.sql
--  Database: library_db
--  MySQL 8.0 (compatible with MariaDB 10.11 for the core DDL)
--  Creates the 10 relational tables of the library management system.
-- =====================================================================

DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE library_db;

-- ---------------------------------------------------------------------
-- 1. categories: the classification used by the library
-- ---------------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(60)  NOT NULL,
    description   VARCHAR(255) NULL,
    CONSTRAINT uq_categories_name UNIQUE (name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. publishers: publishing houses
-- ---------------------------------------------------------------------
CREATE TABLE publishers (
    publisher_id  INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(120) NOT NULL,
    address       VARCHAR(255) NULL,
    phone         VARCHAR(30)  NULL,
    email         VARCHAR(120) NULL,
    CONSTRAINT uq_publishers_email UNIQUE (email)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. authors: people who wrote (or compiled) a book
-- ---------------------------------------------------------------------
CREATE TABLE authors (
    author_id     INT AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(60)  NOT NULL,
    last_name     VARCHAR(60)  NOT NULL,
    bio           VARCHAR(500) NULL,
    nationality   VARCHAR(60)  NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. books: the bibliographic entity (one row per title, not per copy)
--    Keeping books separate from book_copies is what allows one title
--    to have several physical copies and several authors.
-- ---------------------------------------------------------------------
CREATE TABLE books (
    book_id           INT AUTO_INCREMENT PRIMARY KEY,
    isbn              VARCHAR(20)  NOT NULL,
    title             VARCHAR(200) NOT NULL,
    publication_year  SMALLINT     NULL,
    category_id       INT          NOT NULL,
    publisher_id      INT          NULL,
    language          VARCHAR(30)  NOT NULL DEFAULT 'English',
    total_copies      INT          NOT NULL DEFAULT 1,
    CONSTRAINT uq_books_isbn UNIQUE (isbn),
    CONSTRAINT chk_books_copies CHECK (total_copies >= 0),
    CONSTRAINT chk_books_year
        CHECK (publication_year IS NULL OR publication_year BETWEEN 1450 AND 2100),
    CONSTRAINT fk_books_category
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_books_publisher
        FOREIGN KEY (publisher_id) REFERENCES publishers (publisher_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. book_copies: one row per physical copy (the item that can be borrowed)
-- ---------------------------------------------------------------------
CREATE TABLE book_copies (
    copy_id          INT AUTO_INCREMENT PRIMARY KEY,
    book_id          INT          NOT NULL,
    copy_code        VARCHAR(30)  NOT NULL,
    acquisition_date DATE         NULL,
    `condition`      ENUM('Excellent','Good','Fair','Poor') NOT NULL DEFAULT 'Good',
    status           ENUM('available','on_loan','reserved','lost') NOT NULL DEFAULT 'available',
    CONSTRAINT uq_book_copies_code UNIQUE (copy_code),
    CONSTRAINT fk_book_copies_book
        FOREIGN KEY (book_id) REFERENCES books (book_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. authors_books: many-to-many resolution between authors and books
-- ---------------------------------------------------------------------
CREATE TABLE authors_books (
    author_id  INT NOT NULL,
    book_id    INT NOT NULL,
    PRIMARY KEY (author_id, book_id),
    CONSTRAINT fk_authors_books_author
        FOREIGN KEY (author_id) REFERENCES authors (author_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_authors_books_book
        FOREIGN KEY (book_id) REFERENCES books (book_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. members: registered borrowers
-- ---------------------------------------------------------------------
CREATE TABLE members (
    member_id        INT AUTO_INCREMENT PRIMARY KEY,
    first_name       VARCHAR(60)  NOT NULL,
    last_name        VARCHAR(60)  NOT NULL,
    email            VARCHAR(120) NOT NULL,
    phone            VARCHAR(30)  NULL,
    address          VARCHAR(255) NULL,
    join_date        DATE         NOT NULL,
    membership_type  ENUM('student','faculty','public') NOT NULL DEFAULT 'student',
    status           ENUM('active','suspended','expired') NOT NULL DEFAULT 'active',
    CONSTRAINT uq_members_email UNIQUE (email)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. loans: the transaction between a member and one copy
-- ---------------------------------------------------------------------
CREATE TABLE loans (
    loan_id      INT AUTO_INCREMENT PRIMARY KEY,
    copy_id      INT          NOT NULL,
    member_id    INT          NOT NULL,
    loan_date    DATE         NOT NULL,
    due_date     DATE         NOT NULL,
    return_date  DATE         NULL,
    status       ENUM('borrowed','returned','overdue') NOT NULL DEFAULT 'borrowed',
    fine_amount  DECIMAL(6,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_loans_dates CHECK (due_date >= loan_date),
    CONSTRAINT chk_loans_return
        CHECK (return_date IS NULL OR return_date >= loan_date),
    CONSTRAINT chk_loans_fine CHECK (fine_amount >= 0),
    CONSTRAINT fk_loans_copy
        FOREIGN KEY (copy_id) REFERENCES book_copies (copy_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loans_member
        FOREIGN KEY (member_id) REFERENCES members (member_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    KEY idx_loans_member (member_id),
    KEY idx_loans_copy (copy_id),
    KEY idx_loans_due (due_date)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 9. reservations: holds placed by members on a title
-- ---------------------------------------------------------------------
CREATE TABLE reservations (
    reservation_id   INT AUTO_INCREMENT PRIMARY KEY,
    member_id        INT          NOT NULL,
    book_id          INT          NOT NULL,
    reservation_date DATE         NOT NULL,
    expiry_date      DATE         NULL,
    status           ENUM('waiting','ready','fulfilled','cancelled','expired')
                     NOT NULL DEFAULT 'waiting',
    CONSTRAINT fk_reservations_member
        FOREIGN KEY (member_id) REFERENCES members (member_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_reservations_book
        FOREIGN KEY (book_id) REFERENCES books (book_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    KEY idx_reservations_book_status (book_id, status),
    KEY idx_reservations_member (member_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 10. librarians: library staff who can issue and return books
-- ---------------------------------------------------------------------
CREATE TABLE librarians (
    librarian_id  INT AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(60) NOT NULL,
    last_name     VARCHAR(60) NOT NULL,
    email         VARCHAR(120) NOT NULL,
    role          VARCHAR(40) NOT NULL DEFAULT 'librarian',
    shift         VARCHAR(20) NULL,
    CONSTRAINT uq_librarians_email UNIQUE (email)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Helpful indexes for the demonstration queries
-- ---------------------------------------------------------------------
CREATE INDEX idx_books_title ON books (title);
CREATE INDEX idx_copies_status ON book_copies (status, book_id);

SHOW TABLES;
