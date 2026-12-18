-- =====================================================================
-- 02_sample_data.sql - sample data for library_db
-- Loaded before 03_views_triggers_procedures.sql so that the triggers
-- do not fire while the historical rows are being inserted.
-- =====================================================================
USE library_db;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE reservations;
TRUNCATE TABLE loans;
TRUNCATE TABLE librarians;
TRUNCATE TABLE members;
TRUNCATE TABLE authors_books;
TRUNCATE TABLE book_copies;
TRUNCATE TABLE books;
TRUNCATE TABLE authors;
TRUNCATE TABLE publishers;
TRUNCATE TABLE categories;
SET FOREIGN_KEY_CHECKS = 1;

-- Categories
INSERT INTO categories (category_id, name, description) VALUES
(1, 'Computer Science', 'Programming, databases and software systems'),
(2, 'Mathematics', 'Algebra, analysis and probability'),
(3, 'Engineering', 'Computer architecture, networks and systems'),
(4, 'Literature', 'Novels, essays and classic works'),
(5, 'Business', 'Management and accounting'),
(6, 'Natural Science', 'Physics, chemistry and cosmology');

-- Publishers
INSERT INTO publishers (publisher_id, name, address, phone, email) VALUES
(1, 'Praxis Press', 'Beijing, China', '+86-10-5550101', 'info@praxis.example'),
(2, 'Northwind Editions', 'Boston, USA', '+1-617-5550102', 'contact@northwind.example'),
(3, 'Mediterranean Books', 'Athens, Greece', '+30-210-5550103', 'hello@mediterranean.example'),
(4, 'CodeWorks Publishing', 'Toronto, Canada', '+1-416-5550104', 'support@codeworks.example'),
(5, 'Heritage Library Publishers', 'London, UK', '+44-20-5550105', 'info@heritage.example');

-- Authors
INSERT INTO authors (author_id, first_name, last_name, bio, nationality) VALUES
(1, 'Alice', 'Morgan', 'Database researcher and lecturer.', 'British'),
(2, 'Brian', 'Chen', 'Software engineer and technical writer.', 'American'),
(3, 'Carla', 'Diaz', 'Computer architect and reviewer.', 'Mexican'),
(4, 'David', 'Kim', 'Systems analyst and course instructor.', 'Korean'),
(5, 'Emma', 'Novak', 'Software craftsman and author.', 'Czech'),
(6, 'Farid', 'Haddad', 'Compiler and language theorist.', 'Moroccan'),
(7, 'Grace', 'Liu', 'Statistician and data scientist.', 'Chinese'),
(8, 'Hugo', 'Martins', 'Historian of science and literature.', 'Brazilian');

-- Books (total_copies matches the number of rows inserted into book_copies)
INSERT INTO books (book_id, isbn, title, publication_year, category_id, publisher_id, language, total_copies) VALUES
(1, '9780000001001', 'Database Systems', 2019, 1, 2, 'English', 2),
(2, '9780000001018', 'Introduction to Database Systems', 2021, 1, 2, 'English', 2),
(3, '9780000001025', 'SQL Fundamentals', 2020, 1, 1, 'English', 2),
(4, '9780000001032', 'Data Modeling', 2018, 1, 3, 'English', 1),
(5, '9780000001049', 'Database Design', 2022, 1, 2, 'English', 2),
(6, '9780000001056', 'Concrete Mathematics', 2017, 2, 4, 'English', 1),
(7, '9780000001063', 'Linear Algebra Done Right', 2018, 2, 4, 'English', 1),
(8, '9780000001070', 'Probability and Statistics', 2019, 2, 5, 'English', 2),
(9, '9780000001087', 'Computer Architecture', 2020, 3, 3, 'English', 2),
(10, '9780000001094', 'Operating Systems', 2021, 3, 3, 'English', 2),
(11, '9780000001100', 'Computer Networks', 2019, 3, 1, 'English', 2),
(12, '9780000001117', 'Software Engineering', 2022, 3, 2, 'English', 1),
(13, '9780000001124', 'The Art of Computer Programming', 1997, 1, 5, 'English', 1),
(14, '9780000001131', 'Clean Code', 2008, 1, 4, 'English', 2),
(15, '9780000001148', 'Refactoring', 2018, 1, 4, 'English', 1),
(16, '9780000001155', 'Pride and Prejudice', 1813, 4, 5, 'English', 1),
(17, '9780000001162', '1984', 1949, 4, 5, 'English', 1),
(18, '9780000001179', 'The Great Gatsby', 1925, 4, 5, 'English', 1),
(19, '9780000001186', 'Principles of Management', 2016, 5, 2, 'English', 2),
(20, '9780000001193', 'Financial Accounting', 2020, 5, 1, 'English', 1),
(21, '9780000001209', 'Introduction to Cosmology', 2017, 6, 3, 'English', 1),
(22, '9780000001216', 'Organic Chemistry', 2018, 6, 3, 'English', 1);

-- Authors x books (many-to-many)
INSERT INTO authors_books (author_id, book_id) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
(2, 3),
(2, 6),
(2, 14),
(3, 9),
(4, 9),
(4, 10),
(5, 7),
(5, 13),
(6, 8),
(6, 15),
(7, 11),
(7, 16),
(7, 17),
(7, 18),
(8, 12),
(8, 19),
(8, 20),
(8, 21),
(8, 22);

-- Members
INSERT INTO members (member_id, first_name, last_name, email, phone, address, join_date, membership_type, status) VALUES
(1, 'Youssef', 'Alaoui', 'youssef.alaoui@example.com', '13800000001', 'Room 101, Campus A', '2024-09-01', 'student', 'active'),
(2, 'Amine', 'Hamsate', 'amine.hamsate@example.com', '13800000002', 'Room 102, Campus A', '2024-09-01', 'student', 'active'),
(3, 'Mourad', 'Lili', 'mourad.lili@example.com', '13800000003', 'Room 103, Campus A', '2024-09-02', 'student', 'active'),
(4, 'Sara', 'Benali', 'sara.benali@example.com', '13800000004', 'Room 104, Campus A', '2024-10-15', 'student', 'active'),
(5, 'Omar', 'Zaki', 'omar.zaki@example.com', '13800000005', 'Room 105, Campus A', '2025-01-10', 'student', 'active'),
(6, 'Lina', 'Haddad', 'lina.haddad@example.com', '13800000006', 'Room 106, Campus A', '2025-02-20', 'student', 'active'),
(7, 'Karim', 'Nassar', 'karim.nassar@example.com', '13800000007', 'Room 107, Campus A', '2025-05-05', 'faculty', 'active'),
(8, 'Nadia', 'Ferrari', 'nadia.ferrari@example.com', '13800000008', 'Room 108, Campus A', '2025-06-12', 'faculty', 'active'),
(9, 'Tariq', 'El Amrani', 'tariq.elamrani@example.com', '13800000009', 'Room 109, Campus A', '2025-08-03', 'public', 'active'),
(10, 'Julia', 'Moreau', 'julia.moreau@example.com', '13800000010', 'Room 110, Campus A', '2025-09-09', 'public', 'active'),
(11, 'Chen', 'Wei', 'chen.wei@example.com', '13800000011', 'Room 111, Campus A', '2025-11-21', 'student', 'active'),
(12, 'Luc', 'Martin', 'luc.martin@example.com', '13800000012', 'Room 112, Campus A', '2026-01-08', 'student', 'active'),
(13, 'Rania', 'Khoury', 'rania.khoury@example.com', '13800000013', 'Room 113, Campus A', '2026-02-02', 'student', 'suspended'),
(14, 'Piet', 'Visser', 'piet.visser@example.com', '13800000014', 'Room 114, Campus A', '2023-12-01', 'public', 'expired'),
(15, 'Aisha', 'Benoumia', 'aisha.benoumia@example.com', '13800000015', 'Room 115, Campus A', '2026-03-15', 'student', 'active');

-- Librarians
INSERT INTO librarians (librarian_id, first_name, last_name, email, role, shift) VALUES
(1, 'Elena', 'Rossi', 'elena.rossi@library.example', 'head_librarian', 'Morning'),
(2, 'Mark', 'Thompson', 'mark.thompson@library.example', 'librarian', 'Morning'),
(3, 'Sara', 'Kowalski', 'sara.kowalski@library.example', 'librarian', 'Afternoon'),
(4, 'Jun', 'Li', 'jun.li@library.example', 'assistant', 'Afternoon'),
(5, 'Alice', 'Dubois', 'alice.dubois@library.example', 'assistant', 'Evening');

-- Physical copies (condition/status are set after the loans are loaded)
INSERT INTO book_copies (copy_id, book_id, copy_code, acquisition_date) VALUES
(1, 1, 'BK001C01', NULL),
(2, 1, 'BK001C02', NULL),
(3, 2, 'BK002C01', NULL),
(4, 2, 'BK002C02', NULL),
(5, 3, 'BK003C01', NULL),
(6, 3, 'BK003C02', NULL),
(7, 4, 'BK004C01', NULL),
(8, 5, 'BK005C01', NULL),
(9, 5, 'BK005C02', NULL),
(10, 6, 'BK006C01', NULL),
(11, 7, 'BK007C01', NULL),
(12, 8, 'BK008C01', NULL),
(13, 8, 'BK008C02', NULL),
(14, 9, 'BK009C01', NULL),
(15, 9, 'BK009C02', NULL),
(16, 10, 'BK010C01', NULL),
(17, 10, 'BK010C02', NULL),
(18, 11, 'BK011C01', NULL),
(19, 11, 'BK011C02', NULL),
(20, 12, 'BK012C01', NULL),
(21, 13, 'BK013C01', NULL),
(22, 14, 'BK014C01', NULL),
(23, 14, 'BK014C02', NULL),
(24, 15, 'BK015C01', NULL),
(25, 16, 'BK016C01', NULL),
(26, 17, 'BK017C01', NULL),
(27, 18, 'BK018C01', NULL),
(28, 19, 'BK019C01', NULL),
(29, 19, 'BK019C02', NULL),
(30, 20, 'BK020C01', NULL),
(31, 21, 'BK021C01', NULL),
(32, 22, 'BK022C01', NULL);

-- Loans: currently borrowed / overdue rows
INSERT INTO loans (loan_id, copy_id, member_id, loan_date, due_date, return_date, status, fine_amount) VALUES
(1, 1, 1, '2026-01-10', '2026-01-24', NULL, 'overdue', 0.00),
(2, 2, 2, '2026-01-12', '2026-01-26', NULL, 'overdue', 0.00),
(3, 3, 3, '2026-02-03', '2026-02-17', NULL, 'overdue', 0.00),
(4, 4, 4, '2026-02-10', '2026-02-24', NULL, 'overdue', 0.00),
(5, 5, 5, '2026-03-01', '2026-03-15', NULL, 'overdue', 0.00),
(6, 6, 6, '2026-03-05', '2026-03-19', NULL, 'overdue', 0.00),
(7, 8, 7, '2026-03-12', '2026-03-26', NULL, 'overdue', 0.00),
(8, 9, 8, '2026-03-18', '2026-04-01', NULL, 'overdue', 0.00),
(9, 10, 9, '2026-04-02', '2026-04-16', NULL, 'overdue', 0.00),
(10, 11, 10, '2026-04-10', '2026-04-24', NULL, 'overdue', 0.00),
(11, 12, 11, '2026-04-15', '2026-04-29', NULL, 'overdue', 0.00),
(12, 13, 12, '2026-04-20', '2026-05-04', NULL, 'overdue', 0.00),
(13, 14, 13, '2026-05-01', '2026-05-15', NULL, 'overdue', 0.00),
(14, 15, 14, '2026-05-08', '2026-05-22', NULL, 'overdue', 0.00),
(15, 16, 15, '2026-05-12', '2026-05-26', NULL, 'overdue', 0.00),
(16, 17, 1, '2026-05-20', '2026-06-03', NULL, 'overdue', 0.00),
(17, 18, 2, '2026-06-01', '2026-06-15', NULL, 'overdue', 0.00),
(18, 19, 3, '2026-06-10', '2026-12-30', NULL, 'borrowed', 0.00),
(19, 22, 4, '2026-06-15', '2026-12-25', NULL, 'borrowed', 0.00),
(20, 23, 5, '2026-06-20', '2026-12-20', NULL, 'borrowed', 0.00);

-- Loans: historical returned rows (fine_amount = 0.50 per late day)
INSERT INTO loans (loan_id, copy_id, member_id, loan_date, due_date, return_date, status, fine_amount) VALUES
(21, 1, 6, '2025-06-02', '2025-06-16', '2025-06-18', 'returned', 1.00),
(22, 2, 7, '2025-06-05', '2025-06-19', '2025-06-20', 'returned', 0.50),
(23, 3, 8, '2025-06-10', '2025-06-24', '2025-06-25', 'returned', 0.50),
(24, 4, 9, '2025-07-01', '2025-07-15', '2025-07-14', 'returned', 0.00),
(25, 5, 10, '2025-07-08', '2025-07-22', '2025-07-30', 'returned', 4.00),
(26, 6, 11, '2025-08-03', '2025-08-17', '2025-08-16', 'returned', 0.00),
(27, 7, 12, '2025-08-12', '2025-08-26', '2025-09-02', 'returned', 3.50),
(28, 8, 13, '2025-09-01', '2025-09-15', '2025-09-15', 'returned', 0.00),
(29, 9, 14, '2025-09-18', '2025-10-02', '2025-10-03', 'returned', 0.50),
(30, 10, 15, '2025-10-05', '2025-10-19', '2025-10-18', 'returned', 0.00),
(31, 11, 1, '2025-10-20', '2025-11-03', '2025-11-01', 'returned', 0.00),
(32, 12, 2, '2025-11-08', '2025-11-22', '2025-11-25', 'returned', 1.50),
(33, 13, 3, '2025-11-15', '2025-11-29', '2025-11-28', 'returned', 0.00),
(34, 14, 4, '2025-12-01', '2025-12-15', '2025-12-20', 'returned', 2.50),
(35, 15, 5, '2025-12-10', '2026-01-24', '2026-01-22', 'returned', 0.00),
(36, 1, 6, '2025-12-18', '2026-01-01', '2026-01-02', 'returned', 0.50),
(37, 2, 7, '2026-01-06', '2026-01-20', '2026-01-19', 'returned', 0.00),
(38, 3, 8, '2026-01-14', '2026-01-28', '2026-02-05', 'returned', 4.00),
(39, 4, 9, '2026-01-22', '2026-02-05', '2026-02-04', 'returned', 0.00),
(40, 5, 10, '2026-02-02', '2026-02-16', '2026-02-15', 'returned', 0.00),
(41, 6, 11, '2026-02-11', '2026-02-25', '2026-03-01', 'returned', 2.00),
(42, 7, 12, '2026-02-20', '2026-03-06', '2026-03-04', 'returned', 0.00),
(43, 8, 13, '2026-03-03', '2026-03-17', '2026-03-16', 'returned', 0.00),
(44, 9, 14, '2026-03-12', '2026-03-26', '2026-03-27', 'returned', 0.50),
(45, 10, 15, '2026-03-20', '2026-04-03', '2026-04-01', 'returned', 0.00),
(46, 11, 14, '2026-04-01', '2026-04-15', '2026-04-14', 'returned', 0.00),
(47, 12, 13, '2026-04-09', '2026-04-23', '2026-04-25', 'returned', 1.00),
(48, 13, 1, '2026-04-20', '2026-05-04', '2026-05-02', 'returned', 0.00),
(49, 14, 2, '2026-05-06', '2026-05-20', '2026-05-21', 'returned', 0.50),
(50, 15, 3, '2026-05-15', '2026-05-29', '2026-05-28', 'returned', 0.00),
(51, 1, 4, '2026-06-02', '2026-06-16', '2026-06-15', 'returned', 0.00),
(52, 2, 5, '2026-06-11', '2026-06-25', '2026-07-01', 'returned', 3.00),
(53, 3, 6, '2026-06-25', '2026-07-09', '2026-07-08', 'returned', 0.00),
(54, 4, 7, '2026-07-08', '2026-07-22', '2026-07-21', 'returned', 0.00),
(55, 5, 8, '2026-07-20', '2026-08-03', '2026-08-05', 'returned', 1.00),
(56, 6, 9, '2026-08-11', '2026-08-25', '2026-08-24', 'returned', 0.00),
(57, 7, 10, '2026-08-25', '2026-09-08', '2026-09-10', 'returned', 1.00),
(58, 8, 11, '2026-09-09', '2026-09-23', '2026-09-22', 'returned', 0.00),
(59, 9, 12, '2026-10-01', '2026-10-15', '2026-10-16', 'returned', 0.50),
(60, 10, 13, '2026-10-20', '2026-11-03', '2026-11-02', 'returned', 0.00);

-- Keep copy statuses consistent with the loan history (triggers are not active yet)
UPDATE book_copies SET status = 'on_loan' WHERE copy_id IN (SELECT copy_id FROM loans WHERE return_date IS NULL);
UPDATE book_copies SET status = 'available' WHERE copy_id NOT IN (SELECT copy_id FROM loans WHERE return_date IS NULL);
UPDATE book_copies SET status = 'reserved' WHERE copy_id = 31;
UPDATE book_copies SET status = 'lost' WHERE copy_id = 32;

-- Reservations
INSERT INTO reservations (reservation_id, member_id, book_id, reservation_date, expiry_date, status) VALUES
(1, 2, 4, '2026-11-25', NULL, 'waiting'),
(2, 6, 7, '2026-11-26', NULL, 'waiting'),
(3, 10, 11, '2026-11-27', NULL, 'waiting'),
(4, 12, 12, '2026-11-28', NULL, 'waiting'),
(5, 15, 13, '2026-11-29', NULL, 'waiting'),
(6, 1, 6, '2026-11-20', '2026-11-25', 'expired'),
(7, 4, 14, '2026-11-18', '2026-11-21', 'ready'),
(8, 5, 15, '2026-11-17', '2026-11-20', 'ready'),
(9, 9, 9, '2026-11-15', '2026-11-18', 'fulfilled'),
(10, 11, 10, '2026-11-10', '2026-11-13', 'cancelled'),
(11, 13, 8, '2026-10-01', NULL, 'waiting'),
(12, 14, 5, '2026-09-01', NULL, 'cancelled');

-- Sanity checks
SELECT (SELECT COUNT(*) FROM categories) AS categories,
       (SELECT COUNT(*) FROM publishers) AS publishers,
       (SELECT COUNT(*) FROM authors) AS authors,
       (SELECT COUNT(*) FROM books) AS books,
       (SELECT COUNT(*) FROM book_copies) AS copies,
       (SELECT COUNT(*) FROM members) AS members,
       (SELECT COUNT(*) FROM loans) AS loans,
       (SELECT COUNT(*) FROM reservations) AS reservations;

SELECT status, COUNT(*) AS copies FROM book_copies GROUP BY status ORDER BY status;
