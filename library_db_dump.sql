-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: library_db
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `library_db`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `library_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `library_db`;

--
-- Table structure for table `authors`
--

DROP TABLE IF EXISTS `authors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `authors` (
  `author_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(60) NOT NULL,
  `last_name` varchar(60) NOT NULL,
  `bio` varchar(500) DEFAULT NULL,
  `nationality` varchar(60) DEFAULT NULL,
  PRIMARY KEY (`author_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `authors`
--

LOCK TABLES `authors` WRITE;
/*!40000 ALTER TABLE `authors` DISABLE KEYS */;
INSERT INTO `authors` VALUES (1,'Alice','Morgan','Database researcher and lecturer.','British'),(2,'Brian','Chen','Software engineer and technical writer.','American'),(3,'Carla','Diaz','Computer architect and reviewer.','Mexican'),(4,'David','Kim','Systems analyst and course instructor.','Korean'),(5,'Emma','Novak','Software craftsman and author.','Czech'),(6,'Farid','Haddad','Compiler and language theorist.','Moroccan'),(7,'Grace','Liu','Statistician and data scientist.','Chinese'),(8,'Hugo','Martins','Historian of science and literature.','Brazilian');
/*!40000 ALTER TABLE `authors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `authors_books`
--

DROP TABLE IF EXISTS `authors_books`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `authors_books` (
  `author_id` int NOT NULL,
  `book_id` int NOT NULL,
  PRIMARY KEY (`author_id`,`book_id`),
  KEY `fk_authors_books_book` (`book_id`),
  CONSTRAINT `fk_authors_books_author` FOREIGN KEY (`author_id`) REFERENCES `authors` (`author_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_authors_books_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `authors_books`
--

LOCK TABLES `authors_books` WRITE;
/*!40000 ALTER TABLE `authors_books` DISABLE KEYS */;
INSERT INTO `authors_books` VALUES (1,1),(1,2),(1,3),(2,3),(1,4),(1,5),(2,6),(5,7),(6,8),(3,9),(4,9),(4,10),(7,11),(8,12),(5,13),(2,14),(6,15),(7,16),(7,17),(7,18),(8,19),(8,20),(8,21),(8,22);
/*!40000 ALTER TABLE `authors_books` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `book_copies`
--

DROP TABLE IF EXISTS `book_copies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book_copies` (
  `copy_id` int NOT NULL AUTO_INCREMENT,
  `book_id` int NOT NULL,
  `copy_code` varchar(30) NOT NULL,
  `acquisition_date` date DEFAULT NULL,
  `condition` enum('Excellent','Good','Fair','Poor') NOT NULL DEFAULT 'Good',
  `status` enum('available','on_loan','reserved','lost') NOT NULL DEFAULT 'available',
  PRIMARY KEY (`copy_id`),
  UNIQUE KEY `uq_book_copies_code` (`copy_code`),
  KEY `fk_book_copies_book` (`book_id`),
  KEY `idx_copies_status` (`status`,`book_id`),
  CONSTRAINT `fk_book_copies_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book_copies`
--

LOCK TABLES `book_copies` WRITE;
/*!40000 ALTER TABLE `book_copies` DISABLE KEYS */;
INSERT INTO `book_copies` VALUES (1,1,'BK001C01',NULL,'Good','on_loan'),(2,1,'BK001C02',NULL,'Good','on_loan'),(3,2,'BK002C01',NULL,'Good','on_loan'),(4,2,'BK002C02',NULL,'Good','on_loan'),(5,3,'BK003C01',NULL,'Good','on_loan'),(6,3,'BK003C02',NULL,'Good','on_loan'),(7,4,'BK004C01',NULL,'Good','available'),(8,5,'BK005C01',NULL,'Good','on_loan'),(9,5,'BK005C02',NULL,'Good','on_loan'),(10,6,'BK006C01',NULL,'Good','on_loan'),(11,7,'BK007C01',NULL,'Good','on_loan'),(12,8,'BK008C01',NULL,'Good','on_loan'),(13,8,'BK008C02',NULL,'Good','on_loan'),(14,9,'BK009C01',NULL,'Good','on_loan'),(15,9,'BK009C02',NULL,'Good','on_loan'),(16,10,'BK010C01',NULL,'Good','on_loan'),(17,10,'BK010C02',NULL,'Good','on_loan'),(18,11,'BK011C01',NULL,'Good','on_loan'),(19,11,'BK011C02',NULL,'Good','on_loan'),(20,12,'BK012C01',NULL,'Good','available'),(21,13,'BK013C01',NULL,'Good','available'),(22,14,'BK014C01',NULL,'Good','on_loan'),(23,14,'BK014C02',NULL,'Good','on_loan'),(24,15,'BK015C01',NULL,'Good','available'),(25,16,'BK016C01',NULL,'Good','available'),(26,17,'BK017C01',NULL,'Good','available'),(27,18,'BK018C01',NULL,'Good','available'),(28,19,'BK019C01',NULL,'Good','available'),(29,19,'BK019C02',NULL,'Good','available'),(30,20,'BK020C01',NULL,'Good','available'),(31,21,'BK021C01',NULL,'Good','reserved'),(32,22,'BK022C01',NULL,'Good','lost');
/*!40000 ALTER TABLE `book_copies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `books`
--

DROP TABLE IF EXISTS `books`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `books` (
  `book_id` int NOT NULL AUTO_INCREMENT,
  `isbn` varchar(20) NOT NULL,
  `title` varchar(200) NOT NULL,
  `publication_year` smallint DEFAULT NULL,
  `category_id` int NOT NULL,
  `publisher_id` int DEFAULT NULL,
  `language` varchar(30) NOT NULL DEFAULT 'English',
  `total_copies` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`book_id`),
  UNIQUE KEY `uq_books_isbn` (`isbn`),
  KEY `fk_books_category` (`category_id`),
  KEY `fk_books_publisher` (`publisher_id`),
  KEY `idx_books_title` (`title`),
  CONSTRAINT `fk_books_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_books_publisher` FOREIGN KEY (`publisher_id`) REFERENCES `publishers` (`publisher_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_books_copies` CHECK ((`total_copies` >= 0)),
  CONSTRAINT `chk_books_year` CHECK (((`publication_year` is null) or (`publication_year` between 1450 and 2100)))
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `books`
--

LOCK TABLES `books` WRITE;
/*!40000 ALTER TABLE `books` DISABLE KEYS */;
INSERT INTO `books` VALUES (1,'9780000001001','Database Systems',2019,1,2,'English',2),(2,'9780000001018','Introduction to Database Systems',2021,1,2,'English',2),(3,'9780000001025','SQL Fundamentals',2020,1,1,'English',2),(4,'9780000001032','Data Modeling',2018,1,3,'English',1),(5,'9780000001049','Database Design',2022,1,2,'English',2),(6,'9780000001056','Concrete Mathematics',2017,2,4,'English',1),(7,'9780000001063','Linear Algebra Done Right',2018,2,4,'English',1),(8,'9780000001070','Probability and Statistics',2019,2,5,'English',2),(9,'9780000001087','Computer Architecture',2020,3,3,'English',2),(10,'9780000001094','Operating Systems',2021,3,3,'English',2),(11,'9780000001100','Computer Networks',2019,3,1,'English',2),(12,'9780000001117','Software Engineering',2022,3,2,'English',1),(13,'9780000001124','The Art of Computer Programming',1997,1,5,'English',1),(14,'9780000001131','Clean Code',2008,1,4,'English',2),(15,'9780000001148','Refactoring',2018,1,4,'English',1),(16,'9780000001155','Pride and Prejudice',1813,4,5,'English',1),(17,'9780000001162','1984',1949,4,5,'English',1),(18,'9780000001179','The Great Gatsby',1925,4,5,'English',1),(19,'9780000001186','Principles of Management',2016,5,2,'English',2),(20,'9780000001193','Financial Accounting',2020,5,1,'English',1),(21,'9780000001209','Introduction to Cosmology',2017,6,3,'English',1),(22,'9780000001216','Organic Chemistry',2018,6,3,'English',1);
/*!40000 ALTER TABLE `books` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uq_categories_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'Computer Science','Programming, databases and software systems'),(2,'Mathematics','Algebra, analysis and probability'),(3,'Engineering','Computer architecture, networks and systems'),(4,'Literature','Novels, essays and classic works'),(5,'Business','Management and accounting'),(6,'Natural Science','Physics, chemistry and cosmology');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `librarians`
--

DROP TABLE IF EXISTS `librarians`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `librarians` (
  `librarian_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(60) NOT NULL,
  `last_name` varchar(60) NOT NULL,
  `email` varchar(120) NOT NULL,
  `role` varchar(40) NOT NULL DEFAULT 'librarian',
  `shift` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`librarian_id`),
  UNIQUE KEY `uq_librarians_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `librarians`
--

LOCK TABLES `librarians` WRITE;
/*!40000 ALTER TABLE `librarians` DISABLE KEYS */;
INSERT INTO `librarians` VALUES (1,'Elena','Rossi','elena.rossi@library.example','head_librarian','Morning'),(2,'Mark','Thompson','mark.thompson@library.example','librarian','Morning'),(3,'Sara','Kowalski','sara.kowalski@library.example','librarian','Afternoon'),(4,'Jun','Li','jun.li@library.example','assistant','Afternoon'),(5,'Alice','Dubois','alice.dubois@library.example','assistant','Evening');
/*!40000 ALTER TABLE `librarians` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `loans`
--

DROP TABLE IF EXISTS `loans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `loans` (
  `loan_id` int NOT NULL AUTO_INCREMENT,
  `copy_id` int NOT NULL,
  `member_id` int NOT NULL,
  `loan_date` date NOT NULL,
  `due_date` date NOT NULL,
  `return_date` date DEFAULT NULL,
  `status` enum('borrowed','returned','overdue') NOT NULL DEFAULT 'borrowed',
  `fine_amount` decimal(6,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`loan_id`),
  KEY `idx_loans_member` (`member_id`),
  KEY `idx_loans_copy` (`copy_id`),
  KEY `idx_loans_due` (`due_date`),
  CONSTRAINT `fk_loans_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies` (`copy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_loans_member` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_loans_dates` CHECK ((`due_date` >= `loan_date`)),
  CONSTRAINT `chk_loans_fine` CHECK ((`fine_amount` >= 0)),
  CONSTRAINT `chk_loans_return` CHECK (((`return_date` is null) or (`return_date` >= `loan_date`)))
) ENGINE=InnoDB AUTO_INCREMENT=68 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `loans`
--

LOCK TABLES `loans` WRITE;
/*!40000 ALTER TABLE `loans` DISABLE KEYS */;
INSERT INTO `loans` VALUES (1,1,1,'2026-01-10','2026-01-24',NULL,'overdue',0.00),(2,2,2,'2026-01-12','2026-01-26',NULL,'overdue',0.00),(3,3,3,'2026-02-03','2026-02-17',NULL,'overdue',0.00),(4,4,4,'2026-02-10','2026-02-24',NULL,'overdue',0.00),(5,5,5,'2026-03-01','2026-03-15',NULL,'overdue',0.00),(6,6,6,'2026-03-05','2026-03-19',NULL,'overdue',0.00),(7,8,7,'2026-03-12','2026-03-26',NULL,'overdue',0.00),(8,9,8,'2026-03-18','2026-04-01',NULL,'overdue',0.00),(9,10,9,'2026-04-02','2026-04-16',NULL,'overdue',0.00),(10,11,10,'2026-04-10','2026-04-24',NULL,'overdue',0.00),(11,12,11,'2026-04-15','2026-04-29',NULL,'overdue',0.00),(12,13,12,'2026-04-20','2026-05-04',NULL,'overdue',0.00),(13,14,13,'2026-05-01','2026-05-15',NULL,'overdue',0.00),(14,15,14,'2026-05-08','2026-05-22',NULL,'overdue',0.00),(15,16,15,'2026-05-12','2026-05-26',NULL,'overdue',0.00),(16,17,1,'2026-05-20','2026-06-03',NULL,'overdue',0.00),(17,18,2,'2026-06-01','2026-06-15',NULL,'overdue',0.00),(18,19,3,'2026-06-10','2026-12-30',NULL,'borrowed',0.00),(19,22,4,'2026-06-15','2026-12-25',NULL,'borrowed',0.00),(20,23,5,'2026-06-20','2026-12-20',NULL,'borrowed',0.00),(21,1,6,'2025-06-02','2025-06-16','2025-06-18','returned',1.00),(22,2,7,'2025-06-05','2025-06-19','2025-06-20','returned',0.50),(23,3,8,'2025-06-10','2025-06-24','2025-06-25','returned',0.50),(24,4,9,'2025-07-01','2025-07-15','2025-07-14','returned',0.00),(25,5,10,'2025-07-08','2025-07-22','2025-07-30','returned',4.00),(26,6,11,'2025-08-03','2025-08-17','2025-08-16','returned',0.00),(27,7,12,'2025-08-12','2025-08-26','2025-09-02','returned',3.50),(28,8,13,'2025-09-01','2025-09-15','2025-09-15','returned',0.00),(29,9,14,'2025-09-18','2025-10-02','2025-10-03','returned',0.50),(30,10,15,'2025-10-05','2025-10-19','2025-10-18','returned',0.00),(31,11,1,'2025-10-20','2025-11-03','2025-11-01','returned',0.00),(32,12,2,'2025-11-08','2025-11-22','2025-11-25','returned',1.50),(33,13,3,'2025-11-15','2025-11-29','2025-11-28','returned',0.00),(34,14,4,'2025-12-01','2025-12-15','2025-12-20','returned',2.50),(35,15,5,'2025-12-10','2026-01-24','2026-01-22','returned',0.00),(36,1,6,'2025-12-18','2026-01-01','2026-01-02','returned',0.50),(37,2,7,'2026-01-06','2026-01-20','2026-01-19','returned',0.00),(38,3,8,'2026-01-14','2026-01-28','2026-02-05','returned',4.00),(39,4,9,'2026-01-22','2026-02-05','2026-02-04','returned',0.00),(40,5,10,'2026-02-02','2026-02-16','2026-02-15','returned',0.00),(41,6,11,'2026-02-11','2026-02-25','2026-03-01','returned',2.00),(42,7,12,'2026-02-20','2026-03-06','2026-03-04','returned',0.00),(43,8,13,'2026-03-03','2026-03-17','2026-03-16','returned',0.00),(44,9,14,'2026-03-12','2026-03-26','2026-03-27','returned',0.50),(45,10,15,'2026-03-20','2026-04-03','2026-04-01','returned',0.00),(46,11,14,'2026-04-01','2026-04-15','2026-04-14','returned',0.00),(47,12,13,'2026-04-09','2026-04-23','2026-04-25','returned',1.00),(48,13,1,'2026-04-20','2026-05-04','2026-05-02','returned',0.00),(49,14,2,'2026-05-06','2026-05-20','2026-05-21','returned',0.50),(50,15,3,'2026-05-15','2026-05-29','2026-05-28','returned',0.00),(51,1,4,'2026-06-02','2026-06-16','2026-06-15','returned',0.00),(52,2,5,'2026-06-11','2026-06-25','2026-07-01','returned',3.00),(53,3,6,'2026-06-25','2026-07-09','2026-07-08','returned',0.00),(54,4,7,'2026-07-08','2026-07-22','2026-07-21','returned',0.00),(55,5,8,'2026-07-20','2026-08-03','2026-08-05','returned',1.00),(56,6,9,'2026-08-11','2026-08-25','2026-08-24','returned',0.00),(57,7,10,'2026-08-25','2026-09-08','2026-09-10','returned',1.00),(58,8,11,'2026-09-09','2026-09-23','2026-09-22','returned',0.00),(59,9,12,'2026-10-01','2026-10-15','2026-10-16','returned',0.50),(60,10,13,'2026-10-20','2026-11-03','2026-11-02','returned',0.00);
/*!40000 ALTER TABLE `loans` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_loan_copy_status` AFTER INSERT ON `loans` FOR EACH ROW BEGIN
    UPDATE book_copies
       SET status = 'on_loan'
     WHERE copy_id = NEW.copy_id;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_loan_return_copy` AFTER UPDATE ON `loans` FOR EACH ROW BEGIN
    IF NEW.return_date IS NOT NULL AND OLD.return_date IS NULL THEN
        UPDATE book_copies
           SET status = 'available'
         WHERE copy_id = NEW.copy_id;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `members`
--

DROP TABLE IF EXISTS `members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `members` (
  `member_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(60) NOT NULL,
  `last_name` varchar(60) NOT NULL,
  `email` varchar(120) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `join_date` date NOT NULL,
  `membership_type` enum('student','faculty','public') NOT NULL DEFAULT 'student',
  `status` enum('active','suspended','expired') NOT NULL DEFAULT 'active',
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `uq_members_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `members`
--

LOCK TABLES `members` WRITE;
/*!40000 ALTER TABLE `members` DISABLE KEYS */;
INSERT INTO `members` VALUES (1,'Youssef','Alaoui','youssef.alaoui@example.com','13800000001','Room 101, Campus A','2024-09-01','student','active'),(2,'Amine','Hamsate','amine.hamsate@example.com','13800000002','Room 102, Campus A','2024-09-01','student','active'),(3,'Mourad','Lili','mourad.lili@example.com','13800000003','Room 103, Campus A','2024-09-02','student','active'),(4,'Sara','Benali','sara.benali@example.com','13800000004','Room 104, Campus A','2024-10-15','student','active'),(5,'Omar','Zaki','omar.zaki@example.com','13800000005','Room 105, Campus A','2025-01-10','student','active'),(6,'Lina','Haddad','lina.haddad@example.com','13800000006','Room 106, Campus A','2025-02-20','student','active'),(7,'Karim','Nassar','karim.nassar@example.com','13800000007','Room 107, Campus A','2025-05-05','faculty','active'),(8,'Nadia','Ferrari','nadia.ferrari@example.com','13800000008','Room 108, Campus A','2025-06-12','faculty','active'),(9,'Tariq','El Amrani','tariq.elamrani@example.com','13800000009','Room 109, Campus A','2025-08-03','public','active'),(10,'Julia','Moreau','julia.moreau@example.com','13800000010','Room 110, Campus A','2025-09-09','public','active'),(11,'Chen','Wei','chen.wei@example.com','13800000011','Room 111, Campus A','2025-11-21','student','active'),(12,'Luc','Martin','luc.martin@example.com','13800000012','Room 112, Campus A','2026-01-08','student','active'),(13,'Rania','Khoury','rania.khoury@example.com','13800000013','Room 113, Campus A','2026-02-02','student','suspended'),(14,'Piet','Visser','piet.visser@example.com','13800000014','Room 114, Campus A','2023-12-01','public','expired'),(15,'Aisha','Benoumia','aisha.benoumia@example.com','13800000015','Room 115, Campus A','2026-03-15','student','active');
/*!40000 ALTER TABLE `members` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `publishers`
--

DROP TABLE IF EXISTS `publishers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `publishers` (
  `publisher_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  PRIMARY KEY (`publisher_id`),
  UNIQUE KEY `uq_publishers_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `publishers`
--

LOCK TABLES `publishers` WRITE;
/*!40000 ALTER TABLE `publishers` DISABLE KEYS */;
INSERT INTO `publishers` VALUES (1,'Praxis Press','Beijing, China','+86-10-5550101','info@praxis.example'),(2,'Northwind Editions','Boston, USA','+1-617-5550102','contact@northwind.example'),(3,'Mediterranean Books','Athens, Greece','+30-210-5550103','hello@mediterranean.example'),(4,'CodeWorks Publishing','Toronto, Canada','+1-416-5550104','support@codeworks.example'),(5,'Heritage Library Publishers','London, UK','+44-20-5550105','info@heritage.example');
/*!40000 ALTER TABLE `publishers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reservations`
--

DROP TABLE IF EXISTS `reservations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reservations` (
  `reservation_id` int NOT NULL AUTO_INCREMENT,
  `member_id` int NOT NULL,
  `book_id` int NOT NULL,
  `reservation_date` date NOT NULL,
  `expiry_date` date DEFAULT NULL,
  `status` enum('waiting','ready','fulfilled','cancelled','expired') NOT NULL DEFAULT 'waiting',
  PRIMARY KEY (`reservation_id`),
  KEY `idx_reservations_book_status` (`book_id`,`status`),
  KEY `idx_reservations_member` (`member_id`),
  CONSTRAINT `fk_reservations_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_reservations_member` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reservations`
--

LOCK TABLES `reservations` WRITE;
/*!40000 ALTER TABLE `reservations` DISABLE KEYS */;
INSERT INTO `reservations` VALUES (1,2,4,'2026-11-25',NULL,'waiting'),(2,6,7,'2026-11-26',NULL,'waiting'),(3,10,11,'2026-11-27',NULL,'waiting'),(4,12,12,'2026-11-28',NULL,'waiting'),(5,15,13,'2026-11-29',NULL,'waiting'),(6,1,6,'2026-11-20','2026-11-25','expired'),(7,4,14,'2026-11-18','2026-11-21','ready'),(8,5,15,'2026-11-17','2026-11-20','ready'),(9,9,9,'2026-11-15','2026-11-18','fulfilled'),(10,11,10,'2026-11-10','2026-11-13','cancelled'),(11,13,8,'2026-10-01',NULL,'waiting'),(12,14,5,'2026-09-01',NULL,'cancelled');
/*!40000 ALTER TABLE `reservations` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_reservation_ready_check` BEFORE UPDATE ON `reservations` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `v_available_books`
--

DROP TABLE IF EXISTS `v_available_books`;
/*!50001 DROP VIEW IF EXISTS `v_available_books`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_available_books` AS SELECT 
 1 AS `book_id`,
 1 AS `title`,
 1 AS `authors`,
 1 AS `category`,
 1 AS `publisher`,
 1 AS `publication_year`,
 1 AS `total_copies`,
 1 AS `available_copies`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_member_loans`
--

DROP TABLE IF EXISTS `v_member_loans`;
/*!50001 DROP VIEW IF EXISTS `v_member_loans`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_member_loans` AS SELECT 
 1 AS `loan_id`,
 1 AS `member_id`,
 1 AS `member_name`,
 1 AS `email`,
 1 AS `book_title`,
 1 AS `copy_code`,
 1 AS `loan_date`,
 1 AS `due_date`,
 1 AS `return_date`,
 1 AS `status`,
 1 AS `fine_amount`,
 1 AS `days_overdue`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_most_borrowed`
--

DROP TABLE IF EXISTS `v_most_borrowed`;
/*!50001 DROP VIEW IF EXISTS `v_most_borrowed`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_most_borrowed` AS SELECT 
 1 AS `book_id`,
 1 AS `title`,
 1 AS `loan_count`,
 1 AS `available_copies`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'library_db'
--

--
-- Dumping routines for database 'library_db'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_issue_book` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_issue_book`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_return_book` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_return_book`(IN p_loan_id INT)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `library_db`
--

USE `library_db`;

--
-- Final view structure for view `v_available_books`
--

/*!50001 DROP VIEW IF EXISTS `v_available_books`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_available_books` AS select `b`.`book_id` AS `book_id`,`b`.`title` AS `title`,(select group_concat(concat(`a`.`first_name`,' ',`a`.`last_name`) order by `a`.`last_name` ASC,`a`.`first_name` ASC separator ', ') from (`authors_books` `ab` join `authors` `a` on((`a`.`author_id` = `ab`.`author_id`))) where (`ab`.`book_id` = `b`.`book_id`)) AS `authors`,`c`.`name` AS `category`,`p`.`name` AS `publisher`,`b`.`publication_year` AS `publication_year`,`b`.`total_copies` AS `total_copies`,(select count(0) from `book_copies` `bc` where ((`bc`.`book_id` = `b`.`book_id`) and (`bc`.`status` = 'available'))) AS `available_copies` from ((`books` `b` join `categories` `c` on((`c`.`category_id` = `b`.`category_id`))) left join `publishers` `p` on((`p`.`publisher_id` = `b`.`publisher_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_member_loans`
--

/*!50001 DROP VIEW IF EXISTS `v_member_loans`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_member_loans` AS select `l`.`loan_id` AS `loan_id`,`m`.`member_id` AS `member_id`,concat(`m`.`first_name`,' ',`m`.`last_name`) AS `member_name`,`m`.`email` AS `email`,`b`.`title` AS `book_title`,`bc`.`copy_code` AS `copy_code`,`l`.`loan_date` AS `loan_date`,`l`.`due_date` AS `due_date`,`l`.`return_date` AS `return_date`,`l`.`status` AS `status`,`l`.`fine_amount` AS `fine_amount`,greatest((to_days(curdate()) - to_days(`l`.`due_date`)),0) AS `days_overdue` from (((`loans` `l` join `members` `m` on((`m`.`member_id` = `l`.`member_id`))) join `book_copies` `bc` on((`bc`.`copy_id` = `l`.`copy_id`))) join `books` `b` on((`b`.`book_id` = `bc`.`book_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_most_borrowed`
--

/*!50001 DROP VIEW IF EXISTS `v_most_borrowed`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_most_borrowed` AS select `b`.`book_id` AS `book_id`,`b`.`title` AS `title`,count(`l`.`loan_id`) AS `loan_count`,(select count(0) from `book_copies` `bc2` where ((`bc2`.`book_id` = `b`.`book_id`) and (`bc2`.`status` = 'available'))) AS `available_copies` from ((`books` `b` join `book_copies` `bc` on((`bc`.`book_id` = `b`.`book_id`))) join `loans` `l` on((`l`.`copy_id` = `bc`.`copy_id`))) group by `b`.`book_id`,`b`.`title` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-19  5:27:26
