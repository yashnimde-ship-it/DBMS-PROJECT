-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: library_db
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.5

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
-- Table structure for table `audit_log`
--

DROP TABLE IF EXISTS `audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_log` (
  `log_id` bigint NOT NULL AUTO_INCREMENT,
  `table_name` varchar(40) NOT NULL,
  `action` varchar(20) NOT NULL,
  `record_id` int NOT NULL,
  `details` varchar(500) DEFAULT NULL,
  `changed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=144 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_log`
--

LOCK TABLES `audit_log` WRITE;
/*!40000 ALTER TABLE `audit_log` DISABLE KEYS */;
INSERT INTO `audit_log` VALUES (1,'fines','PAID',2,'Rs. 10.00 for loan 13 marked paid on 2026-08-08','2026-12-15 09:27:38'),(2,'fines','PAID',3,'Rs. 800.00 for loan 13 marked paid on 2026-08-08','2026-12-15 09:27:38'),(3,'fines','PAID',5,'Rs. 150.00 for loan 61 marked paid on 2026-08-16','2026-12-15 09:27:38'),(4,'fines','PAID',11,'Rs. 40.00 for loan 27 marked paid on 2026-08-20','2026-12-15 09:27:38'),(5,'fines','PAID',25,'Rs. 150.00 for loan 124 marked paid on 2026-08-20','2026-12-15 09:27:38'),(6,'fines','PAID',1,'Rs. 10.00 for loan 11 marked paid on 2026-08-23','2026-12-15 09:27:38'),(7,'fines','PAID',20,'Rs. 10.00 for loan 76 marked paid on 2026-08-24','2026-12-15 09:27:38'),(8,'fines','PAID',26,'Rs. 10.00 for loan 101 marked paid on 2026-08-24','2026-12-15 09:27:38'),(9,'fines','PAID',9,'Rs. 55.00 for loan 9 marked paid on 2026-08-25','2026-12-15 09:27:38'),(10,'fines','PAID',4,'Rs. 30.00 for loan 1 marked paid on 2026-08-27','2026-12-15 09:27:38'),(11,'fines','PAID',13,'Rs. 60.00 for loan 19 marked paid on 2026-08-29','2026-12-15 09:27:38'),(12,'fines','PAID',24,'Rs. 15.00 for loan 89 marked paid on 2026-08-31','2026-12-15 09:27:38'),(13,'fines','PAID',43,'Rs. 70.00 for loan 86 marked paid on 2026-09-01','2026-12-15 09:27:38'),(14,'fines','PAID',12,'Rs. 70.00 for loan 4 marked paid on 2026-09-03','2026-12-15 09:27:38'),(15,'fines','PAID',45,'Rs. 45.00 for loan 118 marked paid on 2026-09-03','2026-12-15 09:27:38'),(16,'fines','PAID',16,'Rs. 45.00 for loan 42 marked paid on 2026-09-04','2026-12-15 09:27:38'),(17,'fines','PAID',40,'Rs. 20.00 for loan 133 marked paid on 2026-09-05','2026-12-15 09:27:38'),(18,'fines','PAID',21,'Rs. 40.00 for loan 50 marked paid on 2026-09-06','2026-12-15 09:27:38'),(19,'fines','PAID',38,'Rs. 75.00 for loan 78 marked paid on 2026-09-06','2026-12-15 09:27:38'),(20,'fines','PAID',47,'Rs. 75.00 for loan 91 marked paid on 2026-09-07','2026-12-15 09:27:38'),(21,'fines','PAID',29,'Rs. 10.00 for loan 113 marked paid on 2026-09-08','2026-12-15 09:27:38'),(22,'fines','PAID',36,'Rs. 40.00 for loan 97 marked paid on 2026-09-08','2026-12-15 09:27:38'),(23,'fines','PAID',30,'Rs. 105.00 for loan 18 marked paid on 2026-09-09','2026-12-15 09:27:38'),(24,'fines','PAID',54,'Rs. 80.00 for loan 127 marked paid on 2026-09-14','2026-12-15 09:27:38'),(25,'fines','PAID',48,'Rs. 15.00 for loan 172 marked paid on 2026-09-15','2026-12-15 09:27:38'),(26,'fines','PAID',60,'Rs. 130.00 for loan 96 marked paid on 2026-09-15','2026-12-15 09:27:38'),(27,'fines','PAID',46,'Rs. 150.00 for loan 202 marked paid on 2026-09-16','2026-12-15 09:27:38'),(28,'fines','PAID',57,'Rs. 70.00 for loan 155 marked paid on 2026-09-16','2026-12-15 09:27:38'),(29,'fines','PAID',59,'Rs. 25.00 for loan 205 marked paid on 2026-09-16','2026-12-15 09:27:38'),(30,'fines','PAID',61,'Rs. 15.00 for loan 222 marked paid on 2026-09-16','2026-12-15 09:27:38'),(31,'fines','PAID',50,'Rs. 70.00 for loan 114 marked paid on 2026-09-18','2026-12-15 09:27:38'),(32,'fines','PAID',55,'Rs. 190.00 for loan 25 marked paid on 2026-09-18','2026-12-15 09:27:38'),(33,'fines','PAID',52,'Rs. 30.00 for loan 164 marked paid on 2026-09-20','2026-12-15 09:27:38'),(34,'fines','PAID',53,'Rs. 40.00 for loan 160 marked paid on 2026-09-20','2026-12-15 09:27:38'),(35,'fines','PAID',51,'Rs. 50.00 for loan 134 marked paid on 2026-09-21','2026-12-15 09:27:38'),(36,'fines','PAID',58,'Rs. 40.00 for loan 190 marked paid on 2026-09-21','2026-12-15 09:27:38'),(37,'fines','PAID',62,'Rs. 70.00 for loan 167 marked paid on 2026-09-22','2026-12-15 09:27:38'),(38,'fines','PAID',49,'Rs. 80.00 for loan 105 marked paid on 2026-09-23','2026-12-15 09:27:38'),(39,'fines','PAID',56,'Rs. 190.00 for loan 26 marked paid on 2026-09-25','2026-12-15 09:27:38'),(40,'fines','PAID',67,'Rs. 5.00 for loan 257 marked paid on 2026-09-26','2026-12-15 09:27:38'),(41,'fines','PAID',73,'Rs. 55.00 for loan 225 marked paid on 2026-09-26','2026-12-15 09:27:38'),(42,'fines','PAID',64,'Rs. 105.00 for loan 137 marked paid on 2026-09-27','2026-12-15 09:27:38'),(43,'fines','PAID',79,'Rs. 30.00 for loan 281 marked paid on 2026-09-30','2026-12-15 09:27:38'),(44,'fines','PAID',63,'Rs. 150.00 for loan 280 marked paid on 2026-10-01','2026-12-15 09:27:38'),(45,'fines','PAID',68,'Rs. 130.00 for loan 139 marked paid on 2026-10-01','2026-12-15 09:27:38'),(46,'fines','PAID',78,'Rs. 70.00 for loan 238 marked paid on 2026-10-01','2026-12-15 09:27:38'),(47,'fines','PAID',75,'Rs. 20.00 for loan 262 marked paid on 2026-10-02','2026-12-15 09:27:38'),(48,'fines','PAID',66,'Rs. 60.00 for loan 200 marked paid on 2026-10-05','2026-12-15 09:27:38'),(49,'fines','PAID',74,'Rs. 120.00 for loan 162 marked paid on 2026-10-05','2026-12-15 09:27:38'),(50,'fines','PAID',82,'Rs. 75.00 for loan 249 marked paid on 2026-10-06','2026-12-15 09:27:38'),(51,'fines','PAID',91,'Rs. 55.00 for loan 285 marked paid on 2026-10-08','2026-12-15 09:27:38'),(52,'fines','PAID',71,'Rs. 150.00 for loan 305 marked paid on 2026-10-09','2026-12-15 09:27:38'),(53,'fines','PAID',76,'Rs. 55.00 for loan 240 marked paid on 2026-10-12','2026-12-15 09:27:38'),(54,'fines','PAID',99,'Rs. 20.00 for loan 345 marked paid on 2026-10-12','2026-12-15 09:27:38'),(55,'fines','PAID',89,'Rs. 40.00 for loan 297 marked paid on 2026-10-13','2026-12-15 09:27:38'),(56,'fines','PAID',100,'Rs. 15.00 for loan 354 marked paid on 2026-10-13','2026-12-15 09:27:38'),(57,'fines','PAID',77,'Rs. 10.00 for loan 291 marked paid on 2026-10-14','2026-12-15 09:27:38'),(58,'fines','PAID',97,'Rs. 45.00 for loan 314 marked paid on 2026-10-14','2026-12-15 09:27:38'),(59,'fines','PAID',101,'Rs. 95.00 for loan 278 marked paid on 2026-10-15','2026-12-15 09:27:38'),(60,'fines','PAID',81,'Rs. 165.00 for loan 154 marked paid on 2026-10-17','2026-12-15 09:27:38'),(61,'fines','PAID',103,'Rs. 150.00 for loan 397 marked paid on 2026-10-17','2026-12-15 09:27:38'),(62,'fines','PAID',106,'Rs. 45.00 for loan 351 marked paid on 2026-10-19','2026-12-15 09:27:38'),(63,'fines','PAID',88,'Rs. 65.00 for loan 270 marked paid on 2026-10-21','2026-12-15 09:27:38'),(64,'fines','PAID',96,'Rs. 85.00 for loan 274 marked paid on 2026-10-21','2026-12-15 09:27:38'),(65,'fines','PAID',83,'Rs. 150.00 for loan 340 marked paid on 2026-10-22','2026-12-15 09:27:38'),(66,'fines','PAID',117,'Rs. 190.00 for loan 237 marked paid on 2026-10-23','2026-12-15 09:27:38'),(67,'fines','PAID',85,'Rs. 30.00 for loan 298 marked paid on 2026-10-24','2026-12-15 09:27:38'),(68,'fines','PAID',86,'Rs. 85.00 for loan 253 marked paid on 2026-10-24','2026-12-15 09:27:38'),(69,'fines','PAID',87,'Rs. 800.00 for loan 253 marked paid on 2026-10-24','2026-12-15 09:27:38'),(70,'fines','PAID',92,'Rs. 60.00 for loan 283 marked paid on 2026-10-26','2026-12-15 09:27:38'),(71,'fines','PAID',108,'Rs. 65.00 for loan 337 marked paid on 2026-10-26','2026-12-15 09:27:38'),(72,'fines','PAID',95,'Rs. 165.00 for loan 195 marked paid on 2026-10-27','2026-12-15 09:27:38'),(73,'fines','PAID',98,'Rs. 80.00 for loan 290 marked paid on 2026-10-27','2026-12-15 09:27:38'),(74,'fines','PAID',105,'Rs. 75.00 for loan 321 marked paid on 2026-10-28','2026-12-15 09:27:38'),(75,'fines','PAID',104,'Rs. 60.00 for loan 331 marked paid on 2026-10-29','2026-12-15 09:27:38'),(76,'fines','PAID',107,'Rs. 20.00 for loan 377 marked paid on 2026-10-30','2026-12-15 09:27:38'),(77,'fines','PAID',111,'Rs. 60.00 for loan 356 marked paid on 2026-10-31','2026-12-15 09:27:38'),(78,'fines','PAID',118,'Rs. 170.00 for loan 260 marked paid on 2026-10-31','2026-12-15 09:27:38'),(79,'fines','PAID',113,'Rs. 65.00 for loan 353 marked paid on 2026-11-01','2026-12-15 09:27:38'),(80,'fines','PAID',125,'Rs. 65.00 for loan 375 marked paid on 2026-11-01','2026-12-15 09:27:38'),(81,'fines','PAID',115,'Rs. 5.00 for loan 408 marked paid on 2026-11-02','2026-12-15 09:27:38'),(82,'fines','PAID',122,'Rs. 55.00 for loan 380 marked paid on 2026-11-04','2026-12-15 09:27:38'),(83,'fines','PAID',123,'Rs. 10.00 for loan 428 marked paid on 2026-11-05','2026-12-15 09:27:38'),(84,'fines','PAID',121,'Rs. 20.00 for loan 403 marked paid on 2026-11-06','2026-12-15 09:27:38'),(85,'fines','PAID',124,'Rs. 75.00 for loan 368 marked paid on 2026-11-06','2026-12-15 09:27:38'),(86,'fines','PAID',116,'Rs. 210.00 for loan 223 marked paid on 2026-11-07','2026-12-15 09:27:38'),(87,'fines','PAID',131,'Rs. 45.00 for loan 404 marked paid on 2026-11-07','2026-12-15 09:27:38'),(88,'fines','PAID',109,'Rs. 150.00 for loan 422 marked paid on 2026-11-08','2026-12-15 09:27:39'),(89,'fines','PAID',139,'Rs. 45.00 for loan 424 marked paid on 2026-11-08','2026-12-15 09:27:39'),(90,'fines','PAID',120,'Rs. 40.00 for loan 388 marked paid on 2026-11-09','2026-12-15 09:27:39'),(91,'fines','PAID',132,'Rs. 35.00 for loan 416 marked paid on 2026-11-09','2026-12-15 09:27:39'),(92,'fines','PAID',134,'Rs. 75.00 for loan 383 marked paid on 2026-11-10','2026-12-15 09:27:39'),(93,'fines','PAID',145,'Rs. 70.00 for loan 430 marked paid on 2026-11-10','2026-12-15 09:27:39'),(94,'fines','PAID',133,'Rs. 160.00 for loan 299 marked paid on 2026-11-12','2026-12-15 09:27:39'),(95,'fines','PAID',127,'Rs. 30.00 for loan 415 marked paid on 2026-11-13','2026-12-15 09:27:39'),(96,'fines','PAID',130,'Rs. 85.00 for loan 367 marked paid on 2026-11-13','2026-12-15 09:27:39'),(97,'fines','PAID',135,'Rs. 230.00 for loan 233 marked paid on 2026-11-14','2026-12-15 09:27:39'),(98,'fines','PAID',146,'Rs. 70.00 for loan 431 marked paid on 2026-11-14','2026-12-15 09:27:39'),(99,'fines','PAID',128,'Rs. 170.00 for loan 286 marked paid on 2026-11-16','2026-12-15 09:27:39'),(100,'fines','PAID',151,'Rs. 55.00 for loan 475 marked paid on 2026-11-16','2026-12-15 09:27:39'),(101,'fines','PAID',159,'Rs. 20.00 for loan 522 marked paid on 2026-11-17','2026-12-15 09:27:39'),(102,'fines','PAID',138,'Rs. 65.00 for loan 401 marked paid on 2026-11-18','2026-12-15 09:27:39'),(103,'fines','PAID',137,'Rs. 20.00 for loan 444 marked paid on 2026-11-19','2026-12-15 09:27:39'),(104,'fines','PAID',144,'Rs. 150.00 for loan 507 marked paid on 2026-11-19','2026-12-15 09:27:39'),(105,'fines','PAID',149,'Rs. 75.00 for loan 442 marked paid on 2026-11-19','2026-12-15 09:27:39'),(106,'fines','PAID',160,'Rs. 30.00 for loan 516 marked paid on 2026-11-19','2026-12-15 09:27:39'),(107,'fines','PAID',158,'Rs. 30.00 for loan 514 marked paid on 2026-11-20','2026-12-15 09:27:39'),(108,'fines','PAID',153,'Rs. 25.00 for loan 501 marked paid on 2026-11-23','2026-12-15 09:27:39'),(109,'fines','PAID',143,'Rs. 55.00 for loan 438 marked paid on 2026-11-24','2026-12-15 09:27:39'),(110,'fines','PAID',152,'Rs. 50.00 for loan 481 marked paid on 2026-11-24','2026-12-15 09:27:39'),(111,'fines','PAID',162,'Rs. 5.00 for loan 546 marked paid on 2026-11-24','2026-12-15 09:27:39'),(112,'fines','PAID',155,'Rs. 80.00 for loan 459 marked paid on 2026-11-25','2026-12-15 09:27:39'),(113,'fines','PAID',163,'Rs. 190.00 for loan 371 marked paid on 2026-11-26','2026-12-15 09:27:39'),(114,'fines','PAID',173,'Rs. 80.00 for loan 505 marked paid on 2026-11-29','2026-12-15 09:27:39'),(115,'fines','PAID',154,'Rs. 10.00 for loan 518 marked paid on 2026-11-30','2026-12-15 09:27:39'),(116,'fines','PAID',171,'Rs. 150.00 for loan 605 marked paid on 2026-11-30','2026-12-15 09:27:39'),(117,'fines','PAID',165,'Rs. 150.00 for loan 571 marked paid on 2026-12-01','2026-12-15 09:27:39'),(118,'fines','PAID',167,'Rs. 55.00 for loan 519 marked paid on 2026-12-01','2026-12-15 09:27:39'),(119,'fines','PAID',161,'Rs. 20.00 for loan 530 marked paid on 2026-12-03','2026-12-15 09:27:39'),(120,'fines','PAID',175,'Rs. 65.00 for loan 535 marked paid on 2026-12-03','2026-12-15 09:27:39'),(121,'fines','PAID',178,'Rs. 150.00 for loan 640 marked paid on 2026-12-03','2026-12-15 09:27:39'),(122,'fines','PAID',157,'Rs. 60.00 for loan 484 marked paid on 2026-12-04','2026-12-15 09:27:39'),(123,'fines','PAID',181,'Rs. 35.00 for loan 584 marked paid on 2026-12-04','2026-12-15 09:27:39'),(124,'fines','PAID',185,'Rs. 75.00 for loan 554 marked paid on 2026-12-05','2026-12-15 09:27:39'),(125,'fines','PAID',164,'Rs. 60.00 for loan 506 marked paid on 2026-12-08','2026-12-15 09:27:39'),(126,'fines','PAID',172,'Rs. 150.00 for loan 616 marked paid on 2026-12-08','2026-12-15 09:27:39'),(127,'fines','PAID',186,'Rs. 25.00 for loan 613 marked paid on 2026-12-08','2026-12-15 09:27:39'),(128,'fines','PAID',189,'Rs. 20.00 for loan 623 marked paid on 2026-12-08','2026-12-15 09:27:39'),(129,'fines','PAID',169,'Rs. 35.00 for loan 542 marked paid on 2026-12-09','2026-12-15 09:27:39'),(130,'fines','PAID',174,'Rs. 55.00 for loan 536 marked paid on 2026-12-10','2026-12-15 09:27:39'),(131,'fines','PAID',198,'Rs. 80.00 for loan 575 marked paid on 2026-12-10','2026-12-15 09:27:39'),(132,'fines','PAID',168,'Rs. 45.00 for loan 528 marked paid on 2026-12-12','2026-12-15 09:27:39'),(133,'fines','PAID',182,'Rs. 30.00 for loan 592 marked paid on 2026-12-12','2026-12-15 09:27:39'),(134,'fines','PAID',183,'Rs. 150.00 for loan 627 marked paid on 2026-12-12','2026-12-15 09:27:39'),(135,'fines','PAID',197,'Rs. 160.00 for loan 498 marked paid on 2026-12-13','2026-12-15 09:27:39'),(136,'fines','PAID',200,'Rs. 150.00 for loan 678 marked paid on 2026-12-13','2026-12-15 09:27:39'),(137,'fines','PAID',170,'Rs. 10.00 for loan 570 marked paid on 2026-12-14','2026-12-15 09:27:39'),(138,'fines','PAID',196,'Rs. 210.00 for loan 443 marked paid on 2026-12-14','2026-12-15 09:27:39'),(139,'fines','PAID',199,'Rs. 25.00 for loan 641 marked paid on 2026-12-14','2026-12-15 09:27:39'),(140,'fines','PAID',202,'Rs. 70.00 for loan 600 marked paid on 2026-12-14','2026-12-15 09:27:39'),(141,'fines','PAID',205,'Rs. 155.00 for loan 529 marked paid on 2026-12-15','2026-12-15 09:27:39');
/*!40000 ALTER TABLE `audit_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `authors`
--

DROP TABLE IF EXISTS `authors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `authors` (
  `author_id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `nationality` varchar(50) DEFAULT NULL,
  `birth_year` smallint DEFAULT NULL,
  PRIMARY KEY (`author_id`),
  UNIQUE KEY `uq_author_name` (`first_name`,`last_name`),
  CONSTRAINT `chk_author_birth_year` CHECK (((`birth_year` is null) or (`birth_year` between 1000 and 2025))),
  CONSTRAINT `chk_author_names` CHECK (((trim(`first_name`) <> _utf8mb4'') and (trim(`last_name`) <> _utf8mb4'')))
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `authors`
--

LOCK TABLES `authors` WRITE;
/*!40000 ALTER TABLE `authors` DISABLE KEYS */;
INSERT INTO `authors` VALUES (1,'Chloe','Banerjee','French',1989),(2,'Hana','Banerjee','German',1942),(3,'Ishita','Banerjee','Italian',1958),(4,'Liam','Banerjee','Nigerian',1990),(5,'Pooja','Banerjee','German',1972),(6,'Rahul','Banerjee','Nigerian',1982),(7,'Kabir','Bose','French',1994),(8,'Arjun','Das','Japanese',NULL),(9,'Siddharth','Desai','German',1984),(10,'Zara','Desai','Nigerian',1972),(11,'Amara','Dubois','Japanese',1991),(12,'Nora','Dubois','American',1968),(13,'Nikhil','Fernandes','French',1971),(14,'Liam','Gupta',NULL,1958),(15,'Karan','Haddad','Indian',1981),(16,'Mateo','Joshi','Japanese',1940),(17,'Vihaan','Joshi','German',1978),(18,'Amara','Kim','French',1974),(19,'Hana','Kim','Indian',1970),(20,'Nora','Kim','Nigerian',1967),(21,'Siddharth','Kulkarni','Indian',1985),(22,'Maya','Larsen','Nigerian',1973),(23,'Samir','Larsen','German',1960),(24,'Dev','Mehta','British',1978),(25,'Ravi','Mehta','French',1979),(26,'Amara','Mendes','Japanese',1963),(27,'Elena','Mendes','Indian',1976),(28,'Karan','Mishra','Japanese',NULL),(29,'Meera','Mishra',NULL,1972),(30,'Sofia','Mueller','Japanese',1967),(31,'Priya','Novak','French',1970),(32,'Ishita','Okafor','Brazilian',1975),(33,'Kavya','Okafor','American',1962),(34,'Nikhil','Pillai',NULL,1940),(35,'Aisha','Reddy','French',1961),(36,'Rahul','Rossi','Brazilian',1970),(37,'Kabir','Silva','Indian',1992),(38,'Zara','Silva','British',1940),(39,'Daniel','Tanaka','French',1972),(40,'Chloe','Verma','Indian',1994);
/*!40000 ALTER TABLE `authors` ENABLE KEYS */;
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
  `barcode` varchar(20) NOT NULL,
  `copy_condition` enum('new','good','fair','damaged') NOT NULL DEFAULT 'new',
  `status` enum('available','on_loan','maintenance','lost') NOT NULL DEFAULT 'available',
  `shelf_location` varchar(20) DEFAULT NULL,
  `acquired_date` date NOT NULL DEFAULT (curdate()),
  PRIMARY KEY (`copy_id`),
  UNIQUE KEY `uq_book_copies_barcode` (`barcode`),
  KEY `idx_copies_book_status` (`book_id`,`status`),
  CONSTRAINT `fk_copies_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_copies_barcode` CHECK (regexp_like(`barcode`,_utf8mb4'^[A-Z0-9-]{4,20}$'))
) ENGINE=InnoDB AUTO_INCREMENT=262 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book_copies`
--

LOCK TABLES `book_copies` WRITE;
/*!40000 ALTER TABLE `book_copies` DISABLE KEYS */;
INSERT INTO `book_copies` VALUES (1,1,'LIB-0001-01','fair','on_loan','SCI-04','2023-05-10'),(2,1,'LIB-0001-02','good','on_loan','SCI-03','2023-04-24'),(3,2,'LIB-0002-01','good','available','POE-04','2024-06-07'),(4,2,'LIB-0002-02','good','on_loan','POE-02','2024-03-22'),(5,3,'LIB-0003-01','good','on_loan','SCI-03','2024-05-24'),(6,4,'LIB-0004-01','good','available','CHI-02','2024-11-04'),(7,4,'LIB-0004-02','good','available','CHI-07','2024-08-02'),(8,5,'LIB-0005-01','fair','available','TEC-04','2024-09-21'),(9,6,'LIB-0006-01','fair','available','POE-05','2023-10-24'),(10,6,'LIB-0006-02','fair','available','POE-12','2024-04-28'),(11,7,'LIB-0007-01','fair','available','SCI-11','2024-12-21'),(12,7,'LIB-0007-02','good','on_loan','SCI-03','2023-11-04'),(13,8,'LIB-0008-01','good','on_loan','GEN-11','2024-12-04'),(14,8,'LIB-0008-02','good','lost','GEN-07','2024-12-23'),(15,9,'LIB-0009-01','good','available','POE-08','2024-08-01'),(16,9,'LIB-0009-02','fair','available','POE-11','2024-11-28'),(17,10,'LIB-0010-01','fair','on_loan','CHI-07','2024-08-04'),(18,11,'LIB-0011-01','good','on_loan','GEN-12','2023-04-17'),(19,12,'LIB-0012-01','fair','available','FAN-04','2024-12-16'),(20,12,'LIB-0012-02','good','available','FAN-06','2023-09-11'),(21,13,'LIB-0013-01','good','on_loan','SCI-11','2024-03-13'),(22,13,'LIB-0013-02','good','lost','SCI-10','2023-06-21'),(23,14,'LIB-0014-01','good','on_loan','BIO-07','2024-01-01'),(24,15,'LIB-0015-01','good','available','FAN-12','2024-11-12'),(25,16,'LIB-0016-01','fair','available','FIC-05','2023-12-13'),(26,16,'LIB-0016-02','fair','available','FIC-08','2023-04-06'),(27,17,'LIB-0017-01','good','available','FAN-04','2023-08-21'),(28,18,'LIB-0018-01','good','available','MYS-06','2023-11-21'),(29,18,'LIB-0018-02','good','available','MYS-05','2024-09-21'),(30,19,'LIB-0019-01','good','available','GEN-04','2024-05-23'),(31,20,'LIB-0020-01','fair','available','BIO-11','2024-03-16'),(32,20,'LIB-0020-02','good','available','BIO-05','2023-06-08'),(33,21,'LIB-0021-01','good','on_loan','HIS-08','2024-07-20'),(34,21,'LIB-0021-02','fair','on_loan','HIS-06','2023-03-10'),(35,21,'LIB-0021-03','fair','on_loan','HIS-02','2024-10-11'),(36,22,'LIB-0022-01','good','on_loan','POE-06','2023-11-19'),(37,22,'LIB-0022-02','good','available','POE-01','2023-04-03'),(38,22,'LIB-0022-03','good','available','POE-10','2024-02-19'),(39,23,'LIB-0023-01','good','on_loan','MYS-08','2023-06-26'),(40,24,'LIB-0024-01','good','available','FAN-03','2024-10-23'),(41,25,'LIB-0025-01','fair','available','CHI-09','2023-11-27'),(42,25,'LIB-0025-02','good','available','CHI-08','2024-12-07'),(43,26,'LIB-0026-01','good','available','MYS-02','2024-09-04'),(44,26,'LIB-0026-02','good','available','MYS-04','2024-03-16'),(45,27,'LIB-0027-01','good','available','FAN-08','2023-03-23'),(46,27,'LIB-0027-02','good','on_loan','FAN-08','2024-03-18'),(47,28,'LIB-0028-01','fair','on_loan','HIS-06','2023-08-23'),(48,28,'LIB-0028-02','good','available','HIS-05','2024-08-12'),(49,29,'LIB-0029-01','good','available','TEC-11','2023-06-21'),(50,29,'LIB-0029-02','good','on_loan','TEC-10','2023-01-22'),(51,30,'LIB-0030-01','good','on_loan','SEL-09','2024-08-16'),(52,30,'LIB-0030-02','fair','available','SEL-04','2023-12-14'),(53,30,'LIB-0030-03','new','on_loan','SEL-02','2023-11-12'),(54,31,'LIB-0031-01','good','on_loan','FIC-07','2023-06-14'),(55,31,'LIB-0031-02','good','available','FIC-01','2024-05-10'),(56,32,'LIB-0032-01','good','available','ROM-06','2024-09-09'),(57,32,'LIB-0032-02','good','available','ROM-11','2024-08-26'),(58,33,'LIB-0033-01','fair','available','BIO-12','2023-05-05'),(59,34,'LIB-0034-01','fair','available','FIC-07','2023-12-18'),(60,34,'LIB-0034-02','good','available','FIC-10','2024-01-13'),(61,35,'LIB-0035-01','new','maintenance','TEC-04','2023-08-20'),(62,35,'LIB-0035-02','good','available','TEC-09','2023-10-13'),(63,36,'LIB-0036-01','good','available','MYS-01','2023-11-21'),(64,36,'LIB-0036-02','good','available','MYS-03','2024-02-22'),(65,37,'LIB-0037-01','good','available','MYS-02','2023-11-01'),(66,38,'LIB-0038-01','good','on_loan','SCI-09','2023-12-09'),(67,38,'LIB-0038-02','fair','available','SCI-07','2024-01-11'),(68,39,'LIB-0039-01','good','on_loan','ROM-10','2023-09-02'),(69,40,'LIB-0040-01','good','available','SCI-12','2024-07-15'),(70,40,'LIB-0040-02','good','available','SCI-11','2023-07-20'),(71,40,'LIB-0040-03','fair','available','SCI-07','2023-09-04'),(72,41,'LIB-0041-01','good','on_loan','FIC-03','2024-11-01'),(73,42,'LIB-0042-01','fair','available','SCI-11','2023-02-28'),(74,42,'LIB-0042-02','good','available','SCI-02','2023-03-16'),(75,43,'LIB-0043-01','good','on_loan','ROM-12','2023-12-06'),(76,44,'LIB-0044-01','good','available','TEC-12','2024-12-28'),(77,44,'LIB-0044-02','good','available','TEC-02','2023-05-21'),(78,44,'LIB-0044-03','new','lost','TEC-11','2024-05-02'),(79,44,'LIB-0044-04','fair','available','TEC-01','2023-01-21'),(80,45,'LIB-0045-01','good','available','TEC-05','2023-05-24'),(81,45,'LIB-0045-02','good','available','TEC-10','2023-01-11'),(82,45,'LIB-0045-03','good','available','TEC-12','2024-08-16'),(83,46,'LIB-0046-01','fair','available','CHI-06','2023-11-06'),(84,46,'LIB-0046-02','fair','available','CHI-07','2024-08-09'),(85,46,'LIB-0046-03','good','available','CHI-05','2024-01-20'),(86,47,'LIB-0047-01','good','on_loan','MYS-12','2024-01-27'),(87,47,'LIB-0047-02','good','on_loan','MYS-05','2023-10-14'),(88,47,'LIB-0047-03','good','on_loan','MYS-07','2023-11-13'),(89,47,'LIB-0047-04','new','maintenance','MYS-05','2023-12-01'),(90,48,'LIB-0048-01','good','on_loan','BIO-03','2024-10-27'),(91,48,'LIB-0048-02','good','available','BIO-03','2023-10-05'),(92,49,'LIB-0049-01','good','on_loan','ROM-09','2024-02-18'),(93,49,'LIB-0049-02','good','available','ROM-04','2024-12-08'),(94,50,'LIB-0050-01','good','available','TEC-07','2023-08-23'),(95,50,'LIB-0050-02','good','available','TEC-10','2023-01-26'),(96,51,'LIB-0051-01','good','on_loan','HIS-06','2023-02-08'),(97,51,'LIB-0051-02','good','available','HIS-09','2024-05-27'),(98,52,'LIB-0052-01','good','available','TEC-10','2024-04-07'),(99,52,'LIB-0052-02','good','available','TEC-02','2023-03-26'),(100,53,'LIB-0053-01','good','available','FIC-10','2024-06-13'),(101,53,'LIB-0053-02','good','available','FIC-01','2023-08-12'),(102,53,'LIB-0053-03','good','available','FIC-11','2023-08-26'),(103,54,'LIB-0054-01','fair','on_loan','SCI-01','2024-06-09'),(104,55,'LIB-0055-01','good','available','SCI-01','2023-04-28'),(105,55,'LIB-0055-02','good','available','SCI-10','2024-04-09'),(106,56,'LIB-0056-01','good','available','HIS-02','2024-08-25'),(107,56,'LIB-0056-02','good','available','HIS-01','2023-06-07'),(108,56,'LIB-0056-03','fair','available','HIS-02','2023-01-02'),(109,56,'LIB-0056-04','good','available','HIS-06','2023-12-15'),(110,57,'LIB-0057-01','good','available','SCI-11','2023-07-04'),(111,57,'LIB-0057-02','good','available','SCI-06','2023-10-08'),(112,58,'LIB-0058-01','good','available','MYS-08','2024-03-12'),(113,58,'LIB-0058-02','good','available','MYS-04','2023-03-02'),(114,59,'LIB-0059-01','fair','available','SCI-09','2024-01-27'),(115,59,'LIB-0059-02','good','on_loan','SCI-09','2023-12-24'),(116,59,'LIB-0059-03','good','available','SCI-02','2024-03-11'),(117,59,'LIB-0059-04','good','available','SCI-11','2023-12-10'),(118,60,'LIB-0060-01','good','available','POE-02','2024-08-11'),(119,60,'LIB-0060-02','fair','available','POE-07','2024-02-12'),(120,61,'LIB-0061-01','fair','available','FIC-04','2023-03-22'),(121,61,'LIB-0061-02','good','available','FIC-12','2023-04-26'),(122,62,'LIB-0062-01','good','on_loan','BIO-10','2023-06-24'),(123,63,'LIB-0063-01','good','on_loan','SEL-07','2024-01-21'),(124,64,'LIB-0064-01','good','available','MYS-04','2024-08-04'),(125,65,'LIB-0065-01','good','on_loan','POE-04','2023-12-02'),(126,65,'LIB-0065-02','good','available','POE-08','2023-09-05'),(127,66,'LIB-0066-01','good','available','SCI-07','2023-07-08'),(128,66,'LIB-0066-02','good','available','SCI-05','2023-10-27'),(129,67,'LIB-0067-01','good','available','TEC-08','2023-02-11'),(130,67,'LIB-0067-02','fair','available','TEC-02','2024-03-17'),(131,68,'LIB-0068-01','good','on_loan','MYS-08','2023-05-04'),(132,69,'LIB-0069-01','good','available','CHI-07','2023-05-08'),(133,69,'LIB-0069-02','good','available','CHI-07','2023-05-14'),(134,70,'LIB-0070-01','good','available','HIS-05','2023-03-21'),(135,70,'LIB-0070-02','good','available','HIS-09','2023-06-17'),(136,70,'LIB-0070-03','good','available','HIS-01','2023-09-10'),(137,71,'LIB-0071-01','good','on_loan','SCI-07','2024-04-09'),(138,72,'LIB-0072-01','good','available','SCI-09','2023-04-23'),(139,72,'LIB-0072-02','fair','available','SCI-10','2023-02-27'),(140,73,'LIB-0073-01','good','available','SCI-03','2024-04-05'),(141,74,'LIB-0074-01','good','on_loan','GEN-05','2023-04-01'),(142,74,'LIB-0074-02','good','on_loan','GEN-12','2023-09-14'),(143,75,'LIB-0075-01','good','available','FIC-06','2023-06-10'),(144,75,'LIB-0075-02','good','available','FIC-01','2024-07-25'),(145,75,'LIB-0075-03','new','available','FIC-11','2024-05-08'),(146,76,'LIB-0076-01','good','available','BIO-03','2024-12-12'),(147,77,'LIB-0077-01','good','on_loan','SEL-09','2023-08-17'),(148,77,'LIB-0077-02','good','available','SEL-06','2023-12-08'),(149,78,'LIB-0078-01','good','available','BIO-07','2024-10-25'),(150,78,'LIB-0078-02','new','lost','BIO-02','2023-12-16'),(151,78,'LIB-0078-03','good','available','BIO-01','2024-09-26'),(152,79,'LIB-0079-01','good','available','MYS-02','2023-04-20'),(153,79,'LIB-0079-02','good','available','MYS-02','2023-05-09'),(154,80,'LIB-0080-01','good','on_loan','SCI-02','2023-12-24'),(155,80,'LIB-0080-02','fair','available','SCI-01','2023-10-21'),(156,81,'LIB-0081-01','fair','available','SCI-08','2023-02-12'),(157,81,'LIB-0081-02','good','available','SCI-03','2023-01-09'),(158,82,'LIB-0082-01','fair','on_loan','MYS-09','2024-05-04'),(159,83,'LIB-0083-01','good','available','MYS-09','2024-10-08'),(160,84,'LIB-0084-01','good','on_loan','GEN-10','2023-08-24'),(161,84,'LIB-0084-02','fair','available','GEN-01','2024-11-13'),(162,84,'LIB-0084-03','fair','available','GEN-10','2024-09-02'),(163,85,'LIB-0085-01','good','on_loan','FAN-06','2023-07-08'),(164,85,'LIB-0085-02','good','available','FAN-07','2024-10-26'),(165,86,'LIB-0086-01','new','on_loan','FAN-09','2024-01-11'),(166,86,'LIB-0086-02','good','available','FAN-06','2023-04-28'),(167,86,'LIB-0086-03','good','available','FAN-11','2024-01-12'),(168,86,'LIB-0086-04','good','available','FAN-03','2023-02-11'),(169,87,'LIB-0087-01','good','on_loan','BIO-03','2023-07-13'),(170,87,'LIB-0087-02','good','on_loan','BIO-01','2024-01-02'),(171,88,'LIB-0088-01','good','available','FAN-10','2024-05-21'),(172,88,'LIB-0088-02','fair','available','FAN-02','2023-05-04'),(173,88,'LIB-0088-03','good','available','FAN-04','2023-01-10'),(174,89,'LIB-0089-01','good','on_loan','SCI-03','2024-02-02'),(175,90,'LIB-0090-01','good','available','HIS-08','2024-10-18'),(176,90,'LIB-0090-02','fair','available','HIS-02','2023-09-05'),(177,91,'LIB-0091-01','good','lost','FAN-05','2024-05-08'),(178,91,'LIB-0091-02','fair','available','FAN-09','2023-05-27'),(179,91,'LIB-0091-03','good','available','FAN-12','2024-10-08'),(180,92,'LIB-0092-01','fair','available','POE-12','2023-06-15'),(181,92,'LIB-0092-02','good','available','POE-08','2024-08-27'),(182,92,'LIB-0092-03','good','available','POE-04','2024-06-08'),(183,93,'LIB-0093-01','fair','available','BIO-07','2024-01-12'),(184,94,'LIB-0094-01','good','available','SEL-09','2023-06-16'),(185,95,'LIB-0095-01','good','lost','CHI-01','2023-01-06'),(186,95,'LIB-0095-02','good','available','CHI-06','2023-08-22'),(187,96,'LIB-0096-01','good','available','MYS-06','2024-12-25'),(188,97,'LIB-0097-01','good','on_loan','CHI-12','2023-03-14'),(189,98,'LIB-0098-01','good','available','FAN-11','2024-04-20'),(190,98,'LIB-0098-02','good','available','FAN-02','2024-12-28'),(191,99,'LIB-0099-01','good','on_loan','FIC-11','2024-12-21'),(192,99,'LIB-0099-02','fair','available','FIC-02','2023-01-14'),(193,99,'LIB-0099-03','fair','available','FIC-07','2023-10-05'),(194,100,'LIB-0100-01','good','on_loan','HIS-10','2024-02-13'),(195,100,'LIB-0100-02','good','available','HIS-08','2024-05-24'),(196,101,'LIB-0101-01','good','available','SCI-09','2024-09-20'),(197,101,'LIB-0101-02','good','available','SCI-06','2024-01-26'),(198,102,'LIB-0102-01','fair','available','FAN-08','2024-05-06'),(199,102,'LIB-0102-02','fair','available','FAN-07','2024-10-13'),(200,102,'LIB-0102-03','good','on_loan','FAN-06','2023-06-27'),(201,103,'LIB-0103-01','good','lost','FAN-04','2023-07-01'),(202,103,'LIB-0103-02','good','available','FAN-05','2023-10-16'),(203,104,'LIB-0104-01','good','available','SCI-10','2024-07-17'),(204,104,'LIB-0104-02','good','available','SCI-08','2024-06-02'),(205,105,'LIB-0105-01','fair','available','MYS-01','2024-11-03'),(206,105,'LIB-0105-02','good','on_loan','MYS-07','2023-06-17'),(207,106,'LIB-0106-01','good','available','MYS-07','2023-08-13'),(208,106,'LIB-0106-02','fair','available','MYS-10','2024-06-23'),(209,107,'LIB-0107-01','good','available','POE-06','2023-06-12'),(210,107,'LIB-0107-02','good','available','POE-09','2023-03-04'),(211,108,'LIB-0108-01','good','on_loan','SCI-06','2024-09-14'),(212,108,'LIB-0108-02','fair','on_loan','SCI-05','2023-09-07'),(213,108,'LIB-0108-03','fair','available','SCI-03','2023-01-21'),(214,109,'LIB-0109-01','good','on_loan','BIO-10','2023-11-21'),(215,109,'LIB-0109-02','good','on_loan','BIO-07','2023-01-26'),(216,110,'LIB-0110-01','fair','available','MYS-07','2023-02-19'),(217,111,'LIB-0111-01','fair','on_loan','CHI-03','2023-08-25'),(218,112,'LIB-0112-01','good','on_loan','POE-09','2024-09-05'),(219,112,'LIB-0112-02','fair','available','POE-10','2023-02-05'),(220,113,'LIB-0113-01','good','available','POE-02','2023-02-06'),(221,114,'LIB-0114-01','good','available','MYS-10','2024-07-26'),(222,114,'LIB-0114-02','good','available','MYS-01','2023-11-25'),(223,114,'LIB-0114-03','fair','available','MYS-12','2024-04-12'),(224,114,'LIB-0114-04','good','available','MYS-01','2024-05-21'),(225,115,'LIB-0115-01','good','available','SEL-04','2023-08-20'),(226,116,'LIB-0116-01','fair','available','SCI-07','2023-10-25'),(227,116,'LIB-0116-02','good','on_loan','SCI-01','2023-10-08'),(228,117,'LIB-0117-01','good','on_loan','SEL-10','2023-03-11'),(229,118,'LIB-0118-01','good','available','SEL-07','2024-10-09'),(230,119,'LIB-0119-01','fair','available','ROM-04','2024-11-13'),(231,119,'LIB-0119-02','good','on_loan','ROM-05','2023-07-23'),(232,119,'LIB-0119-03','fair','available','ROM-04','2024-02-06'),(233,119,'LIB-0119-04','fair','available','ROM-07','2023-03-01'),(234,120,'LIB-0120-01','good','on_loan','FIC-09','2024-06-04'),(235,120,'LIB-0120-02','good','on_loan','FIC-07','2024-06-13'),(236,120,'LIB-0120-03','good','on_loan','FIC-07','2023-06-18'),(237,120,'LIB-0120-04','good','on_loan','FIC-04','2023-08-10');
/*!40000 ALTER TABLE `book_copies` ENABLE KEYS */;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_copies_after_insert` AFTER INSERT ON `book_copies` FOR EACH ROW BEGIN
    UPDATE books
       SET total_copies     = total_copies + 1,
           available_copies = available_copies + (NEW.status = 'available')
     WHERE book_id = NEW.book_id;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_copies_before_update` BEFORE UPDATE ON `book_copies` FOR EACH ROW BEGIN
    IF OLD.status = 'on_loan' AND NEW.status <> 'on_loan'
       AND EXISTS (SELECT 1 FROM loans WHERE copy_id = OLD.copy_id AND status = 'active') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'This copy is on an active loan. Record a return instead.';
    END IF;
    IF NEW.book_id <> OLD.book_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A copy cannot be moved to a different book.';
    END IF;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_copies_after_update` AFTER UPDATE ON `book_copies` FOR EACH ROW BEGIN
    IF (NEW.status = 'available') <> (OLD.status = 'available') THEN
        UPDATE books
           SET available_copies = available_copies
                                  + (NEW.status = 'available') - (OLD.status = 'available')
         WHERE book_id = NEW.book_id;
    END IF;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_copies_after_delete` AFTER DELETE ON `book_copies` FOR EACH ROW BEGIN
    UPDATE books
       SET total_copies     = total_copies - 1,
           available_copies = available_copies - (OLD.status = 'available')
     WHERE book_id = OLD.book_id;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `books`
--

DROP TABLE IF EXISTS `books`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `books` (
  `book_id` int NOT NULL AUTO_INCREMENT,
  `isbn` char(13) NOT NULL,
  `title` varchar(200) NOT NULL,
  `author_id` int NOT NULL,
  `genre` varchar(40) NOT NULL DEFAULT 'General',
  `publisher` varchar(100) DEFAULT NULL,
  `publish_year` smallint DEFAULT NULL,
  `total_copies` int NOT NULL DEFAULT '0',
  `available_copies` int NOT NULL DEFAULT '0',
  `added_on` date NOT NULL DEFAULT (curdate()),
  PRIMARY KEY (`book_id`),
  UNIQUE KEY `uq_books_isbn` (`isbn`),
  KEY `fk_books_author` (`author_id`),
  KEY `idx_books_title` (`title`),
  KEY `idx_books_genre` (`genre`),
  CONSTRAINT `fk_books_author` FOREIGN KEY (`author_id`) REFERENCES `authors` (`author_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_books_copies` CHECK (((`total_copies` >= 0) and (`available_copies` between 0 and `total_copies`))),
  CONSTRAINT `chk_books_isbn` CHECK (regexp_like(`isbn`,_utf8mb4'^97[89][0-9]{10}$')),
  CONSTRAINT `chk_books_publish_year` CHECK (((`publish_year` is null) or (`publish_year` between 1450 and 2100))),
  CONSTRAINT `chk_books_title` CHECK ((trim(`title`) <> _utf8mb4''))
) ENGINE=InnoDB AUTO_INCREMENT=139 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `books`
--

LOCK TABLES `books` WRITE;
/*!40000 ALTER TABLE `books` DISABLE KEYS */;
INSERT INTO `books` VALUES (1,'9794668631669','The Lost City',10,'Science','Meridian House',2023,2,0,'2023-01-01'),(2,'9780807370285','Last Monsoon',15,'Poetry','Summit Academic',1993,2,1,'2023-01-01'),(3,'9794864390612','The Distant Horizon',29,'Science Fiction','Summit Academic',2004,1,0,'2023-01-01'),(4,'9788341908230','The Little Algorithm',29,'Children','Crescent Publications',2025,2,2,'2023-01-01'),(5,'9785860214583','A Lost Voyage',6,'Technology','Blue Pine Publishing',1991,1,1,'2023-01-01'),(6,'9794148818139','Notes from the Algorithm',33,'Poetry','Summit Academic',2007,2,2,'2023-01-01'),(7,'9787827608213','A Midnight Archive',4,'Science Fiction','Crescent Publications',2025,2,1,'2023-01-01'),(8,'9786385607393','The Endless Mountain',18,'General','Orchid & Oak',1997,2,0,'2023-01-01'),(9,'9796832660758','A Hidden Lantern',34,'Poetry','Summit Academic',2022,2,2,'2023-01-01'),(10,'9784331791431','A Midnight Harbour',3,'Children','Orchid & Oak',2002,1,0,'2023-01-01'),(11,'9792014613383','The Secret Kingdom: A Novel',2,'General','Lotus Press',2005,1,0,'2023-01-01'),(12,'9788347285564','The Burning Lantern',19,'Fantasy',NULL,2019,2,2,'2023-01-01'),(13,'9794914524417','The Golden Garden',2,'Science','Crescent Publications',2001,2,0,'2023-01-01'),(14,'9799677204125','The Midnight City: A Novel',26,'Biography','Meridian House',2002,1,0,'2023-01-01'),(15,'9794419303999','Notes from the Circuit',40,'Fantasy','Harbor Lane Press',2025,1,1,'2023-01-01'),(16,'9790283166326','The Garden of Signal',5,'Fiction','Meridian House',2016,2,2,'2023-01-01'),(17,'9795893059778','The Forgotten Signal',26,'Fantasy','Lotus Press',2025,1,1,'2023-01-01'),(18,'9787360872430','Beyond the Distant Theorem',39,'Mystery','Harbor Lane Press',2002,2,2,'2023-01-01'),(19,'9795062048428','The Distant Monsoon: A Novel',40,'General','Riverstone Books',2024,1,1,'2023-01-01'),(20,'9798364032010','A Paper Circuit',28,'Biography','Northwind Books',2013,2,2,'2023-01-01'),(21,'9786708878530','Beyond the Secret River',17,'History','Crescent Publications',1996,3,0,'2023-01-01'),(22,'9797042476139','A Glass Garden',14,'Poetry','Northwind Books',2001,3,2,'2023-01-01'),(23,'9786354011527','The Lost Archive',33,'Mystery','Crescent Publications',1991,1,0,'2023-01-01'),(24,'9789889042165','Hidden Horizon',9,'Fantasy','Northwind Books',1989,1,1,'2023-01-01'),(25,'9786082445601','The Golden Voyage',13,'Children','Summit Academic',2014,2,2,'2023-01-01'),(26,'9788075678171','A Lost Theorem',1,'Mystery','Silverleaf Media',2009,2,2,'2023-01-01'),(27,'9780442248529','Monsoon Monsoon',33,'Fantasy','Blue Pine Publishing',1996,2,1,'2023-01-01'),(28,'9785278120612','The Broken Century',21,'History','Crescent Publications',2021,2,1,'2023-01-01'),(29,'9796351676827','The Algorithm of Monsoon',25,'Technology','Riverstone Books',2014,2,1,'2023-01-01'),(30,'9797992298362','Notes from the Empire',23,'Self-Help','Harbor Lane Press',2014,3,1,'2023-01-01'),(31,'9792637167157','The Endless River: A Novel',7,'Fiction','Blue Pine Publishing',2022,2,1,'2023-01-01'),(32,'9797510626141','The Kingdom of Circuit',19,'Romance','Summit Academic',2000,2,2,'2023-01-01'),(33,'9785769908545','The Library of Signal',35,'Biography','Orchid & Oak',2014,1,1,'2023-01-01'),(34,'9788051543820','Forgotten Monsoon',16,'Fiction','Riverstone Books',NULL,2,2,'2023-01-01'),(35,'9781564644039','Practical River Design',15,'Technology','Lotus Press',1989,2,1,'2023-01-01'),(36,'9781025490922','A Golden Horizon',17,'Mystery',NULL,2017,2,2,'2023-01-01'),(37,'9787085386717','Notes from the Voyage',5,'Mystery','Lotus Press',1985,1,1,'2023-01-01'),(38,'9789539182760','Understanding the City',8,'Science','Northwind Books',2011,2,1,'2023-01-01'),(39,'9786538453556','Distant Garden',33,'Romance','Orchid & Oak',2020,1,0,'2023-01-01'),(40,'9784262837093','The Paper Library',10,'Science Fiction','Lotus Press',2009,3,3,'2023-01-01'),(41,'9795611410829','A Burning Orchard',5,'Fiction','Harbor Lane Press',2021,1,0,'2023-01-01'),(42,'9799415771889','The Forgotten Mountain',5,'Science Fiction','Harbor Lane Press',2014,2,2,'2023-01-01'),(43,'9787425657989','The Broken City',32,'Romance','Orchid & Oak',1991,1,0,'2023-01-01'),(44,'9795521824884','Building the Paper Letters',34,'Technology','Northwind Books',2023,4,3,'2023-01-01'),(45,'9786450114597','Beyond the Lost Empire',38,'Technology','Crescent Publications',1987,3,3,'2023-01-01'),(46,'9784013761561','Notes from the City',17,'Children','Lotus Press',2008,3,3,'2023-01-01'),(47,'9799996179784','The Distant Archive: A Novel',7,'Mystery',NULL,2016,4,0,'2023-01-01'),(48,'9795263097652','The Life of Karan Pillai',19,'Biography','Blue Pine Publishing',2018,2,1,'2023-01-01'),(49,'9781532771866','The Lost Monsoon',37,'Romance','Northwind Books',1986,2,1,'2023-01-01'),(50,'9786128400199','The Silent Library: A Novel',39,'Technology','Northwind Books',2006,2,2,'2023-01-01'),(51,'9781901879162','The Paper Letters: A Novel',28,'History','Orchid & Oak',2024,2,1,'2023-01-01'),(52,'9788327174512','Building the Silent Signal',36,'Technology','Meridian House',2005,2,2,'2023-01-01'),(53,'9796882811261','Beyond the Lost Theorem',40,'Fiction','Summit Academic',2001,3,3,'2023-01-01'),(54,'9798525802575','A Last Voyage',23,'Science','Orchid & Oak',2019,1,0,'2023-01-01'),(55,'9798820396229','The Harbour of Empire',20,'Science','Riverstone Books',2025,2,2,'2023-01-01'),(56,'9789474781820','Quiet City',36,'History','Silverleaf Media',2010,4,4,'2023-01-01'),(57,'9794975332570','Broken Compass',17,'Science Fiction','Riverstone Books',1993,2,2,'2023-01-01'),(58,'9783349677041','The Lost Algorithm: A Novel',38,'Mystery','Northwind Books',2025,2,2,'2023-01-01'),(59,'9789844278202','Silent Mountain',34,'Science Fiction','Blue Pine Publishing',2002,4,3,'2023-01-01'),(60,'9788640894876','The Iron Empire: A Novel',38,'Poetry','Crescent Publications',2001,2,2,'2023-01-01'),(61,'9793305703042','Beyond the Golden Circuit',39,'Fiction','Summit Academic',2015,2,2,'2023-01-01'),(62,'9794323167779','Last Circuit',16,'Biography','Blue Pine Publishing',1990,1,0,'2023-01-01'),(63,'9791861340695','Beyond the Iron Kingdom',25,'Self-Help','Crescent Publications',1999,1,0,'2023-01-01'),(64,'9787819596108','The Electric Harbour: A Novel',17,'Mystery','Lotus Press',1992,1,1,'2023-01-01'),(65,'9799650565472','The Horizon of Harbour',2,'Poetry','Harbor Lane Press',2011,2,1,'2023-01-01'),(66,'9798939494823','A Glass Theorem',24,'Science Fiction','Silverleaf Media',1991,2,2,'2023-01-01'),(67,'9796351102036','The Golden Harbour: A Novel',29,'Technology','Meridian House',1987,2,2,'2023-01-01'),(68,'9787002238693','Golden Compass',27,'Mystery','Riverstone Books',2006,1,0,'2023-01-01'),(69,'9784385817620','Pip and the Midnight Library',25,'Children','Blue Pine Publishing',2017,2,2,'2023-01-01'),(70,'9789871120987','The Burning Theorem',14,'History','Blue Pine Publishing',2011,3,3,'2023-01-01'),(71,'9783283856427','Beyond the Glass Kingdom',33,'Science','Northwind Books',1986,1,0,'2023-01-01'),(72,'9791642524771','Notes from the Archive',11,'Science Fiction','Silverleaf Media',2014,2,2,'2023-01-01'),(73,'9796135161990','The Physics of Voyages',6,'Science','Harbor Lane Press',2012,1,1,'2023-01-01'),(74,'9784121430496','Notes from the Garden',20,'General','Orchid & Oak',2001,2,0,'2023-01-01'),(75,'9788010005208','Wandering Kingdom',3,'Fiction','Orchid & Oak',1988,3,3,'2023-01-01'),(76,'9797252189904','Pooja Silva: A Memoir',15,'Biography','Meridian House',1995,1,1,'2023-01-01'),(77,'9781009897600','Notes from the Theorem',3,'Self-Help','Blue Pine Publishing',2017,2,1,'2023-01-01'),(78,'9798771099644','Crimson Compass',6,'Biography','Silverleaf Media',2010,3,2,'2023-01-01'),(79,'9794480594982','The Orchard of Empire',20,'Mystery','Crescent Publications',2008,2,2,'2023-01-01'),(80,'9795058077784','The Broken City: A Novel',40,'Science Fiction','Silverleaf Media',2007,2,1,'2023-01-01'),(81,'9781895579901','Understanding the Signal',27,'Science','Harbor Lane Press',2023,2,2,'2023-01-01'),(82,'9793667471474','The Forgotten Theorem',32,'Mystery','Blue Pine Publishing',1999,1,0,'2023-01-01'),(83,'9791327440433','Quiet Horizon',20,'Mystery',NULL,2011,1,1,'2023-01-01'),(84,'9789241968980','The Golden Habit',37,'General','Northwind Books',1986,3,2,'2023-01-01'),(85,'9796450604547','Beyond the Burning Harbour',8,'Fantasy','Silverleaf Media',2011,2,1,'2023-01-01'),(86,'9782977057928','The Last Library',4,'Fantasy','Riverstone Books',1995,4,3,'2023-01-01'),(87,'9787911357164','The Life of Saanvi Tanaka',36,'Biography','Orchid & Oak',2013,2,0,'2023-01-01'),(88,'9793478971330','A Midnight Monsoon',8,'Fantasy','Northwind Books',2007,3,3,'2023-01-01'),(89,'9793343701086','The Physics of Signals',13,'Science','Harbor Lane Press',1996,1,0,'2023-01-01'),(90,'9781634999243','The Electric Kingdom: A Novel',19,'History','Lotus Press',1986,2,2,'2023-01-01'),(91,'9782718615813','Beyond the Paper Kingdom',37,'Fantasy','Riverstone Books',2023,3,2,'2023-01-01'),(92,'9781423733690','The Hidden Empire: A Novel',30,'Poetry','Riverstone Books',NULL,3,3,'2023-01-01'),(93,'9795555974753','Beyond the Hidden Voyage',6,'Biography','Lotus Press',2016,1,1,'2023-01-01'),(94,'9795683068669','A Secret Lantern',23,'Self-Help','Harbor Lane Press',2000,1,1,'2023-01-01'),(95,'9794242764127','Pip and the Electric Empire',23,'Children','Orchid & Oak',2004,2,1,'2023-01-01'),(96,'9787138312946','Secret Archive',21,'Mystery','Northwind Books',2008,1,1,'2023-01-01'),(97,'9785165850981','Notes from the Signal',11,'Children','Summit Academic',1986,1,0,'2023-01-01'),(98,'9795013510066','A Crimson Library',32,'Fantasy','Orchid & Oak',1989,2,2,'2023-01-01'),(99,'9789128084581','A Glass Mountain',25,'Fiction','Lotus Press',1985,3,2,'2023-01-01'),(100,'9782911028595','A History of the Orchard',14,'History','Lotus Press',2012,2,1,'2023-01-01'),(101,'9793984886456','The Golden Lantern: A Novel',30,'Science Fiction','Meridian House',1996,2,2,'2023-01-01'),(102,'9793279264518','The Burning Lantern: A Novel',25,'Fantasy','Silverleaf Media',2013,3,2,'2023-01-01'),(103,'9792643662820','A Glass Kingdom',28,'Fantasy','Lotus Press',2024,2,1,'2023-01-01'),(104,'9795142038172','Understanding the Compass',22,'Science','Lotus Press',NULL,2,2,'2023-01-01'),(105,'9782386378775','The Crimson Horizon: A Novel',27,'Mystery','Lotus Press',2003,2,1,'2023-01-01'),(106,'9790496570965','Monsoon Lantern',31,'Mystery','Harbor Lane Press',2012,2,2,'2023-01-01'),(107,'9787485148106','The Monsoon of Empire',8,'Poetry','Meridian House',2000,2,2,'2023-01-01'),(108,'9791330175681','A Paper Mountain',18,'Science Fiction','Lotus Press',2007,3,1,'2023-01-01'),(109,'9784497660855','The Glass Algorithm',11,'Biography','Harbor Lane Press',1991,2,0,'2023-01-01'),(110,'9783022502158','A Quiet Compass',12,'Mystery','Lotus Press',2008,1,1,'2023-01-01'),(111,'9795219803344','A Quiet Circuit',27,'Children','Meridian House',2005,1,0,'2023-01-01'),(112,'9793256885576','A Last Kingdom',27,'Poetry','Harbor Lane Press',1996,2,1,'2023-01-01'),(113,'9793228088646','Electric Harbour',1,'Poetry','Meridian House',1986,1,1,'2023-01-01'),(114,'9798046587302','The Last Theorem: A Novel',11,'Mystery','Silverleaf Media',1994,4,4,'2023-01-01'),(115,'9784056135756','A Forgotten Harbour',3,'Self-Help','Crescent Publications',2022,1,1,'2023-01-01'),(116,'9784503784957','Notes from the Orchard',35,'Science','Summit Academic',1997,2,1,'2023-01-01'),(117,'9787967268353','Beyond the Electric River',3,'Self-Help','Summit Academic',1990,1,0,'2023-01-01'),(118,'9799276709403','A Hidden City',16,'Self-Help','Summit Academic',2006,1,1,'2023-01-01'),(119,'9796810670908','An Electric Compass',13,'Romance','Blue Pine Publishing',2015,4,3,'2023-01-01'),(120,'9790415178012','Notes from the Monsoon',9,'Fiction','Meridian House',2025,4,0,'2023-01-01');
/*!40000 ALTER TABLE `books` ENABLE KEYS */;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_books_after_delete` AFTER DELETE ON `books` FOR EACH ROW BEGIN
    INSERT INTO audit_log (table_name, action, record_id, details)
    VALUES ('books', 'DELETE', OLD.book_id, CONCAT(OLD.isbn, ' - ', OLD.title));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `fines`
--

DROP TABLE IF EXISTS `fines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fines` (
  `fine_id` int NOT NULL AUTO_INCREMENT,
  `loan_id` int NOT NULL,
  `member_id` int NOT NULL,
  `fine_type` enum('overdue','damage','lost') NOT NULL DEFAULT 'overdue',
  `days_overdue` int NOT NULL DEFAULT '0',
  `amount` decimal(8,2) NOT NULL,
  `issued_date` date NOT NULL DEFAULT (curdate()),
  `status` enum('unpaid','paid','waived') NOT NULL DEFAULT 'unpaid',
  `paid_date` date DEFAULT NULL,
  PRIMARY KEY (`fine_id`),
  UNIQUE KEY `uq_fines_loan_type` (`loan_id`,`fine_type`),
  KEY `idx_fines_member_status` (`member_id`,`status`),
  CONSTRAINT `fk_fines_loan` FOREIGN KEY (`loan_id`) REFERENCES `loans` (`loan_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_fines_member` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_fines_amount` CHECK ((`amount` > 0)),
  CONSTRAINT `chk_fines_days` CHECK ((`days_overdue` >= 0)),
  CONSTRAINT `chk_fines_payment` CHECK ((((`status` = _utf8mb4'unpaid') and (`paid_date` is null)) or ((`status` <> _utf8mb4'unpaid') and (`paid_date` is not null) and (`paid_date` >= `issued_date`))))
) ENGINE=InnoDB AUTO_INCREMENT=212 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fines`
--

LOCK TABLES `fines` WRITE;
/*!40000 ALTER TABLE `fines` DISABLE KEYS */;
INSERT INTO `fines` VALUES (1,11,19,'overdue',2,10.00,'2026-08-04','paid','2026-08-23'),(2,13,53,'overdue',2,10.00,'2026-08-04','paid','2026-08-08'),(3,13,53,'lost',0,800.00,'2026-08-04','paid','2026-08-08'),(4,1,36,'overdue',6,30.00,'2026-08-07','paid','2026-08-27'),(5,61,14,'damage',0,150.00,'2026-08-07','paid','2026-08-16'),(6,22,78,'overdue',6,30.00,'2026-08-10','unpaid',NULL),(7,33,14,'overdue',4,20.00,'2026-08-11','unpaid',NULL),(8,8,10,'overdue',11,55.00,'2026-08-13','unpaid',NULL),(9,9,51,'overdue',11,55.00,'2026-08-13','paid','2026-08-25'),(10,17,68,'overdue',10,50.00,'2026-08-13','unpaid',NULL),(11,27,4,'overdue',8,40.00,'2026-08-13','paid','2026-08-20'),(12,4,36,'overdue',14,70.00,'2026-08-15','paid','2026-09-03'),(13,19,57,'overdue',12,60.00,'2026-08-16','paid','2026-08-29'),(14,32,18,'overdue',10,50.00,'2026-08-16','unpaid',NULL),(15,123,42,'damage',0,150.00,'2026-08-16','unpaid',NULL),(16,42,83,'overdue',9,45.00,'2026-08-17','paid','2026-09-04'),(17,48,54,'overdue',8,40.00,'2026-08-17','unpaid',NULL),(18,48,54,'lost',0,800.00,'2026-08-17','unpaid',NULL),(19,57,55,'overdue',6,30.00,'2026-08-17','unpaid',NULL),(20,76,44,'overdue',2,10.00,'2026-08-17','paid','2026-08-24'),(21,50,7,'overdue',8,40.00,'2026-08-18','paid','2026-09-06'),(22,119,44,'damage',0,150.00,'2026-08-19','unpaid',NULL),(23,75,60,'overdue',5,25.00,'2026-08-20','unpaid',NULL),(24,89,49,'overdue',3,15.00,'2026-08-20','paid','2026-08-31'),(25,124,46,'damage',0,150.00,'2026-08-20','paid','2026-08-20'),(26,101,56,'overdue',2,10.00,'2026-08-21','paid','2026-08-24'),(27,100,26,'overdue',3,15.00,'2026-08-22','unpaid',NULL),(28,62,32,'overdue',10,50.00,'2026-08-23','unpaid',NULL),(29,113,35,'overdue',2,10.00,'2026-08-24','paid','2026-09-08'),(30,18,49,'overdue',21,105.00,'2026-08-25','paid','2026-09-09'),(31,54,31,'overdue',14,70.00,'2026-08-25','unpaid',NULL),(32,84,5,'overdue',10,50.00,'2026-08-26','unpaid',NULL),(33,98,43,'overdue',7,35.00,'2026-08-26','unpaid',NULL),(34,126,20,'overdue',2,10.00,'2026-08-26','unpaid',NULL),(35,66,80,'overdue',14,70.00,'2026-08-27','unpaid',NULL),(36,97,80,'overdue',8,40.00,'2026-08-27','paid','2026-09-08'),(37,108,65,'overdue',8,40.00,'2026-08-29','unpaid',NULL),(38,78,22,'overdue',15,75.00,'2026-08-30','paid','2026-09-06'),(39,131,74,'overdue',4,20.00,'2026-08-30','unpaid',NULL),(40,133,83,'overdue',4,20.00,'2026-08-30','paid','2026-09-05'),(41,146,20,'overdue',2,10.00,'2026-08-30','unpaid',NULL),(42,150,78,'overdue',1,5.00,'2026-08-30','unpaid',NULL),(43,86,45,'overdue',14,70.00,'2026-08-31','paid','2026-09-01'),(44,174,44,'damage',0,150.00,'2026-08-31','unpaid',NULL),(45,118,14,'overdue',9,45.00,'2026-09-01','paid','2026-09-03'),(46,202,24,'damage',0,150.00,'2026-09-01','paid','2026-09-16'),(47,91,71,'overdue',15,75.00,'2026-09-02','paid','2026-09-07'),(48,172,80,'overdue',3,15.00,'2026-09-04','paid','2026-09-15'),(49,105,84,'overdue',16,80.00,'2026-09-05','paid','2026-09-23'),(50,114,17,'overdue',14,70.00,'2026-09-05','paid','2026-09-18'),(51,134,75,'overdue',10,50.00,'2026-09-05','paid','2026-09-21'),(52,164,18,'overdue',6,30.00,'2026-09-06','paid','2026-09-20'),(53,160,51,'overdue',8,40.00,'2026-09-08','paid','2026-09-20'),(54,127,22,'overdue',16,80.00,'2026-09-10','paid','2026-09-14'),(55,25,71,'overdue',38,190.00,'2026-09-12','paid','2026-09-18'),(56,26,36,'overdue',38,190.00,'2026-09-12','paid','2026-09-25'),(57,155,16,'overdue',14,70.00,'2026-09-13','paid','2026-09-16'),(58,190,65,'overdue',8,40.00,'2026-09-13','paid','2026-09-21'),(59,205,19,'overdue',5,25.00,'2026-09-13','paid','2026-09-16'),(60,96,19,'overdue',26,130.00,'2026-09-14','paid','2026-09-15'),(61,222,64,'overdue',3,15.00,'2026-09-14','paid','2026-09-16'),(62,167,64,'overdue',14,70.00,'2026-09-15','paid','2026-09-22'),(63,280,60,'damage',0,150.00,'2026-09-15','paid','2026-10-01'),(64,137,57,'overdue',21,105.00,'2026-09-16','paid','2026-09-27'),(65,243,4,'overdue',2,10.00,'2026-09-18','unpaid',NULL),(66,200,63,'overdue',12,60.00,'2026-09-19','paid','2026-10-05'),(67,257,46,'overdue',1,5.00,'2026-09-20','paid','2026-09-26'),(68,139,54,'overdue',26,130.00,'2026-09-22','paid','2026-10-01'),(69,248,78,'overdue',5,25.00,'2026-09-22','unpaid',NULL),(70,263,26,'overdue',2,10.00,'2026-09-22','unpaid',NULL),(71,305,83,'damage',0,150.00,'2026-09-22','paid','2026-10-09'),(72,161,22,'overdue',23,115.00,'2026-09-23','unpaid',NULL),(73,225,14,'overdue',11,55.00,'2026-09-23','paid','2026-09-26'),(74,162,36,'overdue',24,120.00,'2026-09-24','paid','2026-10-05'),(75,262,83,'overdue',4,20.00,'2026-09-24','paid','2026-10-02'),(76,240,11,'overdue',11,55.00,'2026-09-27','paid','2026-10-12'),(77,291,43,'overdue',2,10.00,'2026-09-28','paid','2026-10-14'),(78,238,24,'overdue',14,70.00,'2026-09-29','paid','2026-10-01'),(79,281,4,'overdue',6,30.00,'2026-09-30','paid','2026-09-30'),(80,310,61,'overdue',1,5.00,'2026-10-01','unpaid',NULL),(81,154,60,'overdue',33,165.00,'2026-10-02','paid','2026-10-17'),(82,249,72,'overdue',15,75.00,'2026-10-02','paid','2026-10-06'),(83,340,77,'damage',0,150.00,'2026-10-03','paid','2026-10-22'),(84,264,78,'overdue',14,70.00,'2026-10-04','unpaid',NULL),(85,298,60,'overdue',6,30.00,'2026-10-04','paid','2026-10-24'),(86,253,57,'overdue',17,85.00,'2026-10-05','paid','2026-10-24'),(87,253,57,'lost',0,800.00,'2026-10-05','paid','2026-10-24'),(88,270,51,'overdue',13,65.00,'2026-10-05','paid','2026-10-21'),(89,297,31,'overdue',8,40.00,'2026-10-05','paid','2026-10-13'),(90,234,9,'overdue',21,105.00,'2026-10-06','unpaid',NULL),(91,285,42,'overdue',11,55.00,'2026-10-06','paid','2026-10-08'),(92,283,16,'overdue',12,60.00,'2026-10-07','paid','2026-10-26'),(93,226,56,'overdue',26,130.00,'2026-10-08','unpaid',NULL),(94,226,56,'lost',0,800.00,'2026-10-08','unpaid',NULL),(95,195,9,'overdue',33,165.00,'2026-10-09','paid','2026-10-27'),(96,274,11,'overdue',17,85.00,'2026-10-09','paid','2026-10-21'),(97,314,10,'overdue',9,45.00,'2026-10-10','paid','2026-10-14'),(98,290,19,'overdue',16,80.00,'2026-10-12','paid','2026-10-27'),(99,345,72,'overdue',4,20.00,'2026-10-12','paid','2026-10-12'),(100,354,71,'overdue',3,15.00,'2026-10-12','paid','2026-10-13'),(101,278,55,'overdue',19,95.00,'2026-10-13','paid','2026-10-15'),(102,319,67,'overdue',13,65.00,'2026-10-15','unpaid',NULL),(103,397,24,'damage',0,150.00,'2026-10-15','paid','2026-10-17'),(104,331,56,'overdue',12,60.00,'2026-10-17','paid','2026-10-29'),(105,321,6,'overdue',15,75.00,'2026-10-18','paid','2026-10-28'),(106,351,72,'overdue',9,45.00,'2026-10-18','paid','2026-10-19'),(107,377,35,'overdue',4,20.00,'2026-10-18','paid','2026-10-30'),(108,337,68,'overdue',13,65.00,'2026-10-19','paid','2026-10-26'),(109,422,14,'damage',0,150.00,'2026-10-19','paid','2026-11-08'),(110,342,70,'overdue',14,70.00,'2026-10-21','unpaid',NULL),(111,356,29,'overdue',12,60.00,'2026-10-21','paid','2026-10-31'),(112,358,31,'overdue',11,55.00,'2026-10-21','unpaid',NULL),(113,353,71,'overdue',13,65.00,'2026-10-22','paid','2026-11-01'),(114,365,62,'overdue',11,55.00,'2026-10-22','unpaid',NULL),(115,408,62,'overdue',1,5.00,'2026-10-22','paid','2026-11-02'),(116,223,14,'overdue',42,210.00,'2026-10-23','paid','2026-11-07'),(117,237,5,'overdue',38,190.00,'2026-10-23','paid','2026-10-23'),(118,260,47,'overdue',34,170.00,'2026-10-23','paid','2026-10-31'),(119,322,42,'overdue',20,100.00,'2026-10-23','unpaid',NULL),(120,388,68,'overdue',8,40.00,'2026-10-24','paid','2026-11-09'),(121,403,51,'overdue',4,20.00,'2026-10-24','paid','2026-11-06'),(122,380,19,'overdue',11,55.00,'2026-10-26','paid','2026-11-04'),(123,428,36,'overdue',2,10.00,'2026-10-26','paid','2026-11-05'),(124,368,7,'overdue',15,75.00,'2026-10-27','paid','2026-11-06'),(125,375,31,'overdue',13,65.00,'2026-10-27','paid','2026-11-01'),(126,410,20,'overdue',6,30.00,'2026-10-27','unpaid',NULL),(127,415,29,'overdue',6,30.00,'2026-10-28','paid','2026-11-13'),(128,286,78,'overdue',34,170.00,'2026-10-29','paid','2026-11-16'),(129,295,36,'overdue',32,160.00,'2026-10-29','unpaid',NULL),(130,367,79,'overdue',17,85.00,'2026-10-29','paid','2026-11-13'),(131,404,49,'overdue',9,45.00,'2026-10-29','paid','2026-11-07'),(132,416,11,'overdue',7,35.00,'2026-10-29','paid','2026-11-09'),(133,299,18,'overdue',32,160.00,'2026-10-30','paid','2026-11-12'),(134,383,83,'overdue',15,75.00,'2026-10-30','paid','2026-11-10'),(135,233,36,'overdue',46,230.00,'2026-10-31','paid','2026-11-14'),(136,355,7,'overdue',22,110.00,'2026-10-31','unpaid',NULL),(137,444,76,'overdue',4,20.00,'2026-10-31','paid','2026-11-19'),(138,401,11,'overdue',13,65.00,'2026-11-01','paid','2026-11-18'),(139,424,22,'overdue',9,45.00,'2026-11-01','paid','2026-11-08'),(140,389,72,'overdue',16,80.00,'2026-11-02','unpaid',NULL),(141,515,70,'damage',0,150.00,'2026-11-03','unpaid',NULL),(142,419,4,'overdue',13,65.00,'2026-11-04','unpaid',NULL),(143,438,72,'overdue',11,55.00,'2026-11-06','paid','2026-11-24'),(144,507,78,'damage',0,150.00,'2026-11-06','paid','2026-11-19'),(145,430,4,'overdue',14,70.00,'2026-11-07','paid','2026-11-10'),(146,431,10,'overdue',14,70.00,'2026-11-07','paid','2026-11-14'),(147,445,55,'overdue',11,55.00,'2026-11-07','unpaid',NULL),(148,493,23,'overdue',3,15.00,'2026-11-08','unpaid',NULL),(149,442,78,'overdue',15,75.00,'2026-11-11','paid','2026-11-19'),(150,559,62,'damage',0,150.00,'2026-11-11','unpaid',NULL),(151,475,40,'overdue',11,55.00,'2026-11-13','paid','2026-11-16'),(152,481,4,'overdue',10,50.00,'2026-11-13','paid','2026-11-24'),(153,501,71,'overdue',5,25.00,'2026-11-13','paid','2026-11-23'),(154,518,71,'overdue',2,10.00,'2026-11-13','paid','2026-11-30'),(155,459,26,'overdue',16,80.00,'2026-11-14','paid','2026-11-25'),(156,520,22,'overdue',3,15.00,'2026-11-15','unpaid',NULL),(157,484,51,'overdue',12,60.00,'2026-11-16','paid','2026-12-04'),(158,514,75,'overdue',6,30.00,'2026-11-16','paid','2026-11-20'),(159,522,19,'overdue',4,20.00,'2026-11-16','paid','2026-11-17'),(160,516,61,'overdue',6,30.00,'2026-11-17','paid','2026-11-19'),(161,530,29,'overdue',4,20.00,'2026-11-18','paid','2026-12-03'),(162,546,20,'overdue',1,5.00,'2026-11-18','paid','2026-11-24'),(163,371,30,'overdue',38,190.00,'2026-11-20','paid','2026-11-26'),(164,506,76,'overdue',12,60.00,'2026-11-21','paid','2026-12-08'),(165,571,4,'damage',0,150.00,'2026-11-21','paid','2026-12-01'),(166,574,5,'damage',0,150.00,'2026-11-21','unpaid',NULL),(167,519,82,'overdue',11,55.00,'2026-11-23','paid','2026-12-01'),(168,528,7,'overdue',9,45.00,'2026-11-23','paid','2026-12-12'),(169,542,50,'overdue',7,35.00,'2026-11-23','paid','2026-12-09'),(170,570,83,'overdue',2,10.00,'2026-11-24','paid','2026-12-14'),(171,605,16,'damage',0,150.00,'2026-11-24','paid','2026-11-30'),(172,616,23,'damage',0,150.00,'2026-11-24','paid','2026-12-08'),(173,505,36,'overdue',16,80.00,'2026-11-25','paid','2026-11-29'),(174,536,83,'overdue',11,55.00,'2026-11-26','paid','2026-12-10'),(175,535,75,'overdue',13,65.00,'2026-11-28','paid','2026-12-03'),(176,543,51,'overdue',14,70.00,'2026-11-30','unpaid',NULL),(177,585,58,'overdue',5,25.00,'2026-11-30','unpaid',NULL),(178,640,22,'damage',0,150.00,'2026-12-01','paid','2026-12-03'),(179,652,49,'damage',0,150.00,'2026-12-01','unpaid',NULL),(180,567,16,'overdue',11,55.00,'2026-12-02','unpaid',NULL),(181,584,43,'overdue',7,35.00,'2026-12-02','paid','2026-12-04'),(182,592,5,'overdue',6,30.00,'2026-12-02','paid','2026-12-12'),(183,627,33,'damage',0,150.00,'2026-12-02','paid','2026-12-12'),(184,556,61,'overdue',14,70.00,'2026-12-03','unpaid',NULL),(185,554,83,'overdue',15,75.00,'2026-12-04','paid','2026-12-05'),(186,613,50,'overdue',5,25.00,'2026-12-04','paid','2026-12-08'),(187,549,31,'overdue',18,90.00,'2026-12-06','unpaid',NULL),(188,549,31,'lost',0,800.00,'2026-12-06','unpaid',NULL),(189,623,22,'overdue',4,20.00,'2026-12-06','paid','2026-12-08'),(190,539,31,'overdue',21,105.00,'2026-12-07','unpaid',NULL),(191,539,31,'lost',0,800.00,'2026-12-07','unpaid',NULL),(192,578,14,'overdue',13,65.00,'2026-12-07','unpaid',NULL),(193,578,14,'lost',0,800.00,'2026-12-07','unpaid',NULL),(194,581,28,'overdue',13,65.00,'2026-12-07','unpaid',NULL),(195,602,14,'overdue',10,50.00,'2026-12-07','unpaid',NULL),(196,443,22,'overdue',42,210.00,'2026-12-08','paid','2026-12-14'),(197,498,6,'overdue',32,160.00,'2026-12-09','paid','2026-12-13'),(198,575,72,'overdue',16,80.00,'2026-12-09','paid','2026-12-10'),(199,641,77,'overdue',5,25.00,'2026-12-10','paid','2026-12-14'),(200,678,32,'damage',0,150.00,'2026-12-10','paid','2026-12-13'),(201,577,68,'overdue',17,85.00,'2026-12-11','unpaid',NULL),(202,600,60,'overdue',14,70.00,'2026-12-11','paid','2026-12-14'),(203,670,7,'overdue',3,15.00,'2026-12-13','unpaid',NULL),(204,534,68,'overdue',29,145.00,'2026-12-14','unpaid',NULL),(205,529,62,'overdue',31,155.00,'2026-12-15','paid','2026-12-15'),(206,611,35,'overdue',16,80.00,'2026-12-15','unpaid',NULL),(207,649,58,'overdue',9,45.00,'2026-12-15','unpaid',NULL);
/*!40000 ALTER TABLE `fines` ENABLE KEYS */;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_fines_before_update` BEFORE UPDATE ON `fines` FOR EACH ROW BEGIN
    IF OLD.status <> 'unpaid' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This fine is already settled and cannot be changed.';
    END IF;
    IF NEW.status <> 'unpaid' AND NEW.paid_date IS NULL THEN
        SET NEW.paid_date = CURDATE();
    END IF;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_fines_after_update` AFTER UPDATE ON `fines` FOR EACH ROW BEGIN
    IF NEW.status <> OLD.status THEN
        INSERT INTO audit_log (table_name, action, record_id, details)
        VALUES ('fines', UPPER(NEW.status), NEW.fine_id,
                CONCAT('Rs. ', NEW.amount, ' for loan ', NEW.loan_id, ' marked ', NEW.status,
                       ' on ', DATE_FORMAT(NEW.paid_date, '%Y-%m-%d')));
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `library_settings`
--

DROP TABLE IF EXISTS `library_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `library_settings` (
  `setting_key` varchar(40) NOT NULL,
  `setting_value` decimal(10,2) NOT NULL,
  `description` varchar(255) NOT NULL,
  PRIMARY KEY (`setting_key`),
  CONSTRAINT `chk_setting_loan_period` CHECK (((`setting_key` <> _utf8mb4'loan_period_days') or (`setting_value` >= 1))),
  CONSTRAINT `chk_setting_non_negative` CHECK ((`setting_value` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `library_settings`
--

LOCK TABLES `library_settings` WRITE;
/*!40000 ALTER TABLE `library_settings` DISABLE KEYS */;
INSERT INTO `library_settings` VALUES ('damage_fee',150.00,'Fee when a copy is returned damaged (Rs.)'),('fine_block_threshold',200.00,'Unpaid fines at or above this block new loans (Rs.)'),('fine_per_day',5.00,'Overdue fine per day (Rs.)'),('loan_period_days',14.00,'Days a book may be kept before it is due'),('lost_book_fee',800.00,'Replacement fee when a copy is lost (Rs.)'),('max_overdue_fine',500.00,'Maximum overdue fine for one loan (Rs.)'),('max_renewals',2.00,'How many times one loan can be renewed'),('reminder_days',3.00,'Remind members this many days before the due date');
/*!40000 ALTER TABLE `library_settings` ENABLE KEYS */;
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
  `loan_date` date NOT NULL DEFAULT (curdate()),
  `due_date` date DEFAULT NULL,
  `status` enum('active','returned') NOT NULL DEFAULT 'active',
  `renewal_count` tinyint NOT NULL DEFAULT '0',
  `issued_by` int DEFAULT NULL,
  `reminder_sent_on` date DEFAULT NULL,
  PRIMARY KEY (`loan_id`),
  KEY `fk_loans_copy` (`copy_id`),
  KEY `fk_loans_issued_by` (`issued_by`),
  KEY `idx_loans_member_status` (`member_id`,`status`),
  KEY `idx_loans_status_due` (`status`,`due_date`),
  CONSTRAINT `fk_loans_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies` (`copy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_loans_issued_by` FOREIGN KEY (`issued_by`) REFERENCES `members` (`member_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_loans_member` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_loans_due_after_loan` CHECK ((`due_date` > `loan_date`)),
  CONSTRAINT `chk_loans_renewals` CHECK ((`renewal_count` between 0 and 10))
) ENGINE=InnoDB AUTO_INCREMENT=775 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `loans`
--

LOCK TABLES `loans` WRITE;
/*!40000 ALTER TABLE `loans` DISABLE KEYS */;
INSERT INTO `loans` VALUES (1,18,36,'2026-07-18','2026-08-01','returned',0,3,NULL),(2,70,23,'2026-07-18','2026-08-01','returned',0,2,NULL),(3,15,54,'2026-07-18','2026-08-01','returned',0,3,NULL),(4,217,36,'2026-07-18','2026-08-01','returned',0,3,NULL),(5,189,31,'2026-07-18','2026-08-01','returned',0,3,NULL),(6,3,22,'2026-07-18','2026-08-01','returned',0,3,NULL),(7,103,56,'2026-07-19','2026-08-02','returned',0,2,NULL),(8,4,10,'2026-07-19','2026-08-02','returned',0,3,NULL),(9,24,51,'2026-07-19','2026-08-02','returned',0,3,NULL),(10,141,78,'2026-07-19','2026-08-02','returned',0,3,NULL),(11,135,19,'2026-07-19','2026-08-02','returned',0,3,NULL),(12,5,83,'2026-07-19','2026-08-02','returned',0,3,NULL),(13,150,53,'2026-07-19','2026-08-02','returned',0,3,NULL),(14,169,11,'2026-07-20','2026-08-03','returned',0,3,NULL),(15,194,71,'2026-07-20','2026-08-03','returned',0,2,NULL),(16,127,57,'2026-07-20','2026-08-03','returned',0,3,NULL),(17,83,68,'2026-07-20','2026-08-03','returned',0,3,NULL),(18,42,49,'2026-07-21','2026-08-04','returned',0,2,NULL),(19,132,57,'2026-07-21','2026-08-04','returned',0,3,NULL),(20,40,67,'2026-07-21','2026-08-04','returned',0,2,NULL),(21,9,51,'2026-07-21','2026-08-04','returned',0,2,NULL),(22,13,78,'2026-07-21','2026-08-04','returned',0,2,NULL),(23,213,83,'2026-07-22','2026-08-05','returned',0,3,NULL),(24,185,44,'2026-07-22','2026-08-05','returned',0,2,NULL),(25,16,71,'2026-07-22','2026-08-05','returned',0,3,NULL),(26,123,36,'2026-07-22','2026-08-05','returned',0,3,NULL),(27,65,4,'2026-07-22','2026-08-05','returned',0,3,NULL),(28,131,58,'2026-07-22','2026-08-05','returned',0,2,NULL),(29,201,72,'2026-07-23','2026-08-06','returned',0,2,NULL),(30,56,17,'2026-07-23','2026-08-06','returned',0,2,NULL),(31,161,78,'2026-07-23','2026-08-06','returned',0,3,NULL),(32,195,18,'2026-07-23','2026-08-06','returned',0,2,NULL),(33,119,14,'2026-07-24','2026-08-07','returned',0,3,NULL),(34,207,10,'2026-07-24','2026-08-07','returned',0,2,NULL),(35,3,54,'2026-07-24','2026-08-07','returned',0,2,NULL),(36,214,53,'2026-07-24','2026-08-07','returned',0,3,NULL),(37,129,7,'2026-07-24','2026-08-07','returned',0,2,NULL),(38,49,31,'2026-07-25','2026-08-08','returned',0,2,NULL),(39,104,62,'2026-07-25','2026-08-08','returned',0,2,NULL),(40,74,19,'2026-07-25','2026-08-08','returned',0,3,NULL),(41,88,58,'2026-07-25','2026-08-08','returned',0,3,NULL),(42,59,83,'2026-07-25','2026-08-08','returned',0,3,NULL),(43,188,31,'2026-07-25','2026-08-08','returned',0,2,NULL),(44,149,20,'2026-07-25','2026-08-08','returned',0,2,NULL),(45,219,55,'2026-07-26','2026-08-09','returned',0,2,NULL),(46,163,35,'2026-07-26','2026-08-09','returned',0,3,NULL),(47,202,44,'2026-07-26','2026-08-09','returned',0,3,NULL),(48,177,54,'2026-07-26','2026-08-09','returned',0,3,NULL),(49,122,60,'2026-07-27','2026-08-10','returned',0,3,NULL),(50,174,7,'2026-07-27','2026-08-10','returned',0,3,NULL),(51,151,74,'2026-07-27','2026-08-10','returned',0,2,NULL),(52,184,84,'2026-07-27','2026-08-10','returned',0,2,NULL),(53,164,67,'2026-07-27','2026-08-10','returned',0,2,NULL),(54,40,31,'2026-07-28','2026-08-11','returned',0,3,NULL),(55,124,33,'2026-07-28','2026-08-11','returned',0,3,NULL),(56,154,56,'2026-07-28','2026-08-11','returned',0,3,NULL),(57,33,55,'2026-07-28','2026-08-11','returned',0,2,NULL),(58,114,30,'2026-07-28','2026-08-11','returned',0,3,NULL),(59,84,55,'2026-07-29','2026-08-12','returned',0,2,NULL),(60,218,22,'2026-07-29','2026-08-12','returned',0,2,NULL),(61,96,14,'2026-07-29','2026-08-12','returned',0,2,NULL),(62,80,32,'2026-07-30','2026-08-13','returned',0,3,NULL),(63,99,31,'2026-07-30','2026-08-13','returned',0,3,NULL),(64,137,7,'2026-07-30','2026-08-13','returned',0,3,NULL),(65,5,51,'2026-07-30','2026-08-13','returned',0,3,NULL),(66,173,80,'2026-07-30','2026-08-13','returned',0,2,NULL),(67,6,44,'2026-07-30','2026-08-13','returned',0,2,NULL),(68,71,30,'2026-07-31','2026-08-14','returned',0,2,NULL),(69,228,56,'2026-07-31','2026-08-14','returned',0,3,NULL),(70,204,6,'2026-07-31','2026-08-14','returned',0,3,NULL),(71,205,78,'2026-07-31','2026-08-14','returned',0,2,NULL),(72,178,24,'2026-07-31','2026-08-14','returned',0,3,NULL),(73,120,10,'2026-07-31','2026-08-14','returned',0,3,NULL),(74,194,62,'2026-07-31','2026-08-14','returned',0,3,NULL),(75,149,60,'2026-08-01','2026-08-15','returned',0,2,NULL),(76,8,44,'2026-08-01','2026-08-15','returned',0,2,NULL),(77,147,33,'2026-08-01','2026-08-15','returned',0,3,NULL),(78,182,22,'2026-08-01','2026-08-15','returned',0,2,NULL),(79,27,75,'2026-08-01','2026-08-15','returned',0,2,NULL),(80,23,74,'2026-08-01','2026-08-15','returned',0,2,NULL),(81,15,51,'2026-08-02','2026-08-16','returned',0,2,NULL),(82,118,19,'2026-08-02','2026-08-16','returned',0,3,NULL),(83,25,63,'2026-08-02','2026-08-16','returned',0,2,NULL),(84,206,5,'2026-08-02','2026-08-16','returned',0,3,NULL),(85,189,31,'2026-08-03','2026-08-17','returned',0,2,NULL),(86,97,45,'2026-08-03','2026-08-17','returned',0,2,NULL),(87,221,71,'2026-08-03','2026-08-17','returned',0,2,NULL),(88,211,22,'2026-08-03','2026-08-17','returned',0,2,NULL),(89,85,49,'2026-08-03','2026-08-17','returned',0,2,NULL),(90,160,47,'2026-08-04','2026-08-18','returned',0,3,NULL),(91,106,71,'2026-08-04','2026-08-18','returned',0,2,NULL),(92,180,54,'2026-08-04','2026-08-18','returned',0,3,NULL),(93,19,60,'2026-08-04','2026-08-18','returned',0,2,NULL),(94,201,24,'2026-08-04','2026-08-18','returned',0,3,NULL),(95,31,20,'2026-08-04','2026-08-18','returned',0,3,NULL),(96,38,19,'2026-08-05','2026-08-19','returned',0,2,NULL),(97,10,80,'2026-08-05','2026-08-19','returned',0,2,NULL),(98,86,43,'2026-08-05','2026-08-19','returned',0,2,NULL),(99,121,14,'2026-08-05','2026-08-19','returned',0,2,NULL),(100,68,26,'2026-08-05','2026-08-19','returned',0,2,NULL),(101,17,56,'2026-08-05','2026-08-19','returned',0,3,NULL),(102,54,83,'2026-08-05','2026-08-19','returned',0,3,NULL),(103,66,7,'2026-08-06','2026-08-20','returned',0,3,NULL),(104,202,72,'2026-08-06','2026-08-20','returned',0,2,NULL),(105,225,84,'2026-08-06','2026-08-20','returned',0,3,NULL),(106,194,16,'2026-08-07','2026-08-21','returned',0,3,NULL),(107,18,65,'2026-08-07','2026-08-21','returned',0,3,NULL),(108,122,65,'2026-08-07','2026-08-21','returned',0,2,NULL),(109,11,78,'2026-08-07','2026-08-21','returned',0,3,NULL),(110,95,64,'2026-08-07','2026-08-21','returned',0,2,NULL),(111,230,20,'2026-08-07','2026-08-21','returned',0,3,NULL),(112,198,64,'2026-08-07','2026-08-21','returned',0,3,NULL),(113,45,35,'2026-08-08','2026-08-22','returned',0,3,NULL),(114,161,17,'2026-08-08','2026-08-22','returned',0,2,NULL),(115,57,19,'2026-08-08','2026-08-22','returned',0,3,NULL),(116,14,36,'2026-08-09','2026-08-23','returned',0,3,NULL),(117,171,68,'2026-08-09','2026-08-23','returned',0,3,NULL),(118,35,14,'2026-08-09','2026-08-23','returned',0,3,NULL),(119,186,44,'2026-08-09','2026-08-23','returned',0,3,NULL),(120,7,68,'2026-08-10','2026-08-24','returned',0,3,NULL),(121,234,14,'2026-08-10','2026-08-24','returned',0,2,NULL),(122,60,71,'2026-08-10','2026-08-24','returned',0,2,NULL),(123,155,42,'2026-08-10','2026-08-24','returned',0,3,NULL),(124,72,46,'2026-08-10','2026-08-24','returned',0,2,NULL),(125,90,77,'2026-08-10','2026-08-24','returned',0,2,NULL),(126,151,20,'2026-08-10','2026-08-24','returned',0,2,NULL),(127,9,22,'2026-08-11','2026-08-25','returned',0,3,NULL),(128,75,40,'2026-08-11','2026-08-25','returned',0,3,NULL),(129,201,24,'2026-08-11','2026-08-25','returned',0,2,NULL),(130,152,70,'2026-08-11','2026-08-25','returned',0,3,NULL),(131,183,74,'2026-08-12','2026-08-26','returned',0,2,NULL),(132,220,51,'2026-08-12','2026-08-26','returned',0,3,NULL),(133,141,83,'2026-08-12','2026-08-26','returned',0,3,NULL),(134,103,75,'2026-08-12','2026-08-26','returned',0,2,NULL),(135,87,65,'2026-08-12','2026-08-26','returned',0,3,NULL),(136,5,72,'2026-08-12','2026-08-26','returned',0,3,NULL),(137,154,57,'2026-08-12','2026-08-26','returned',0,3,NULL),(138,137,54,'2026-08-13','2026-08-27','returned',0,3,NULL),(139,125,54,'2026-08-13','2026-08-27','returned',0,2,NULL),(140,212,30,'2026-08-13','2026-08-27','returned',0,2,NULL),(141,111,4,'2026-08-13','2026-08-27','returned',0,3,NULL),(142,203,51,'2026-08-13','2026-08-27','returned',0,2,NULL),(143,131,43,'2026-08-13','2026-08-27','returned',0,2,NULL),(144,115,67,'2026-08-14','2026-08-28','returned',0,3,NULL),(145,226,62,'2026-08-14','2026-08-28','returned',0,3,NULL),(146,228,20,'2026-08-14','2026-08-28','returned',0,3,NULL),(147,21,56,'2026-08-14','2026-08-28','returned',0,3,NULL),(148,140,62,'2026-08-15','2026-08-29','returned',0,2,NULL),(149,73,64,'2026-08-15','2026-08-29','returned',0,2,NULL),(150,13,78,'2026-08-15','2026-08-29','returned',0,2,NULL),(151,23,74,'2026-08-15','2026-08-29','returned',0,3,NULL),(152,88,55,'2026-08-15','2026-08-29','returned',0,2,NULL),(153,170,46,'2026-08-16','2026-08-30','returned',0,2,NULL),(154,175,60,'2026-08-16','2026-08-30','returned',0,3,NULL),(155,1,16,'2026-08-16','2026-08-30','returned',0,2,NULL),(156,196,61,'2026-08-16','2026-08-30','returned',0,2,NULL),(157,14,36,'2026-08-16','2026-08-30','returned',0,3,NULL),(158,116,30,'2026-08-16','2026-08-30','returned',0,2,NULL),(159,39,4,'2026-08-16','2026-08-30','returned',0,2,NULL),(160,137,51,'2026-08-17','2026-08-31','returned',0,2,NULL),(161,5,22,'2026-08-17','2026-08-31','returned',0,2,NULL),(162,12,36,'2026-08-17','2026-08-31','returned',0,3,NULL),(163,231,24,'2026-08-17','2026-08-31','returned',0,2,NULL),(164,96,18,'2026-08-17','2026-08-31','returned',0,3,NULL),(165,202,79,'2026-08-17','2026-08-31','returned',0,2,NULL),(166,133,70,'2026-08-18','2026-09-01','returned',0,2,NULL),(167,172,64,'2026-08-18','2026-09-01','returned',0,2,NULL),(168,15,51,'2026-08-18','2026-09-01','returned',0,2,NULL),(169,46,9,'2026-08-18','2026-09-01','returned',0,3,NULL),(170,195,71,'2026-08-18','2026-09-01','returned',0,2,NULL),(171,158,46,'2026-08-18','2026-09-01','returned',0,2,NULL),(172,217,80,'2026-08-18','2026-09-01','returned',0,2,NULL),(173,75,20,'2026-08-19','2026-09-02','returned',0,2,NULL),(174,199,44,'2026-08-19','2026-09-02','returned',0,3,NULL),(175,92,26,'2026-08-19','2026-09-02','returned',0,3,NULL),(176,188,78,'2026-08-19','2026-09-02','returned',0,2,NULL),(177,184,56,'2026-08-20','2026-09-03','returned',0,3,NULL),(178,169,23,'2026-08-20','2026-09-03','returned',0,3,NULL),(179,132,57,'2026-08-20','2026-09-03','returned',0,2,NULL),(180,128,62,'2026-08-20','2026-09-03','returned',0,2,NULL),(181,33,60,'2026-08-21','2026-09-04','returned',0,3,NULL),(182,229,37,'2026-08-21','2026-09-04','returned',0,2,NULL),(183,3,78,'2026-08-21','2026-09-04','returned',0,2,NULL),(184,69,9,'2026-08-21','2026-09-04','returned',0,2,NULL),(185,83,68,'2026-08-21','2026-09-04','returned',0,3,NULL),(186,185,55,'2026-08-21','2026-09-04','returned',0,2,NULL),(187,24,31,'2026-08-21','2026-09-04','returned',0,3,NULL),(188,207,31,'2026-08-22','2026-09-05','returned',0,2,NULL),(189,56,24,'2026-08-22','2026-09-05','returned',0,2,NULL),(190,149,65,'2026-08-22','2026-09-05','returned',0,2,NULL),(191,8,5,'2026-08-22','2026-09-05','returned',0,3,NULL),(192,17,44,'2026-08-22','2026-09-05','returned',0,2,NULL),(193,6,44,'2026-08-23','2026-09-06','returned',0,2,NULL),(194,220,48,'2026-08-23','2026-09-06','returned',0,3,NULL),(195,117,9,'2026-08-23','2026-09-06','returned',0,3,NULL),(196,227,16,'2026-08-23','2026-09-06','returned',0,2,NULL),(197,67,6,'2026-08-23','2026-09-06','returned',0,3,NULL),(198,112,75,'2026-08-24','2026-09-07','returned',0,2,NULL),(199,7,68,'2026-08-24','2026-09-07','returned',0,3,NULL),(200,138,63,'2026-08-24','2026-09-07','returned',0,2,NULL),(201,65,4,'2026-08-24','2026-09-07','returned',0,2,NULL),(202,163,24,'2026-08-24','2026-09-07','returned',0,2,NULL),(203,58,82,'2026-08-24','2026-09-07','returned',0,3,NULL),(204,169,18,'2026-08-24','2026-09-07','returned',0,2,NULL),(205,15,19,'2026-08-25','2026-09-08','returned',0,3,NULL),(206,4,49,'2026-08-25','2026-09-08','returned',0,2,NULL),(207,31,26,'2026-08-25','2026-09-08','returned',0,3,NULL),(208,18,78,'2026-08-25','2026-09-08','returned',0,3,NULL),(209,160,7,'2026-08-26','2026-09-09','returned',0,2,NULL),(210,232,40,'2026-08-26','2026-09-09','returned',0,2,NULL),(211,71,35,'2026-08-26','2026-09-09','returned',0,3,NULL),(212,188,57,'2026-08-26','2026-09-09','returned',0,2,NULL),(213,229,55,'2026-08-26','2026-09-09','returned',0,3,NULL),(214,205,42,'2026-08-26','2026-09-09','returned',0,3,NULL),(215,39,11,'2026-08-27','2026-09-10','returned',0,2,NULL),(216,140,75,'2026-08-27','2026-09-10','returned',0,3,NULL),(217,88,53,'2026-08-27','2026-09-10','returned',0,3,NULL),(218,21,62,'2026-08-27','2026-09-10','returned',0,3,NULL),(219,191,71,'2026-08-27','2026-09-10','returned',0,2,NULL),(220,153,67,'2026-08-28','2026-09-11','returned',0,2,NULL),(221,81,77,'2026-08-28','2026-09-11','returned',0,2,NULL),(222,19,64,'2026-08-28','2026-09-11','returned',0,2,NULL),(223,11,14,'2026-08-28','2026-09-11','returned',0,2,NULL),(224,189,80,'2026-08-29','2026-09-12','returned',0,3,NULL),(225,120,14,'2026-08-29','2026-09-12','returned',0,2,NULL),(226,22,56,'2026-08-29','2026-09-12','returned',0,3,NULL),(227,30,78,'2026-08-30','2026-09-13','returned',0,3,NULL),(228,114,63,'2026-08-30','2026-09-13','returned',0,2,NULL),(229,44,58,'2026-08-30','2026-09-13','returned',0,3,NULL),(230,207,29,'2026-08-31','2026-09-14','returned',0,2,NULL),(231,162,40,'2026-08-31','2026-09-14','returned',0,3,NULL),(232,18,62,'2026-08-31','2026-09-14','returned',0,2,NULL),(233,13,36,'2026-09-01','2026-09-15','returned',0,3,NULL),(234,223,9,'2026-09-01','2026-09-15','returned',0,2,NULL),(235,2,6,'2026-09-01','2026-09-15','returned',0,3,NULL),(236,196,35,'2026-09-01','2026-09-15','returned',0,2,NULL),(237,50,5,'2026-09-01','2026-09-15','returned',0,2,NULL),(238,45,24,'2026-09-01','2026-09-15','returned',0,3,NULL),(239,128,62,'2026-09-01','2026-09-15','returned',0,2,NULL),(240,8,11,'2026-09-02','2026-09-16','returned',0,3,NULL),(241,40,72,'2026-09-02','2026-09-16','returned',0,3,NULL),(242,201,62,'2026-09-02','2026-09-16','returned',0,3,NULL),(243,226,4,'2026-09-02','2026-09-16','returned',0,3,NULL),(244,86,19,'2026-09-02','2026-09-16','returned',0,3,NULL),(245,171,31,'2026-09-02','2026-09-16','returned',0,2,NULL),(246,122,74,'2026-09-03','2026-09-17','returned',0,3,NULL),(247,34,14,'2026-09-03','2026-09-17','returned',0,2,NULL),(248,228,78,'2026-09-03','2026-09-17','returned',0,2,NULL),(249,101,72,'2026-09-03','2026-09-17','returned',0,3,NULL),(250,203,6,'2026-09-04','2026-09-18','returned',0,3,NULL),(251,139,30,'2026-09-04','2026-09-18','returned',0,3,NULL),(252,87,30,'2026-09-04','2026-09-18','returned',0,2,NULL),(253,185,57,'2026-09-04','2026-09-18','returned',0,2,NULL),(254,141,78,'2026-09-04','2026-09-18','returned',0,2,NULL),(255,97,71,'2026-09-05','2026-09-19','returned',0,2,NULL),(256,152,80,'2026-09-05','2026-09-19','returned',0,2,NULL),(257,26,46,'2026-09-05','2026-09-19','returned',0,3,NULL),(258,225,84,'2026-09-05','2026-09-19','returned',0,2,NULL),(259,2,75,'2026-09-05','2026-09-19','returned',0,2,NULL),(260,14,47,'2026-09-05','2026-09-19','returned',0,3,NULL),(261,217,68,'2026-09-05','2026-09-19','returned',0,2,NULL),(262,173,83,'2026-09-06','2026-09-20','returned',0,2,NULL),(263,56,26,'2026-09-06','2026-09-20','returned',0,2,NULL),(264,161,78,'2026-09-06','2026-09-20','returned',0,2,NULL),(265,51,84,'2026-09-06','2026-09-20','returned',0,2,NULL),(266,103,56,'2026-09-07','2026-09-21','returned',0,3,NULL),(267,131,20,'2026-09-07','2026-09-21','returned',0,3,NULL),(268,133,82,'2026-09-07','2026-09-21','returned',0,2,NULL),(269,73,22,'2026-09-07','2026-09-21','returned',0,3,NULL),(270,137,51,'2026-09-08','2026-09-22','returned',0,2,NULL),(271,151,53,'2026-09-08','2026-09-22','returned',0,3,NULL),(272,155,61,'2026-09-08','2026-09-22','returned',0,3,NULL),(273,17,68,'2026-09-08','2026-09-22','returned',0,2,NULL),(274,174,11,'2026-09-08','2026-09-22','returned',0,3,NULL),(275,201,31,'2026-09-09','2026-09-23','returned',0,2,NULL),(276,132,33,'2026-09-09','2026-09-23','returned',0,2,NULL),(277,176,28,'2026-09-09','2026-09-23','returned',0,2,NULL),(278,28,55,'2026-09-10','2026-09-24','returned',0,2,NULL),(279,69,5,'2026-09-10','2026-09-24','returned',0,2,NULL),(280,35,60,'2026-09-10','2026-09-24','returned',0,2,NULL),(281,65,4,'2026-09-10','2026-09-24','returned',0,2,NULL),(282,216,29,'2026-09-11','2026-09-25','returned',0,2,NULL),(283,225,16,'2026-09-11','2026-09-25','returned',0,3,NULL),(284,115,51,'2026-09-11','2026-09-25','returned',0,2,NULL),(285,105,42,'2026-09-11','2026-09-25','returned',0,2,NULL),(286,18,78,'2026-09-11','2026-09-25','returned',0,3,NULL),(287,187,14,'2026-09-11','2026-09-25','returned',0,2,NULL),(288,186,76,'2026-09-12','2026-09-26','returned',0,2,NULL),(289,184,84,'2026-09-12','2026-09-26','returned',0,3,NULL),(290,202,19,'2026-09-12','2026-09-26','returned',0,2,NULL),(291,152,43,'2026-09-12','2026-09-26','returned',0,3,NULL),(292,2,77,'2026-09-12','2026-09-26','returned',0,2,NULL),(293,236,26,'2026-09-13','2026-09-27','returned',0,3,NULL),(294,96,65,'2026-09-13','2026-09-27','returned',0,3,NULL),(295,9,36,'2026-09-13','2026-09-27','returned',0,2,NULL),(296,118,71,'2026-09-13','2026-09-27','returned',0,2,NULL),(297,94,31,'2026-09-13','2026-09-27','returned',0,3,NULL),(298,66,60,'2026-09-14','2026-09-28','returned',0,2,NULL),(299,55,18,'2026-09-14','2026-09-28','returned',0,3,NULL),(300,200,80,'2026-09-14','2026-09-28','returned',0,2,NULL),(301,103,56,'2026-09-14','2026-09-28','returned',0,3,NULL),(302,194,18,'2026-09-15','2026-09-29','returned',0,2,NULL),(303,15,77,'2026-09-15','2026-09-29','returned',0,3,NULL),(304,6,68,'2026-09-15','2026-09-29','returned',0,3,NULL),(305,25,83,'2026-09-15','2026-09-29','returned',0,3,NULL),(306,74,31,'2026-09-15','2026-09-29','returned',0,3,NULL),(307,63,19,'2026-09-16','2026-09-30','returned',0,2,NULL),(308,75,40,'2026-09-16','2026-09-30','returned',0,2,NULL),(309,183,65,'2026-09-16','2026-09-30','returned',0,2,NULL),(310,212,61,'2026-09-16','2026-09-30','returned',0,2,NULL),(311,72,83,'2026-09-16','2026-09-30','returned',0,3,NULL),(312,130,20,'2026-09-17','2026-10-01','returned',0,3,NULL),(313,114,61,'2026-09-17','2026-10-01','returned',0,3,NULL),(314,149,10,'2026-09-17','2026-10-01','returned',0,2,NULL),(315,3,51,'2026-09-18','2026-10-02','returned',0,2,NULL),(316,123,16,'2026-09-18','2026-10-02','returned',0,2,NULL),(317,188,55,'2026-09-18','2026-10-02','returned',0,2,NULL),(318,171,41,'2026-09-18','2026-10-02','returned',0,2,NULL),(319,115,67,'2026-09-18','2026-10-02','returned',0,2,NULL),(320,1,7,'2026-09-19','2026-10-03','returned',0,3,NULL),(321,67,6,'2026-09-19','2026-10-03','returned',0,3,NULL),(322,112,42,'2026-09-19','2026-10-03','returned',0,2,NULL),(323,17,55,'2026-09-19','2026-10-03','returned',0,2,NULL),(324,181,22,'2026-09-19','2026-10-03','returned',0,2,NULL),(325,226,7,'2026-09-20','2026-10-04','returned',0,3,NULL),(326,93,20,'2026-09-20','2026-10-04','returned',0,3,NULL),(327,227,6,'2026-09-20','2026-10-04','returned',0,2,NULL),(328,138,30,'2026-09-20','2026-10-04','returned',0,3,NULL),(329,207,51,'2026-09-20','2026-10-04','returned',0,3,NULL),(330,217,10,'2026-09-20','2026-10-04','returned',0,2,NULL),(331,203,56,'2026-09-21','2026-10-05','returned',0,3,NULL),(332,2,62,'2026-09-21','2026-10-05','returned',0,2,NULL),(333,31,46,'2026-09-21','2026-10-05','returned',0,3,NULL),(334,73,63,'2026-09-21','2026-10-05','returned',0,2,NULL),(335,131,4,'2026-09-22','2026-10-06','returned',0,3,NULL),(336,124,11,'2026-09-22','2026-10-06','returned',0,2,NULL),(337,41,68,'2026-09-22','2026-10-06','returned',0,2,NULL),(338,158,77,'2026-09-22','2026-10-06','returned',0,3,NULL),(339,176,68,'2026-09-22','2026-10-06','returned',0,2,NULL),(340,153,77,'2026-09-22','2026-10-06','returned',0,3,NULL),(341,132,68,'2026-09-22','2026-10-06','returned',0,3,NULL),(342,87,70,'2026-09-23','2026-10-07','returned',0,3,NULL),(343,54,14,'2026-09-23','2026-10-07','returned',0,3,NULL),(344,204,6,'2026-09-23','2026-10-07','returned',0,2,NULL),(345,49,72,'2026-09-24','2026-10-08','returned',0,2,NULL),(346,122,60,'2026-09-24','2026-10-08','returned',0,2,NULL),(347,36,22,'2026-09-24','2026-10-08','returned',0,3,NULL),(348,120,14,'2026-09-24','2026-10-08','returned',0,3,NULL),(349,211,12,'2026-09-24','2026-10-08','returned',0,2,NULL),(350,201,79,'2026-09-24','2026-10-08','returned',0,2,NULL),(351,171,72,'2026-09-25','2026-10-09','returned',0,3,NULL),(352,121,83,'2026-09-25','2026-10-09','returned',0,2,NULL),(353,237,71,'2026-09-25','2026-10-09','returned',0,3,NULL),(354,195,71,'2026-09-25','2026-10-09','returned',0,2,NULL),(355,103,7,'2026-09-25','2026-10-09','returned',0,3,NULL),(356,5,29,'2026-09-25','2026-10-09','returned',0,3,NULL),(357,228,16,'2026-09-25','2026-10-09','returned',0,3,NULL),(358,19,31,'2026-09-26','2026-10-10','returned',0,3,NULL),(359,118,22,'2026-09-26','2026-10-10','returned',0,3,NULL),(360,184,36,'2026-09-26','2026-10-10','returned',0,3,NULL),(361,220,77,'2026-09-26','2026-10-10','returned',0,3,NULL),(362,21,75,'2026-09-27','2026-10-11','returned',0,3,NULL),(363,92,26,'2026-09-27','2026-10-11','returned',0,2,NULL),(364,122,23,'2026-09-27','2026-10-11','returned',0,2,NULL),(365,154,62,'2026-09-27','2026-10-11','returned',0,3,NULL),(366,148,48,'2026-09-27','2026-10-11','returned',0,2,NULL),(367,190,79,'2026-09-28','2026-10-12','returned',0,3,NULL),(368,156,7,'2026-09-28','2026-10-12','returned',0,2,NULL),(369,110,30,'2026-09-28','2026-10-12','returned',0,2,NULL),(370,24,80,'2026-09-28','2026-10-12','returned',0,3,NULL),(371,128,30,'2026-09-29','2026-10-13','returned',0,2,NULL),(372,116,35,'2026-09-29','2026-10-13','returned',0,2,NULL),(373,214,81,'2026-09-29','2026-10-13','returned',0,2,NULL),(374,96,18,'2026-09-29','2026-10-13','returned',0,3,NULL),(375,172,31,'2026-09-30','2026-10-14','returned',0,3,NULL),(376,200,80,'2026-09-30','2026-10-14','returned',0,2,NULL),(377,73,35,'2026-09-30','2026-10-14','returned',0,2,NULL),(378,83,51,'2026-09-30','2026-10-14','returned',0,2,NULL),(379,23,46,'2026-10-01','2026-10-15','returned',0,3,NULL),(380,194,19,'2026-10-01','2026-10-15','returned',0,3,NULL),(381,58,23,'2026-10-01','2026-10-15','returned',0,3,NULL),(382,187,58,'2026-10-01','2026-10-15','returned',0,2,NULL),(383,182,83,'2026-10-01','2026-10-15','returned',0,2,NULL),(384,217,55,'2026-10-01','2026-10-15','returned',0,2,NULL),(385,104,7,'2026-10-02','2026-10-16','returned',0,2,NULL),(386,136,28,'2026-10-02','2026-10-16','returned',0,3,NULL),(387,192,12,'2026-10-02','2026-10-16','returned',0,3,NULL),(388,6,68,'2026-10-02','2026-10-16','returned',0,3,NULL),(389,201,72,'2026-10-03','2026-10-17','returned',0,3,NULL),(390,36,22,'2026-10-03','2026-10-17','returned',0,2,NULL),(391,123,84,'2026-10-03','2026-10-17','returned',0,3,NULL),(392,3,83,'2026-10-03','2026-10-17','returned',0,2,NULL),(393,140,51,'2026-10-03','2026-10-17','returned',0,2,NULL),(394,30,17,'2026-10-03','2026-10-17','returned',0,3,NULL),(395,17,68,'2026-10-03','2026-10-17','returned',0,2,NULL),(396,12,62,'2026-10-04','2026-10-18','returned',0,3,NULL),(397,233,24,'2026-10-04','2026-10-18','returned',0,3,NULL),(398,88,83,'2026-10-04','2026-10-18','returned',0,3,NULL),(399,161,78,'2026-10-04','2026-10-18','returned',0,2,NULL),(400,107,55,'2026-10-05','2026-10-19','returned',0,2,NULL),(401,151,11,'2026-10-05','2026-10-19','returned',0,2,NULL),(402,1,75,'2026-10-05','2026-10-19','returned',0,2,NULL),(403,137,51,'2026-10-06','2026-10-20','returned',0,2,NULL),(404,15,49,'2026-10-06','2026-10-20','returned',0,3,NULL),(405,86,4,'2026-10-06','2026-10-20','returned',0,2,NULL),(406,2,7,'2026-10-06','2026-10-20','returned',0,3,NULL),(407,122,65,'2026-10-06','2026-10-20','returned',0,2,NULL),(408,212,62,'2026-10-07','2026-10-21','returned',0,2,NULL),(409,91,23,'2026-10-07','2026-10-21','returned',0,2,NULL),(410,169,20,'2026-10-07','2026-10-21','returned',0,3,NULL),(411,98,5,'2026-10-07','2026-10-21','returned',0,3,NULL),(412,138,61,'2026-10-07','2026-10-21','returned',0,3,NULL),(413,193,35,'2026-10-07','2026-10-21','returned',0,3,NULL),(414,173,5,'2026-10-07','2026-10-21','returned',0,2,NULL),(415,186,29,'2026-10-08','2026-10-22','returned',0,2,NULL),(416,214,11,'2026-10-08','2026-10-22','returned',0,2,NULL),(417,75,14,'2026-10-08','2026-10-22','returned',0,2,NULL),(418,65,22,'2026-10-08','2026-10-22','returned',0,3,NULL),(419,31,4,'2026-10-08','2026-10-22','returned',0,2,NULL),(420,164,31,'2026-10-08','2026-10-22','returned',0,2,NULL),(421,230,20,'2026-10-08','2026-10-22','returned',0,2,NULL),(422,191,14,'2026-10-09','2026-10-23','returned',0,3,NULL),(423,17,55,'2026-10-09','2026-10-23','returned',0,3,NULL),(424,220,22,'2026-10-09','2026-10-23','returned',0,3,NULL),(425,27,41,'2026-10-09','2026-10-23','returned',0,2,NULL),(426,23,75,'2026-10-10','2026-10-24','returned',0,3,NULL),(427,207,11,'2026-10-10','2026-10-24','returned',0,2,NULL),(428,141,36,'2026-10-10','2026-10-24','returned',0,3,NULL),(429,163,64,'2026-10-10','2026-10-24','returned',0,3,NULL),(430,124,4,'2026-10-10','2026-10-24','returned',0,2,NULL),(431,146,10,'2026-10-10','2026-10-24','returned',0,3,NULL),(432,90,65,'2026-10-11','2026-10-25','returned',0,2,NULL),(433,140,42,'2026-10-11','2026-10-25','returned',0,2,NULL),(434,231,20,'2026-10-11','2026-10-25','returned',0,3,NULL),(435,69,68,'2026-10-11','2026-10-25','returned',0,3,NULL),(436,114,35,'2026-10-11','2026-10-25','returned',0,2,NULL),(437,178,80,'2026-10-11','2026-10-25','returned',0,3,NULL),(438,24,72,'2026-10-12','2026-10-26','returned',0,2,NULL),(439,49,24,'2026-10-12','2026-10-26','returned',0,3,NULL),(440,4,22,'2026-10-12','2026-10-26','returned',0,3,NULL),(441,208,77,'2026-10-12','2026-10-26','returned',0,3,NULL),(442,30,78,'2026-10-13','2026-10-27','returned',0,2,NULL),(443,209,22,'2026-10-13','2026-10-27','returned',0,2,NULL),(444,65,76,'2026-10-13','2026-10-27','returned',0,3,NULL),(445,47,55,'2026-10-13','2026-10-27','returned',0,2,NULL),(446,155,30,'2026-10-13','2026-10-27','returned',0,3,NULL),(447,134,28,'2026-10-13','2026-10-27','returned',0,3,NULL),(448,205,77,'2026-10-13','2026-10-27','returned',0,2,NULL),(449,96,71,'2026-10-14','2026-10-28','returned',0,2,NULL),(450,162,17,'2026-10-14','2026-10-28','returned',0,2,NULL),(451,116,11,'2026-10-14','2026-10-28','returned',0,3,NULL),(452,228,16,'2026-10-14','2026-10-28','returned',0,3,NULL),(453,217,71,'2026-10-14','2026-10-28','returned',0,2,NULL),(454,163,24,'2026-10-14','2026-10-28','returned',0,3,NULL),(455,149,20,'2026-10-15','2026-10-29','returned',0,3,NULL),(456,227,19,'2026-10-15','2026-10-29','returned',0,3,NULL),(457,29,33,'2026-10-15','2026-10-29','returned',0,3,NULL),(458,123,55,'2026-10-15','2026-10-29','returned',0,3,NULL),(459,92,26,'2026-10-15','2026-10-29','returned',0,2,NULL),(460,202,80,'2026-10-15','2026-10-29','returned',0,2,NULL),(461,218,58,'2026-10-16','2026-10-30','returned',0,2,NULL),(462,180,19,'2026-10-16','2026-10-30','returned',0,3,NULL),(463,16,51,'2026-10-16','2026-10-30','returned',0,2,NULL),(464,160,47,'2026-10-16','2026-10-30','returned',0,2,NULL),(465,207,78,'2026-10-17','2026-10-31','returned',0,2,NULL),(466,1,42,'2026-10-17','2026-10-31','returned',0,2,NULL),(467,234,12,'2026-10-17','2026-10-31','returned',0,3,NULL),(468,210,40,'2026-10-18','2026-11-01','returned',0,2,NULL),(469,21,51,'2026-10-18','2026-11-01','returned',0,3,NULL),(470,144,83,'2026-10-18','2026-11-01','returned',0,3,NULL),(471,75,26,'2026-10-18','2026-11-01','returned',0,3,NULL),(472,181,22,'2026-10-19','2026-11-02','returned',0,2,NULL),(473,86,60,'2026-10-19','2026-11-02','returned',0,2,NULL),(474,118,33,'2026-10-19','2026-11-02','returned',0,2,NULL),(475,57,40,'2026-10-19','2026-11-02','returned',0,3,NULL),(476,122,20,'2026-10-19','2026-11-02','returned',0,2,NULL),(477,58,18,'2026-10-19','2026-11-02','returned',0,3,NULL),(478,139,30,'2026-10-19','2026-11-02','returned',0,2,NULL),(479,179,67,'2026-10-20','2026-11-03','returned',0,2,NULL),(480,70,16,'2026-10-20','2026-11-03','returned',0,3,NULL),(481,115,4,'2026-10-20','2026-11-03','returned',0,3,NULL),(482,54,14,'2026-10-20','2026-11-03','returned',0,2,NULL),(483,97,45,'2026-10-20','2026-11-03','returned',0,2,NULL),(484,56,51,'2026-10-21','2026-11-04','returned',0,2,NULL),(485,120,14,'2026-10-21','2026-11-04','returned',0,2,NULL),(486,170,65,'2026-10-21','2026-11-04','returned',0,2,NULL),(487,192,83,'2026-10-21','2026-11-04','returned',0,2,NULL),(488,171,24,'2026-10-22','2026-11-05','returned',0,2,NULL),(489,116,62,'2026-10-22','2026-11-05','returned',0,3,NULL),(490,5,40,'2026-10-22','2026-11-05','returned',0,3,NULL),(491,73,71,'2026-10-22','2026-11-05','returned',0,2,NULL),(492,162,18,'2026-10-22','2026-11-05','returned',0,3,NULL),(493,17,23,'2026-10-22','2026-11-05','returned',0,2,NULL),(494,173,79,'2026-10-23','2026-11-06','returned',0,3,NULL),(495,178,80,'2026-10-23','2026-11-06','returned',0,2,NULL),(496,87,55,'2026-10-23','2026-11-06','returned',0,2,NULL),(497,11,5,'2026-10-24','2026-11-07','returned',0,2,NULL),(498,152,6,'2026-10-24','2026-11-07','returned',0,2,NULL),(499,40,72,'2026-10-24','2026-11-07','returned',0,3,NULL),(500,32,74,'2026-10-24','2026-11-07','returned',0,3,NULL),(501,153,71,'2026-10-25','2026-11-08','returned',0,3,NULL),(502,48,60,'2026-10-25','2026-11-08','returned',0,3,NULL),(503,137,62,'2026-10-25','2026-11-08','returned',0,3,NULL),(504,194,62,'2026-10-26','2026-11-09','active',0,2,NULL),(505,123,36,'2026-10-26','2026-11-09','returned',0,2,NULL),(506,122,76,'2026-10-26','2026-11-09','returned',0,3,NULL),(507,5,78,'2026-10-26','2026-11-09','returned',0,3,NULL),(508,228,55,'2026-10-26','2026-11-09','returned',0,2,NULL),(509,27,31,'2026-10-26','2026-11-09','returned',0,2,NULL),(510,19,80,'2026-10-27','2026-11-10','returned',0,2,NULL),(511,42,29,'2026-10-27','2026-11-10','returned',0,3,NULL),(512,169,20,'2026-10-27','2026-11-10','returned',0,3,NULL),(513,23,23,'2026-10-27','2026-11-10','returned',0,2,NULL),(514,174,75,'2026-10-27','2026-11-10','returned',0,3,NULL),(515,212,70,'2026-10-27','2026-11-10','returned',0,3,NULL),(516,74,61,'2026-10-28','2026-11-11','returned',0,2,NULL),(517,58,11,'2026-10-28','2026-11-11','returned',0,3,NULL),(518,195,71,'2026-10-28','2026-11-11','returned',0,2,NULL),(519,170,82,'2026-10-29','2026-11-12','returned',0,2,NULL),(520,9,22,'2026-10-29','2026-11-12','returned',0,2,NULL),(521,96,60,'2026-10-29','2026-11-12','returned',0,3,NULL),(522,3,19,'2026-10-29','2026-11-12','returned',0,3,NULL),(523,73,5,'2026-10-30','2026-11-13','returned',0,2,NULL),(524,134,45,'2026-10-30','2026-11-13','returned',0,3,NULL),(525,49,31,'2026-10-30','2026-11-13','returned',0,3,NULL),(526,18,36,'2026-10-30','2026-11-13','returned',0,2,NULL),(527,217,10,'2026-10-31','2026-11-14','returned',0,3,NULL),(528,104,7,'2026-10-31','2026-11-14','returned',0,3,NULL),(529,140,62,'2026-10-31','2026-11-14','returned',0,3,NULL),(530,206,29,'2026-10-31','2026-11-14','returned',0,3,NULL),(531,175,65,'2026-10-31','2026-11-14','returned',0,3,NULL),(532,84,41,'2026-10-31','2026-11-14','returned',0,2,NULL),(533,202,64,'2026-10-31','2026-11-14','returned',0,3,NULL),(534,186,68,'2026-11-01','2026-11-15','returned',0,2,NULL),(535,183,75,'2026-11-01','2026-11-15','returned',0,2,NULL),(536,181,83,'2026-11-01','2026-11-15','returned',0,3,NULL),(537,147,80,'2026-11-01','2026-11-15','returned',0,3,NULL),(538,214,74,'2026-11-02','2026-11-16','returned',0,3,NULL),(539,201,31,'2026-11-02','2026-11-16','returned',0,3,NULL),(540,131,9,'2026-11-02','2026-11-16','returned',0,2,NULL),(541,130,46,'2026-11-02','2026-11-16','returned',0,3,NULL),(542,13,50,'2026-11-02','2026-11-16','returned',0,2,NULL),(543,138,51,'2026-11-02','2026-11-16','returned',0,2,NULL),(544,54,83,'2026-11-02','2026-11-16','returned',0,3,NULL),(545,26,48,'2026-11-03','2026-11-17','returned',0,3,NULL),(546,187,20,'2026-11-03','2026-11-17','returned',0,3,NULL),(547,231,76,'2026-11-03','2026-11-17','returned',0,2,NULL),(548,158,29,'2026-11-03','2026-11-17','returned',0,3,NULL),(549,78,31,'2026-11-04','2026-11-18','returned',0,2,NULL),(550,103,6,'2026-11-04','2026-11-18','returned',0,3,NULL),(551,4,77,'2026-11-04','2026-11-18','returned',0,3,NULL),(552,137,5,'2026-11-05','2026-11-19','returned',0,2,NULL),(553,96,60,'2026-11-05','2026-11-19','returned',0,2,NULL),(554,36,83,'2026-11-05','2026-11-19','returned',0,2,NULL),(555,75,80,'2026-11-05','2026-11-19','returned',0,3,NULL),(556,127,61,'2026-11-05','2026-11-19','returned',0,2,NULL),(557,182,22,'2026-11-06','2026-11-20','returned',0,2,NULL),(558,210,10,'2026-11-06','2026-11-20','returned',0,2,NULL),(559,73,62,'2026-11-06','2026-11-20','returned',0,2,NULL),(560,211,5,'2026-11-06','2026-11-20','returned',0,2,NULL),(561,72,76,'2026-11-06','2026-11-20','returned',0,3,NULL),(562,149,53,'2026-11-06','2026-11-20','returned',0,2,NULL),(563,188,68,'2026-11-06','2026-11-20','returned',0,2,NULL),(564,116,20,'2026-11-07','2026-11-21','returned',0,3,NULL),(565,97,28,'2026-11-07','2026-11-21','returned',0,3,NULL),(566,215,46,'2026-11-07','2026-11-21','returned',0,2,NULL),(567,105,16,'2026-11-07','2026-11-21','returned',0,3,NULL),(568,102,14,'2026-11-07','2026-11-21','returned',0,2,NULL),(569,28,48,'2026-11-07','2026-11-21','returned',0,3,NULL),(570,15,83,'2026-11-08','2026-11-22','returned',0,2,NULL),(571,169,4,'2026-11-08','2026-11-22','returned',0,3,NULL),(572,228,84,'2026-11-08','2026-11-22','active',0,3,NULL),(573,86,11,'2026-11-08','2026-11-22','returned',0,3,NULL),(574,1,5,'2026-11-09','2026-11-23','returned',0,3,NULL),(575,207,72,'2026-11-09','2026-11-23','returned',0,2,NULL),(576,118,20,'2026-11-09','2026-11-23','returned',0,2,NULL),(577,217,68,'2026-11-10','2026-11-24','returned',0,2,NULL),(578,14,14,'2026-11-10','2026-11-24','returned',0,3,NULL),(579,17,57,'2026-11-10','2026-11-24','returned',0,2,NULL),(580,90,65,'2026-11-10','2026-11-24','returned',0,2,NULL),(581,48,28,'2026-11-10','2026-11-24','returned',0,3,NULL),(582,66,7,'2026-11-10','2026-11-24','returned',0,2,NULL),(583,69,61,'2026-11-10','2026-11-24','returned',0,2,NULL),(584,87,43,'2026-11-11','2026-11-25','returned',0,3,NULL),(585,224,58,'2026-11-11','2026-11-25','returned',0,2,NULL),(586,68,72,'2026-11-11','2026-11-25','returned',0,3,NULL),(587,191,71,'2026-11-11','2026-11-25','returned',0,2,NULL),(588,80,31,'2026-11-11','2026-11-25','returned',0,3,NULL),(589,24,64,'2026-11-11','2026-11-25','returned',0,3,NULL),(590,18,41,'2026-11-11','2026-11-25','returned',0,3,NULL),(591,23,53,'2026-11-12','2026-11-26','returned',0,3,NULL),(592,49,5,'2026-11-12','2026-11-26','returned',0,3,NULL),(593,134,19,'2026-11-12','2026-11-26','returned',0,2,NULL),(594,43,18,'2026-11-12','2026-11-26','returned',0,2,NULL),(595,67,75,'2026-11-12','2026-11-26','returned',0,2,NULL),(596,47,45,'2026-11-12','2026-11-26','active',0,2,NULL),(597,75,40,'2026-11-12','2026-11-26','returned',0,2,NULL),(598,188,68,'2026-11-13','2026-11-27','returned',0,3,NULL),(599,195,71,'2026-11-13','2026-11-27','returned',0,3,NULL),(600,65,60,'2026-11-13','2026-11-27','returned',0,3,NULL),(601,31,60,'2026-11-13','2026-11-27','returned',0,3,NULL),(602,108,14,'2026-11-13','2026-11-27','returned',0,2,NULL),(603,225,33,'2026-11-14','2026-11-28','returned',0,3,NULL),(604,88,29,'2026-11-14','2026-11-28','returned',0,2,NULL),(605,52,16,'2026-11-14','2026-11-28','returned',0,2,NULL),(606,6,82,'2026-11-14','2026-11-28','returned',0,2,NULL),(607,115,32,'2026-11-14','2026-11-28','returned',0,2,NULL),(608,39,77,'2026-11-14','2026-11-28','returned',0,3,NULL),(609,33,19,'2026-11-14','2026-11-28','returned',0,3,NULL),(610,24,43,'2026-11-15','2026-11-29','returned',0,2,NULL),(611,202,35,'2026-11-15','2026-11-29','returned',0,3,NULL),(612,231,26,'2026-11-15','2026-11-29','returned',0,2,NULL),(613,106,50,'2026-11-15','2026-11-29','returned',0,2,NULL),(614,131,16,'2026-11-15','2026-11-29','returned',0,3,NULL),(615,50,72,'2026-11-15','2026-11-29','active',0,2,NULL),(616,79,23,'2026-11-16','2026-11-30','returned',0,2,NULL),(617,5,30,'2026-11-16','2026-11-30','returned',0,3,NULL),(618,19,80,'2026-11-16','2026-11-30','returned',0,2,NULL),(619,23,36,'2026-11-16','2026-11-30','active',0,2,NULL),(620,96,60,'2026-11-17','2026-12-01','returned',0,3,NULL),(621,135,50,'2026-11-17','2026-12-01','returned',0,2,NULL),(622,137,11,'2026-11-17','2026-12-01','returned',0,2,NULL),(623,10,22,'2026-11-18','2026-12-02','returned',0,2,NULL),(624,54,48,'2026-11-18','2026-12-02','returned',0,3,NULL),(625,40,67,'2026-11-18','2026-12-02','returned',0,2,NULL),(626,98,7,'2026-11-18','2026-12-02','returned',0,3,NULL),(627,11,33,'2026-11-18','2026-12-02','returned',0,3,NULL),(628,92,72,'2026-11-18','2026-12-02','returned',0,3,NULL),(629,3,19,'2026-11-18','2026-12-02','returned',0,2,NULL),(630,125,5,'2026-11-19','2026-12-03','active',0,3,NULL),(631,220,31,'2026-11-19','2026-12-03','returned',0,2,NULL),(632,196,30,'2026-11-19','2026-12-03','returned',0,3,NULL),(633,147,36,'2026-11-19','2026-12-03','returned',0,2,NULL),(634,27,77,'2026-11-19','2026-12-03','returned',0,3,NULL),(635,160,78,'2026-11-19','2026-12-03','returned',0,3,NULL),(636,4,51,'2026-11-19','2026-12-03','returned',0,3,NULL),(637,158,4,'2026-11-20','2026-12-04','active',0,2,NULL),(638,12,30,'2026-11-20','2026-12-04','returned',0,2,NULL),(639,149,65,'2026-11-20','2026-12-04','returned',0,2,NULL),(640,16,22,'2026-11-20','2026-12-04','returned',0,3,NULL),(641,86,77,'2026-11-21','2026-12-05','returned',0,3,NULL),(642,75,71,'2026-11-21','2026-12-05','returned',0,2,NULL),(643,33,14,'2026-11-21','2026-12-05','returned',0,3,NULL),(644,21,51,'2026-11-21','2026-12-05','returned',0,3,NULL),(645,110,61,'2026-11-22','2026-12-06','returned',0,2,NULL),(646,37,58,'2026-11-22','2026-12-06','returned',0,2,NULL),(647,208,71,'2026-11-22','2026-12-06','returned',0,3,NULL),(648,34,19,'2026-11-22','2026-12-06','active',0,2,NULL),(649,159,58,'2026-11-22','2026-12-06','returned',0,2,NULL),(650,151,20,'2026-11-22','2026-12-06','returned',0,3,NULL),(651,18,47,'2026-11-22','2026-12-06','returned',0,2,NULL),(652,17,49,'2026-11-23','2026-12-07','returned',0,2,NULL),(653,214,74,'2026-11-23','2026-12-07','returned',0,2,NULL),(654,171,35,'2026-11-23','2026-12-07','returned',0,3,NULL),(655,122,78,'2026-11-23','2026-12-07','returned',0,2,NULL),(656,84,49,'2026-11-23','2026-12-07','returned',0,2,NULL),(657,93,20,'2026-11-23','2026-12-07','returned',0,2,NULL),(658,163,18,'2026-11-23','2026-12-07','active',0,3,NULL),(659,31,60,'2026-11-24','2026-12-08','returned',0,2,NULL),(660,124,64,'2026-11-24','2026-12-08','returned',0,3,NULL),(661,225,84,'2026-11-24','2026-12-08','returned',0,3,NULL),(662,206,83,'2026-11-25','2026-12-09','returned',0,2,NULL),(663,5,74,'2026-11-25','2026-12-09','returned',0,3,NULL),(664,46,80,'2026-11-25','2026-12-09','returned',0,3,NULL),(665,170,20,'2026-11-26','2026-12-10','returned',0,2,NULL),(666,30,78,'2026-11-26','2026-12-10','returned',0,3,NULL),(667,137,11,'2026-11-26','2026-12-10','returned',0,3,NULL),(668,88,75,'2026-11-26','2026-12-10','active',0,2,NULL),(669,234,12,'2026-11-26','2026-12-10','active',0,3,NULL),(670,103,7,'2026-11-26','2026-12-10','returned',0,3,NULL),(671,4,83,'2026-11-26','2026-12-10','active',0,2,NULL),(672,129,31,'2026-11-27','2026-12-11','returned',0,3,NULL),(673,215,20,'2026-11-27','2026-12-11','returned',0,3,NULL),(674,45,78,'2026-11-27','2026-12-11','returned',0,2,NULL),(675,229,55,'2026-11-27','2026-12-11','returned',0,2,NULL),(676,58,40,'2026-11-27','2026-12-11','returned',0,2,NULL),(677,104,7,'2026-11-27','2026-12-11','returned',0,3,NULL),(678,139,32,'2026-11-27','2026-12-11','returned',0,2,NULL),(679,122,7,'2026-11-28','2026-12-12','active',0,3,NULL),(680,20,9,'2026-11-28','2026-12-12','returned',0,3,NULL),(681,231,55,'2026-11-28','2026-12-12','returned',0,2,NULL),(682,190,72,'2026-11-28','2026-12-12','returned',0,3,NULL),(683,75,26,'2026-11-28','2026-12-12','active',0,2,NULL),(684,12,67,'2026-11-28','2026-12-12','active',0,3,NULL),(685,218,77,'2026-11-28','2026-12-12','active',0,2,NULL),(686,43,29,'2026-11-29','2026-12-13','returned',0,2,NULL),(687,15,24,'2026-11-29','2026-12-13','returned',0,2,NULL),(688,188,14,'2026-11-29','2026-12-13','returned',0,2,NULL),(689,66,51,'2026-11-29','2026-12-13','active',0,2,NULL),(690,115,36,'2026-11-29','2026-12-13','returned',0,2,NULL),(691,123,55,'2026-11-29','2026-12-13','returned',0,2,NULL),(692,13,78,'2026-11-30','2026-12-14','returned',0,3,NULL),(693,183,46,'2026-11-30','2026-12-14','returned',0,2,NULL),(694,59,83,'2026-11-30','2026-12-14','returned',0,2,NULL),(695,2,16,'2026-11-30','2026-12-14','returned',0,3,NULL),(696,189,80,'2026-11-30','2026-12-14','returned',0,3,NULL),(697,92,20,'2026-12-01','2026-12-15','active',0,3,NULL),(698,72,82,'2026-12-01','2026-12-15','active',0,3,NULL),(699,74,30,'2026-12-01','2026-12-15','returned',0,2,NULL),(700,141,6,'2026-12-01','2026-12-15','active',0,2,NULL),(701,172,24,'2026-12-01','2026-12-15','returned',0,2,NULL),(702,149,65,'2026-12-01','2026-12-15','returned',0,3,NULL),(703,219,53,'2026-12-02','2026-12-16','returned',0,3,NULL),(704,169,23,'2026-12-02','2026-12-16','returned',0,3,NULL),(705,85,68,'2026-12-02','2026-12-16','returned',0,2,NULL),(706,184,84,'2026-12-02','2026-12-16','returned',0,2,NULL),(707,1,30,'2026-12-02','2026-12-16','active',0,3,NULL),(708,206,4,'2026-12-03','2026-12-17','active',0,3,NULL),(709,214,65,'2026-12-03','2026-12-17','active',0,2,NULL),(710,151,10,'2026-12-03','2026-12-17','returned',0,3,NULL),(711,123,55,'2026-12-03','2026-12-17','active',0,2,NULL),(712,153,80,'2026-12-03','2026-12-17','returned',0,2,NULL),(713,235,48,'2026-12-03','2026-12-17','active',0,3,NULL),(714,3,19,'2026-12-04','2026-12-18','returned',0,2,NULL),(715,156,51,'2026-12-04','2026-12-18','returned',0,2,NULL),(716,175,71,'2026-12-04','2026-12-18','returned',0,3,NULL),(717,33,18,'2026-12-05','2026-12-19','active',0,3,NULL),(718,154,61,'2026-12-05','2026-12-19','active',0,3,NULL),(719,96,71,'2026-12-05','2026-12-19','returned',0,3,NULL),(720,115,30,'2026-12-05','2026-12-19','active',0,2,NULL),(721,53,33,'2026-12-06','2026-12-20','active',0,2,NULL),(722,236,20,'2026-12-06','2026-12-20','active',0,3,NULL),(723,2,51,'2026-12-06','2026-12-20','active',0,3,NULL),(724,106,78,'2026-12-06','2026-12-20','returned',0,2,NULL),(725,215,20,'2026-12-06','2026-12-20','active',0,2,NULL),(726,87,71,'2026-12-07','2026-12-21','active',0,2,NULL),(727,137,11,'2026-12-07','2026-12-21','active',0,3,NULL),(728,116,32,'2026-12-07','2026-12-21','returned',0,2,NULL),(729,17,23,'2026-12-07','2026-12-21','active',0,3,NULL),(730,24,80,'2026-12-07','2026-12-21','returned',0,3,NULL),(731,68,72,'2026-12-08','2026-12-22','active',0,3,NULL),(732,165,77,'2026-12-08','2026-12-22','active',0,2,NULL),(733,45,80,'2026-12-08','2026-12-22','returned',0,2,NULL),(734,90,65,'2026-12-08','2026-12-22','active',0,2,NULL),(735,225,36,'2026-12-08','2026-12-22','returned',0,3,NULL),(736,46,72,'2026-12-09','2026-12-23','active',0,2,NULL),(737,13,78,'2026-12-09','2026-12-23','active',0,2,NULL),(738,147,33,'2026-12-09','2026-12-23','active',0,3,NULL),(739,39,16,'2026-12-09','2026-12-23','active',0,2,NULL),(740,18,36,'2026-12-10','2026-12-24','active',0,3,NULL),(741,131,80,'2026-12-10','2026-12-24','active',0,3,NULL),(742,86,77,'2026-12-10','2026-12-24','returned',0,2,NULL),(743,174,45,'2026-12-10','2026-12-24','active',0,2,NULL),(744,237,76,'2026-12-11','2026-12-25','active',0,2,NULL),(745,191,23,'2026-12-11','2026-12-25','active',0,3,NULL),(746,217,82,'2026-12-11','2026-12-25','active',0,2,NULL),(747,231,40,'2026-12-11','2026-12-25','active',0,3,NULL),(748,169,46,'2026-12-12','2026-12-26','active',0,2,NULL),(749,96,71,'2026-12-12','2026-12-26','active',0,2,NULL),(750,170,11,'2026-12-12','2026-12-26','active',0,2,NULL),(751,51,84,'2026-12-12','2026-12-26','active',0,2,NULL),(752,146,23,'2026-12-12','2026-12-26','returned',0,3,NULL),(753,160,78,'2026-12-12','2026-12-26','active',0,2,NULL),(754,142,78,'2026-12-12','2026-12-26','active',0,3,NULL),(755,36,83,'2026-12-13','2026-12-27','active',0,3,NULL),(756,21,68,'2026-12-13','2026-12-27','active',0,2,NULL),(757,227,6,'2026-12-13','2026-12-27','active',0,2,NULL),(758,103,7,'2026-12-13','2026-12-27','active',0,2,NULL),(759,35,71,'2026-12-14','2026-12-28','active',0,3,NULL),(760,54,55,'2026-12-14','2026-12-28','active',0,2,NULL),(761,211,22,'2026-12-14','2026-12-28','active',0,2,NULL),(762,86,22,'2026-12-14','2026-12-28','active',0,3,NULL),(763,212,83,'2026-12-15','2026-12-29','active',0,3,NULL),(764,188,55,'2026-12-15','2026-12-29','active',0,2,NULL),(765,200,19,'2026-12-15','2026-12-29','active',0,3,NULL),(766,5,9,'2026-12-15','2026-12-29','active',0,3,NULL);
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_loans_before_insert` BEFORE INSERT ON `loans` FOR EACH ROW BEGIN
    DECLARE v_copy_status   VARCHAR(20) DEFAULT NULL;
    DECLARE v_book_id       INT;
    DECLARE v_member_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_max_loans     INT;
    DECLARE v_msg           VARCHAR(255);

    -- defaults ---------------------------------------------------------
    IF NEW.loan_date IS NULL THEN
        SET NEW.loan_date = CURDATE();
    END IF;
    IF NEW.due_date IS NULL THEN
        SET NEW.due_date = DATE_ADD(NEW.loan_date, INTERVAL fn_setting('loan_period_days') DAY);
    END IF;
    SET NEW.status = 'active', NEW.renewal_count = 0;

    IF NEW.loan_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan date cannot be in the future.';
    END IF;

    -- the copy must exist and be on the shelf --------------------------
    SELECT status, book_id INTO v_copy_status, v_book_id
      FROM book_copies WHERE copy_id = NEW.copy_id;
    IF v_copy_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book copy does not exist.';
    END IF;
    IF v_copy_status <> 'available' THEN
        SET v_msg = CONCAT('Copy ', NEW.copy_id, ' is not available (status: ', v_copy_status, ').');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- the member must be allowed to borrow -----------------------------
    SELECT status, max_loans INTO v_member_status, v_max_loans
      FROM members WHERE member_id = NEW.member_id;
    IF v_member_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member does not exist.';
    END IF;
    IF v_member_status <> 'active' THEN
        SET v_msg = CONCAT('Member account is ', v_member_status, '; borrowing is not allowed.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF fn_member_active_loans(NEW.member_id) >= v_max_loans THEN
        SET v_msg = CONCAT('Loan limit reached (', v_max_loans,
                           IF(v_max_loans = 1, ' book', ' books'), '). Return a book first.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF fn_member_unpaid_fines(NEW.member_id) >= fn_setting('fine_block_threshold') THEN
        SET v_msg = CONCAT('Borrowing blocked: unpaid fines of Rs. ',
                           fn_member_unpaid_fines(NEW.member_id), '.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
    IF EXISTS (SELECT 1
                 FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
                WHERE l.member_id = NEW.member_id AND l.status = 'active'
                  AND c.book_id = v_book_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Member already has a copy of this book.';
    END IF;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_loans_after_insert` AFTER INSERT ON `loans` FOR EACH ROW BEGIN
    UPDATE book_copies SET status = 'on_loan' WHERE copy_id = NEW.copy_id;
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
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` char(10) DEFAULT NULL,
  `role` enum('member','librarian','admin') NOT NULL DEFAULT 'member',
  `status` enum('active','suspended','expired') NOT NULL DEFAULT 'active',
  `max_loans` tinyint NOT NULL DEFAULT '3',
  `membership_date` date NOT NULL DEFAULT (curdate()),
  `password_salt` char(16) NOT NULL,
  `password_hash` char(64) NOT NULL,
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `uq_members_email` (`email`),
  CONSTRAINT `chk_members_email` CHECK (regexp_like(`email`,_utf8mb4'^[^@ ]+@[^@ ]+\\.[a-z]{2,}$')),
  CONSTRAINT `chk_members_max_loans` CHECK ((`max_loans` between 1 and 10)),
  CONSTRAINT `chk_members_phone` CHECK (((`phone` is null) or regexp_like(`phone`,_utf8mb4'^[0-9]{10}$')))
) ENGINE=InnoDB AUTO_INCREMENT=102 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `members`
--

LOCK TABLES `members` WRITE;
/*!40000 ALTER TABLE `members` DISABLE KEYS */;
INSERT INTO `members` VALUES (1,'Anita','Deshmukh','admin@library.example.com','9000000001','admin','active',3,'2023-01-02','a4c123b1612dd272','01e2d461e8ba7f800f1364d97deb8e3f1c0ec3a5941fea5931c08890ad3372d5'),(2,'Rakesh','Iyer','librarian@library.example.com','9000000002','librarian','active',3,'2023-01-02','d1371c17149d4395','938c4d2c1e7cd5d0221727812b495ab24afd2e621d29dc95d6038e593e6ba436'),(3,'Sunita','Kale','librarian2@library.example.com','9000000003','librarian','active',3,'2023-01-02','36b3216fdaeeb975','4187c4fbc6bbcbd23850c8cf9b2b047b1bd44247fa28a12aeaf9c913bf586a1b'),(4,'Asha','Kulkarni','demo.member@example.com','9000000004','member','active',3,'2023-01-02','729fae923d5a4fd1','8d313f49719f122cfbfb4933cd099b6553719194660ffa4ed79a111111249ba0'),(5,'Hana','Nair','hana.nair@example.com','9363454626','member','active',3,'2025-06-24','2aabfe228f219e9c','51ca265e2057ed1eb5426a4db8ea687b446d2f4c36121bbc1adb6c80f58c4103'),(6,'Priya','Pillai','priya.pillai@example.com','9787530050','member','active',3,'2023-12-20','b0eb53f16947ccf2','9c5f1d82bdaa79121f1c4289da448eafe4958129f90c103c64cac2c27da21a36'),(7,'Nikhil','Reddy','nikhil.reddy@example.com','9648919840','member','active',3,'2025-10-07','5ec84d8dbc742547','a460766a608e94cb7e62ba9ab52778c91bd2fd11fb659ddf3422663796cfe227'),(8,'Noah','Kim','noah.kim@example.com','9210835799','member','active',3,'2025-07-04','70f58904dba41ecc','54c940f17f39b318638e331bc6eefaaf6a807f3433557ebc7fca0afdd1505422'),(9,'Ishita','Desai','ishita.desai@example.com','9833178205','member','active',3,'2024-01-22','cc3fc1626e53a130','253b43cf8178147d647f068e4edf57b9c29f01c530ce9b7b62a8ba4bbc0fa621'),(10,'Emma','Verma','emma.verma@example.com','9823768583','member','active',3,'2024-03-27','43b026c48bbf33fe','fa9a6ac39866414e34a6c424d37876e6940c7bd90085fe45d2e3eb3e436152c1'),(11,'Sofia','Bose','sofia.bose@example.com','9929817036','member','active',3,'2023-11-07','ff9243a8f506b409','f645d48f2904fe3994fd27dca0b5bdbea4f3bc1108db41a3121996cf775013dc'),(12,'Diya','Mendes','diya.mendes@example.com','9340983943','member','active',3,'2025-10-10','28b5b7a767c76fb0','7bbe23bf905cd9e8da7c1843c4a4f78a4f0f1714e38499d5d34c74395ff9bd1b'),(13,'Elena','Ali','elena.ali@example.com','9327163392','member','suspended',3,'2025-06-04','08f86bebb2737f6a','f5a0ac446801c2c56e367b6f3fbc3141acfedbeca02496f22f36f797c1f96fff'),(14,'Sofia','Khan','sofia.khan@example.com','9145302544','member','active',3,'2023-11-06','6f0fb23c6f5da2ce','a391c74e17dab8d05f448decf8975b848c29f684fde244915753f5d4bdd34d67'),(15,'Leila','Mehta','leila.mehta@example.com','9521657675','member','suspended',3,'2025-03-14','c255404e4fb44003','039eb22832afcdb46493b2afdf8a27042ea055a34358b10c880bdb3ab676f7a2'),(16,'Yusuf','Verma','yusuf.verma@example.com','9807826955','member','active',3,'2023-05-07','4d6608697a8d41be','14d045b4fe5e1c77bb4e38d316ef71cea4d5f279a55d26ac4a465771f76b4926'),(17,'Liam','Bose','liam.bose@example.com','9226931095','member','active',3,'2023-11-03','d440e50454f31af3','feb4094def3735a7eceea9ab3be977aa8bf7140da2172b686925b6e098f54ca9'),(18,'Ananya','Sharma','ananya.sharma@example.com','9524900751','member','active',3,'2024-12-05','176813e02ea68ef7','7380a6aafe7ae40ea8b470f442407be823815bc982dbef2799df9c6d3fedc338'),(19,'Kenji','Chopra','kenji.chopra@example.com','9037526805','member','active',3,'2024-09-25','86e4d3cea27d2693','fdd4c0ac531155dc371c92fe00f11fcee6f7372b48eee477a830e9e4c5912c2e'),(20,'Neha','Rossi','neha.rossi@example.com','9879011251','member','active',3,'2025-06-16','4b484e73cf575dca','570905ca0c8447cf5d1b9a868866e0da60dce05abe042112ee7d348a7e02f2e6'),(21,'Amara','Tanaka','amara.tanaka@example.com','9415249770','member','active',3,'2024-04-08','d6ba2b0aee0ca923','697f0d1e9de7adc112f07bfe040a2c0abd96555b3282d2786d1ad2d758ceeb03'),(22,'Nora','Menon','nora.menon@example.com','9492170788','member','active',3,'2025-08-10','732881584d8c4fa2','203459d6eb933d5473889db54b6b51fb632598d286aa6a81c2e4109fa958c706'),(23,'Riya','Bose','riya.bose@example.com','9337436630','member','active',3,'2024-05-13','815d2802827283e0','d96a44da47bc8687107d3d987031f1f6659bc5323d42ee8f4523787054148471'),(24,'Hana','Mishra','hana.mishra@example.com','9351904708','member','active',3,'2024-07-27','ad84173581569969','0d0f405af120fb38373a031047bdd5ec4f19c837fbc582c9380a9ece84405ff2'),(25,'Aisha','Mishra','aisha.mishra@example.com','9651747260','member','active',3,'2023-02-05','e58b081006f7e3df','637abf354ebc822878a29e18a600e74e2aa5f031918de8b1e432da20fe0fee07'),(26,'Noah','Haddad','noah.haddad@example.com','9496224590','member','active',3,'2023-05-15','c967a64cb14028d5','5b532c1704f3b67e3e73eced1aee3b85fc3d15e0b52d4b157e2f90c438d706f2'),(27,'Ethan','Das','ethan.das@example.com','9405143815','member','active',3,'2025-07-09','12c9791e558e08ba','c7c01322bf91e12d7259f1d0297ded621984502d2254e2c1bb92c73688d2ed2a'),(28,'Yusuf','Mehta','yusuf.mehta@example.com','9443376001','member','active',3,'2023-02-06','a7196b50ac2f8670','7988f2cf6a06124395b34c225904e45b6ee068d193d3440c5ec024832375c3c3'),(29,'Arjun','Iyer','arjun.iyer@example.com','9340751228','member','active',3,'2025-01-17','2824c1c099724caf','2207a0786bc1d16e2d743c71aa14e5cd68762f6f03a2df2a84a2abbe1bb7483b'),(30,'Rahul','Kulkarni','rahul.kulkarni@example.com','9845222504','member','active',3,'2023-06-03','4941d4072014b3ce','8727e4704471521358b4af83cc1f3c9f6c771b30d01d93c209aa0fef9f6bfebd'),(31,'Kenji','Kim','kenji.kim@example.com','9091317570','member','active',3,'2024-01-04','107f80e222f82876','c7744f5c2af77e230eb8eee2bf5425c8df6cd1ba8c633d55f70b6137284b2898'),(32,'Nikhil','Thomas','nikhil.thomas@example.com','9681621048','member','active',3,'2023-01-08','7efc2f91624a8940','751edca2d5436971a0ed82eced499967855ea17d247d4c8e79f340407d33d6c9'),(33,'Rohan','Banerjee','rohan.banerjee@example.com','9540156721','member','active',3,'2024-02-03','f1f836f99eee3692','8d82f51be0721fb1bf2acb10927dcab50c187e6b886b9914c42146e12ff9f9b8'),(34,'Chloe','Gupta','chloe.gupta@example.com','9381146203','member','active',3,'2023-06-25','f09e2e8c662248b4','78add1ef78997f00e47c02f5bfabf8afeca883f4f9f0b520c92323d0950f21a5'),(35,'Lucas','Kim','lucas.kim@example.com','9644797837','member','active',3,'2024-09-19','83b7ffc050fec94d','36e66b25de9d231f137d1837982a7d91bae36e49eb138daad5a425ef6fabf0c5'),(36,'Aarav','Das','aarav.das@example.com','9310417261','member','active',3,'2024-11-22','bca3a0aac36098b2','41c7620d46b0d9c3dab31ff73c182153fa6fb4b5f970706ffc0d0752a7ae4d98'),(37,'Karan','Patel','karan.patel@example.com','9491805350','member','active',3,'2023-10-04','cc2bd818319478da','e55600077aa868aa45ba75a3b4089617e57df503cc6c9f926a8488ac642194ae'),(38,'Nikhil','Gupta','nikhil.gupta@example.com','9390026440','member','active',3,'2025-09-04','6bd0c621de49f145','10f1194f447eadcf00ac6e65ed638e1a4fb6b55903f78de6e3e6e54d9110e88d'),(39,'Vihaan','Larsen','vihaan.larsen@example.com','9725755090','member','suspended',3,'2023-09-08','fda9988c79fc3552','bd8579e8a4175b8bfacadec81bfd8e9b42cfb5deb9977dacd201feb07c46aa6c'),(40,'Lucas','Joshi','lucas.joshi@example.com','9001108753','member','active',3,'2023-08-01','6f7eaed46725a2a7','a9c3904fc3ba4eacd2201d455d093635dd9cc4cd0a78d42a38eb8c4396f5edb1'),(41,'Amara','Reddy','amara.reddy@example.com','9353493686','member','active',3,'2023-07-24','b860dcd6c8a1f8b4','3b3fb3c9e7163138f2634da659d201fedc34ebf6e2412fd2a9333201eff11734'),(42,'Kavya','Pillai','kavya.pillai@example.com','9549352975','member','active',3,'2023-08-15','6287cced9041dff0','b08595631ba2ba55ad1c72997439978bbc168e821e65f541218339f9a529114a'),(43,'Ananya','Menon','ananya.menon@example.com','9410804057','member','active',3,'2024-05-10','2cee737443e21047','8df11907250af814b5c5d36e0fd714082ecdd9e47f319274a6538c0866629858'),(44,'Nora','Mishra','nora.mishra@example.com','9309552111','member','active',3,'2023-07-17','1948d33296c87009','03f2788c4257e6fa2dd12c5a72712542c7f3bc324b7ddf38b8b03782388d44b7'),(45,'Chloe','Silva','chloe.silva@example.com','9604343817','member','active',3,'2023-02-13','e8a7f770d9106fd2','a1253d522e782f4039517fb28aaec555e532b39dccc1384ad6ae1ab4a6b36e2d'),(46,'Noah','Mishra','noah.mishra@example.com','9370730809','member','active',3,'2023-09-13','87db7f1adbc60926','2cda7d32fab3bcdea56ba08d8e17b5b4b85b2f7f188eab355a8eb7f0dee4f390'),(47,'Tanvi','Larsen','tanvi.larsen@example.com','9628720453','member','active',3,'2023-02-13','f6967e7893f57fd1','c52b0b01bb6b51c79a21986813240fe4b074ccd0cb6f534cb508313bdc6e3b84'),(48,'Lucas','Iyer','lucas.iyer@example.com','9268375474','member','active',3,'2023-06-10','4c1604d115cea325','2d488084fd2be5ded43ce2e48fbcaf87bf470d37fa1cd20006240aa2a99827ec'),(49,'Ravi','Desai','ravi.desai@example.com','9881206419','member','active',3,'2024-02-25','a65e19cbae530282','cc77f2689cd3ea7fc398d1b6e79c88eff85148ad0807a57864c3d675d2e95a92'),(50,'Diya','Rao','diya.rao@example.com','9949244214','member','active',3,'2023-02-26','bd36cb9d21f6be6a','e59a14aca5cc8af6a69b256690e3ce9576f23b9a2957447360d59a5319354762'),(51,'Arjun','Mehta','arjun.mehta@example.com','9907014784','member','active',3,'2025-10-21','bf0d7c1c1e21862a','a83228002bacd4f759ddcd48952bcb966342bedaa188600e3adbf8467d5e2467'),(52,'Lucas','Mishra','lucas.mishra@example.com','9200346842','member','suspended',3,'2023-04-10','b8a18a8902073fec','976246f735733290a253072fdc788a04356a23503ddffb8aa2e19c5bf38851c2'),(53,'Vihaan','Mueller','vihaan.mueller@example.com','9548958642','member','active',3,'2023-04-21','8df4f50947aaeb26','2aa09462c6f3510ad7ba6f7e4f41ec095cad389d9754755c24f919419c1b9e89'),(54,'Ravi','Tanaka','ravi.tanaka@example.com',NULL,'member','active',3,'2023-02-17','c57d21fa5d328263','a1f00131542171925752c595ef6832dbc9e16f12aec072868d91f4e61d017286'),(55,'Karan','Fernandes','karan.fernandes@example.com','9317367512','member','active',3,'2024-11-06','dfe574de739988b8','f5ed824b1b62249a692b1c41a415a9d337322a1e7c50818cd464084686e4bceb'),(56,'Samir','Reddy','samir.reddy@example.com',NULL,'member','active',3,'2023-05-20','86e7577496a2c877','8a52b62d91959c24f28625ae4be855cab9d7f179671899fb81f3e50d4f634fa5'),(57,'Aisha','Haddad','aisha.haddad@example.com','9574887810','member','active',3,'2025-02-01','3e130f7eb1973166','405dd0600815f2be231796f3f9ebc5bf1e2258c20ec9d4d34801e189a57cb1c3'),(58,'Elena','Das','elena.das@example.com','9785522853','member','active',3,'2025-06-19','2b5e803b61ba4168','80394a05fe1ea293d8a84a46210fc2a7788d28f6d5dcf9220b207fea701aff39'),(59,'Kenji','Haddad','kenji.haddad@example.com','9326445274','member','active',3,'2023-07-21','160adb59261ff2d3','6889967a335cbff7242e1ff00baf438724ad7a1529bf9553253671de8210a9dd'),(60,'Sofia','Okafor','sofia.okafor@example.com','9034960237','member','active',3,'2023-12-23','c425c8d99d19bdd0','e5efac4d507ec2df643ffd3a03b0dbd1c2c9e64d548a982d1d6d41039a4120cf'),(61,'Aarav','Desai','aarav.desai@example.com','9537910172','member','active',3,'2024-02-25','b6cc60d5d32cbe54','abca2cdc6d032fa9ba486340890b879df8ba7c5e39a91d6243897b8b2e1f3e74'),(62,'Priya','Tanaka','priya.tanaka@example.com','9627973676','member','active',3,'2024-07-20','014c2b54b95523cf','38ed6a224aacdc0c0d6bb6fda9a15ae0d57fe4083bc038dc21cc51723704f557'),(63,'Tanvi','Kim','tanvi.kim@example.com','9504997916','member','active',3,'2023-11-05','6941fa1c257c6f56','a130424f88d88c4eef832aabbbac83a5bfe3cbf5b6c3cf25175e4a70918cf157'),(64,'Meera','Haddad','meera.haddad@example.com',NULL,'member','active',3,'2025-10-14','1c5cb347611a3ce9','5b45b898c2454595c017574c7c1fd4ad388d6087b615810cc1f93ac569a78216'),(65,'Daniel','Rossi','daniel.rossi@example.com','9799517946','member','active',3,'2024-04-05','d97dcbee500fe7ee','0968fc058e021a3cf5d89fbfeec38d3f20bbc5245295a6d264ac9d70e46a6e75'),(66,'Aarav','Kulkarni','aarav.kulkarni@example.com','9775216214','member','active',3,'2024-12-14','5fc324bdb2e1142a','00f9bb7afe4df114f36c6e81ccc1a2df53295a9258cab5ee08538a216d544038'),(67,'Diya','Tanaka','diya.tanaka@example.com','9661205593','member','active',3,'2025-03-18','21c402364f9572b8','e5588ddb654d806cd7a6365297c5bb59c8c65dbff8f892cb20dfb2b1f0af9f68'),(68,'Neha','Chopra','neha.chopra@example.com','9999959654','member','active',3,'2025-07-05','5a8e48f687ab165c','e6f233cc4618bca2f3a37ff0fa534ac66ba6ce6b71bd13c2e84f0e7e3c70a297'),(69,'Yusuf','Gupta','yusuf.gupta@example.com','9885893832','member','suspended',3,'2025-10-24','58ac5831be38cb8c','d457bdcc84c77be2885d7bc2a3d29742d1340c4d9f23285007c2f4d1ddde9261'),(70,'Kabir','Kim','kabir.kim@example.com',NULL,'member','active',3,'2023-05-06','b4ba2e751989a017','92fbf7a7820a5c373244f6fe19741985d4a4faf1bd88da4755723e623fbdc9a8'),(71,'Omar','Desai','omar.desai@example.com','9837612539','member','active',3,'2025-12-06','49ddb14f71010b93','9e4114927ef4482c6a946d80cc6349faf004506579de3ebe738a4f07d1b8e9a3'),(72,'Rohan','Verma','rohan.verma@example.com','9599490452','member','active',3,'2025-12-08','b7d946bf54074e32','9b20899eb1ef72c913e7a5191e22cd3e66b872bec42d0c95ad347a667047861b'),(73,'Lucas','Mehta','lucas.mehta@example.com','9625896649','member','suspended',3,'2025-06-25','48c801bef750110c','86d22becb2a7adc8a7f720bcd330bd387a8c0a09a1740544c379132bc81e556e'),(74,'Mateo','Banerjee','mateo.banerjee@example.com',NULL,'member','active',3,'2023-01-15','57513064d6d59291','3635ddd80419f3d5d825b20419fa6641af2e4e95c0722b5ab9f72f02038d1594'),(75,'Amara','Kulkarni','amara.kulkarni@example.com','9130516167','member','active',3,'2024-06-01','f0cde2e5738713a8','a071ad1062f9a971514f19a56b5f2c5aa3d7e7c11413b4ee726d02af7efe3b1a'),(76,'Ananya','Larsen','ananya.larsen@example.com','9014657612','member','active',3,'2024-06-23','18d8962058765a6c','7d8af00022c0d864999e859744d96462eeed8bba63776b1fb1f21cfc98deb758'),(77,'Vihaan','Kulkarni','vihaan.kulkarni@example.com','9320930654','member','active',3,'2024-08-03','a7cff00d796c2541','e681732e754a2927a7124e7445252be9328702f2394efe378e6e27a1d9d333fa'),(78,'Maya','Thomas','maya.thomas@example.com','9360661324','member','active',3,'2025-12-26','0335b400141212b6','b76703575a80a63fcc1c19fe11fbcdf20766a2d488f79dbf4d66c98934ef03bf'),(79,'Fatima','Haddad','fatima.haddad@example.com',NULL,'member','active',3,'2023-09-25','2c376631129f3436','b78a3f3b5ff26ae6a325f23a6bb644d18c6c8a2c5ad00fff441e24509a7a272d'),(80,'Zara','Fernandes','zara.fernandes@example.com','9402521960','member','active',3,'2024-07-08','9aad80b891baf90d','20d81b545467baffaef672b3d2bbfb50d8772b4bb7d5fede779d2be22abea747'),(81,'Aisha','Verma','aisha.verma@example.com','9915321687','member','active',3,'2023-08-17','0d3bf16295d06910','b30037826406a87847c0d426d1b03fadc290ba6c4e6ebae2dac7d89d6c9ff4ad'),(82,'Fatima','Nair','fatima.nair@example.com','9064173596','member','active',3,'2024-09-12','bf3f5fb85967f532','6d8fc44a9c455119eca90e62882b125d2039e2e92c9b95cb16e0af6156aa8e3d'),(83,'Samir','Mehta','samir.mehta@example.com','9168445584','member','active',3,'2025-02-20','f3ab3cc2d0b698d5','f2e1b47e9112fd9a15c97850bc502d19b53b766a2b473f7ecb19aa7e5a8f3f90'),(84,'Saanvi','Rossi','saanvi.rossi@example.com','9517033699','member','active',3,'2025-07-12','c7e41ba4ea5ee874','ad01aaf6f58a77621e78ad948ff18e71259c2053ba37df8cda580e9f45b5a3cd');
/*!40000 ALTER TABLE `members` ENABLE KEYS */;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_members_after_update` AFTER UPDATE ON `members` FOR EACH ROW BEGIN
    IF NEW.role <> OLD.role THEN
        INSERT INTO audit_log (table_name, action, record_id, details)
        VALUES ('members', 'ROLE', NEW.member_id,
                CONCAT(NEW.email, ': role ', OLD.role, ' -> ', NEW.role));
    END IF;
    IF NEW.status <> OLD.status THEN
        INSERT INTO audit_log (table_name, action, record_id, details)
        VALUES ('members', 'STATUS', NEW.member_id,
                CONCAT(NEW.email, ': status ', OLD.status, ' -> ', NEW.status));
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `returns`
--

DROP TABLE IF EXISTS `returns`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `returns` (
  `return_id` int NOT NULL AUTO_INCREMENT,
  `loan_id` int NOT NULL,
  `return_date` date NOT NULL DEFAULT (curdate()),
  `condition_on_return` enum('good','fair','damaged','lost') NOT NULL DEFAULT 'good',
  `received_by` int DEFAULT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`return_id`),
  UNIQUE KEY `uq_returns_loan` (`loan_id`),
  KEY `fk_returns_received_by` (`received_by`),
  CONSTRAINT `fk_returns_loan` FOREIGN KEY (`loan_id`) REFERENCES `loans` (`loan_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_returns_received_by` FOREIGN KEY (`received_by`) REFERENCES `members` (`member_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=705 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `returns`
--

LOCK TABLES `returns` WRITE;
/*!40000 ALTER TABLE `returns` DISABLE KEYS */;
INSERT INTO `returns` VALUES (1,6,'2026-07-21','good',3,NULL),(2,3,'2026-07-23','good',3,NULL),(3,20,'2026-07-24','good',2,NULL),(4,5,'2026-07-25','good',2,NULL),(5,14,'2026-07-25','fair',2,NULL),(6,24,'2026-07-25','fair',2,NULL),(7,16,'2026-07-28','fair',2,NULL),(8,10,'2026-07-29','good',2,NULL),(9,12,'2026-07-29','good',2,NULL),(10,38,'2026-07-29','good',3,NULL),(11,39,'2026-07-30','fair',3,NULL),(12,2,'2026-07-31','fair',2,NULL),(13,15,'2026-07-31','good',2,NULL),(14,29,'2026-07-31','fair',3,NULL),(15,28,'2026-08-01','good',2,NULL),(16,44,'2026-08-01','good',2,NULL),(17,53,'2026-08-01','good',3,NULL),(18,7,'2026-08-02','good',2,NULL),(19,21,'2026-08-02','fair',3,NULL),(20,37,'2026-08-03','fair',2,NULL),(21,43,'2026-08-03','good',3,NULL),(22,58,'2026-08-03','good',2,NULL),(23,64,'2026-08-03','good',2,NULL),(24,72,'2026-08-03','good',2,NULL),(25,11,'2026-08-04','good',3,NULL),(26,13,'2026-08-04','lost',2,NULL),(27,23,'2026-08-04','fair',3,NULL),(28,30,'2026-08-04','good',2,NULL),(29,56,'2026-08-04','good',3,NULL),(30,40,'2026-08-05','good',2,NULL),(31,41,'2026-08-05','good',3,NULL),(32,47,'2026-08-05','good',2,NULL),(33,82,'2026-08-05','good',2,NULL),(34,31,'2026-08-06','good',2,NULL),(35,34,'2026-08-06','good',2,NULL),(36,35,'2026-08-06','good',3,NULL),(37,74,'2026-08-06','good',3,NULL),(38,1,'2026-08-07','good',2,NULL),(39,36,'2026-08-07','good',3,NULL),(40,45,'2026-08-07','good',2,NULL),(41,49,'2026-08-07','fair',3,NULL),(42,52,'2026-08-07','good',2,NULL),(43,61,'2026-08-07','damaged',3,NULL),(44,92,'2026-08-07','fair',3,NULL),(45,46,'2026-08-08','good',3,NULL),(46,94,'2026-08-08','good',3,NULL),(47,95,'2026-08-08','good',2,NULL),(48,99,'2026-08-08','good',2,NULL),(49,59,'2026-08-09','good',2,NULL),(50,60,'2026-08-09','good',2,NULL),(51,71,'2026-08-09','good',3,NULL),(52,77,'2026-08-09','good',3,NULL),(53,85,'2026-08-09','good',3,NULL),(54,87,'2026-08-09','good',2,NULL),(55,22,'2026-08-10','good',2,NULL),(56,51,'2026-08-10','good',3,NULL),(57,55,'2026-08-10','good',2,NULL),(58,67,'2026-08-10','good',2,NULL),(59,68,'2026-08-10','good',3,NULL),(60,69,'2026-08-10','good',3,NULL),(61,79,'2026-08-10','good',2,NULL),(62,33,'2026-08-11','fair',3,NULL),(63,63,'2026-08-11','good',3,NULL),(64,83,'2026-08-11','good',3,NULL),(65,65,'2026-08-12','good',3,NULL),(66,90,'2026-08-12','good',3,NULL),(67,104,'2026-08-12','fair',3,NULL),(68,8,'2026-08-13','good',2,NULL),(69,9,'2026-08-13','fair',2,NULL),(70,17,'2026-08-13','good',3,NULL),(71,27,'2026-08-13','fair',2,NULL),(72,73,'2026-08-13','good',2,NULL),(73,80,'2026-08-13','good',2,NULL),(74,88,'2026-08-13','fair',3,NULL),(75,125,'2026-08-13','good',2,NULL),(76,70,'2026-08-14','good',2,NULL),(77,116,'2026-08-14','good',2,NULL),(78,4,'2026-08-15','fair',3,NULL),(79,110,'2026-08-15','good',2,NULL),(80,111,'2026-08-15','good',2,NULL),(81,19,'2026-08-16','fair',2,NULL),(82,32,'2026-08-16','good',3,NULL),(83,81,'2026-08-16','good',2,NULL),(84,93,'2026-08-16','good',3,NULL),(85,123,'2026-08-16','damaged',3,NULL),(86,130,'2026-08-16','good',3,NULL),(87,142,'2026-08-16','good',2,NULL),(88,42,'2026-08-17','good',3,NULL),(89,48,'2026-08-17','lost',3,NULL),(90,57,'2026-08-17','good',2,NULL),(91,76,'2026-08-17','good',3,NULL),(92,102,'2026-08-17','fair',3,NULL),(93,112,'2026-08-17','fair',3,NULL),(94,115,'2026-08-17','good',2,NULL),(95,122,'2026-08-17','good',3,NULL),(96,136,'2026-08-17','good',3,NULL),(97,138,'2026-08-17','good',2,NULL),(98,140,'2026-08-17','good',2,NULL),(99,50,'2026-08-18','fair',2,NULL),(100,120,'2026-08-18','good',3,NULL),(101,141,'2026-08-18','good',2,NULL),(102,119,'2026-08-19','damaged',2,NULL),(103,128,'2026-08-19','good',2,NULL),(104,132,'2026-08-19','good',3,NULL),(105,156,'2026-08-19','good',3,NULL),(106,75,'2026-08-20','good',2,NULL),(107,89,'2026-08-20','good',3,NULL),(108,103,'2026-08-20','good',2,NULL),(109,106,'2026-08-20','good',2,NULL),(110,107,'2026-08-20','good',2,NULL),(111,109,'2026-08-20','fair',2,NULL),(112,117,'2026-08-20','good',2,NULL),(113,124,'2026-08-20','damaged',2,NULL),(114,163,'2026-08-20','good',3,NULL),(115,165,'2026-08-20','fair',2,NULL),(116,101,'2026-08-21','good',2,NULL),(117,143,'2026-08-21','fair',3,NULL),(118,100,'2026-08-22','good',3,NULL),(119,121,'2026-08-22','good',3,NULL),(120,153,'2026-08-22','good',2,NULL),(121,168,'2026-08-22','good',3,NULL),(122,170,'2026-08-22','fair',3,NULL),(123,62,'2026-08-23','good',3,NULL),(124,129,'2026-08-23','good',3,NULL),(125,145,'2026-08-23','good',2,NULL),(126,152,'2026-08-23','good',2,NULL),(127,178,'2026-08-23','good',3,NULL),(128,113,'2026-08-24','good',2,NULL),(129,159,'2026-08-24','good',3,NULL),(130,180,'2026-08-24','good',2,NULL),(131,18,'2026-08-25','good',2,NULL),(132,54,'2026-08-25','good',3,NULL),(133,144,'2026-08-25','good',3,NULL),(134,169,'2026-08-25','good',3,NULL),(135,176,'2026-08-25','good',3,NULL),(136,177,'2026-08-25','good',3,NULL),(137,185,'2026-08-25','good',2,NULL),(138,189,'2026-08-25','good',3,NULL),(139,84,'2026-08-26','good',3,NULL),(140,98,'2026-08-26','fair',2,NULL),(141,126,'2026-08-26','fair',3,NULL),(142,135,'2026-08-26','fair',3,NULL),(143,148,'2026-08-26','good',2,NULL),(144,158,'2026-08-26','good',2,NULL),(145,182,'2026-08-26','good',3,NULL),(146,186,'2026-08-26','good',3,NULL),(147,188,'2026-08-26','good',2,NULL),(148,66,'2026-08-27','good',2,NULL),(149,97,'2026-08-27','good',2,NULL),(150,147,'2026-08-27','good',2,NULL),(151,171,'2026-08-27','good',3,NULL),(152,173,'2026-08-27','good',3,NULL),(153,157,'2026-08-28','good',3,NULL),(154,175,'2026-08-28','fair',3,NULL),(155,108,'2026-08-29','good',2,NULL),(156,149,'2026-08-29','good',3,NULL),(157,151,'2026-08-29','good',2,NULL),(158,166,'2026-08-29','good',3,NULL),(159,183,'2026-08-29','good',3,NULL),(160,184,'2026-08-29','good',3,NULL),(161,199,'2026-08-29','good',3,NULL),(162,78,'2026-08-30','good',3,NULL),(163,131,'2026-08-30','good',2,NULL),(164,133,'2026-08-30','good',2,NULL),(165,146,'2026-08-30','fair',3,NULL),(166,150,'2026-08-30','good',2,NULL),(167,191,'2026-08-30','good',3,NULL),(168,196,'2026-08-30','good',2,NULL),(169,207,'2026-08-30','good',2,NULL),(170,86,'2026-08-31','fair',3,NULL),(171,174,'2026-08-31','damaged',3,NULL),(172,181,'2026-08-31','fair',3,NULL),(173,193,'2026-08-31','good',3,NULL),(174,197,'2026-08-31','good',3,NULL),(175,208,'2026-08-31','good',3,NULL),(176,118,'2026-09-01','good',3,NULL),(177,202,'2026-09-01','damaged',2,NULL),(178,218,'2026-09-01','good',3,NULL),(179,91,'2026-09-02','good',3,NULL),(180,187,'2026-09-02','good',3,NULL),(181,192,'2026-09-02','good',3,NULL),(182,209,'2026-09-02','fair',2,NULL),(183,211,'2026-09-02','fair',2,NULL),(184,215,'2026-09-02','fair',2,NULL),(185,179,'2026-09-03','fair',2,NULL),(186,206,'2026-09-03','fair',2,NULL),(187,172,'2026-09-04','fair',2,NULL),(188,194,'2026-09-04','good',2,NULL),(189,204,'2026-09-04','good',2,NULL),(190,231,'2026-09-04','good',2,NULL),(191,235,'2026-09-04','good',2,NULL),(192,105,'2026-09-05','fair',2,NULL),(193,114,'2026-09-05','good',2,NULL),(194,134,'2026-09-05','good',2,NULL),(195,224,'2026-09-05','fair',3,NULL),(196,242,'2026-09-05','good',2,NULL),(197,164,'2026-09-06','good',2,NULL),(198,198,'2026-09-06','good',2,NULL),(199,203,'2026-09-06','good',3,NULL),(200,210,'2026-09-06','fair',2,NULL),(201,212,'2026-09-06','fair',2,NULL),(202,221,'2026-09-06','good',3,NULL),(203,227,'2026-09-06','good',2,NULL),(204,230,'2026-09-06','good',2,NULL),(205,201,'2026-09-07','good',3,NULL),(206,232,'2026-09-07','good',3,NULL),(207,239,'2026-09-07','good',3,NULL),(208,160,'2026-09-08','fair',3,NULL),(209,213,'2026-09-08','fair',2,NULL),(210,245,'2026-09-08','good',2,NULL),(211,259,'2026-09-08','good',3,NULL),(212,214,'2026-09-09','good',3,NULL),(213,216,'2026-09-09','good',2,NULL),(214,219,'2026-09-09','good',3,NULL),(215,244,'2026-09-09','fair',3,NULL),(216,127,'2026-09-10','good',2,NULL),(217,217,'2026-09-10','good',3,NULL),(218,220,'2026-09-10','good',2,NULL),(219,236,'2026-09-10','good',3,NULL),(220,254,'2026-09-10','good',2,NULL),(221,258,'2026-09-10','fair',2,NULL),(222,229,'2026-09-11','good',3,NULL),(223,247,'2026-09-11','fair',2,NULL),(224,252,'2026-09-11','good',2,NULL),(225,25,'2026-09-12','good',3,NULL),(226,26,'2026-09-12','good',3,NULL),(227,256,'2026-09-12','good',3,NULL),(228,266,'2026-09-12','good',2,NULL),(229,155,'2026-09-13','good',3,NULL),(230,190,'2026-09-13','good',3,NULL),(231,205,'2026-09-13','good',3,NULL),(232,228,'2026-09-13','good',3,NULL),(233,251,'2026-09-13','fair',3,NULL),(234,268,'2026-09-13','good',2,NULL),(235,96,'2026-09-14','good',2,NULL),(236,222,'2026-09-14','good',3,NULL),(237,241,'2026-09-14','fair',3,NULL),(238,284,'2026-09-14','good',2,NULL),(239,167,'2026-09-15','good',2,NULL),(240,280,'2026-09-15','damaged',3,NULL),(241,137,'2026-09-16','good',3,NULL),(242,246,'2026-09-16','good',3,NULL),(243,269,'2026-09-16','good',2,NULL),(244,272,'2026-09-16','good',2,NULL),(245,261,'2026-09-17','fair',2,NULL),(246,267,'2026-09-17','good',2,NULL),(247,276,'2026-09-17','good',2,NULL),(248,243,'2026-09-18','good',2,NULL),(249,250,'2026-09-18','good',3,NULL),(250,288,'2026-09-18','good',3,NULL),(251,200,'2026-09-19','good',2,NULL),(252,255,'2026-09-19','good',2,NULL),(253,273,'2026-09-19','good',2,NULL),(254,277,'2026-09-19','good',2,NULL),(255,257,'2026-09-20','good',3,NULL),(256,265,'2026-09-20','good',3,NULL),(257,289,'2026-09-20','fair',3,NULL),(258,304,'2026-09-20','good',2,NULL),(259,308,'2026-09-20','good',2,NULL),(260,309,'2026-09-20','fair',2,NULL),(261,275,'2026-09-21','good',2,NULL),(262,282,'2026-09-21','fair',2,NULL),(263,292,'2026-09-21','good',3,NULL),(264,318,'2026-09-21','good',2,NULL),(265,139,'2026-09-22','good',3,NULL),(266,248,'2026-09-22','good',3,NULL),(267,263,'2026-09-22','fair',3,NULL),(268,271,'2026-09-22','fair',2,NULL),(269,287,'2026-09-22','good',2,NULL),(270,303,'2026-09-22','good',3,NULL),(271,305,'2026-09-22','damaged',3,NULL),(272,316,'2026-09-22','good',3,NULL),(273,324,'2026-09-22','fair',2,NULL),(274,161,'2026-09-23','good',3,NULL),(275,225,'2026-09-23','good',3,NULL),(276,306,'2026-09-23','fair',2,NULL),(277,307,'2026-09-23','good',2,NULL),(278,320,'2026-09-23','good',2,NULL),(279,327,'2026-09-23','good',3,NULL),(280,162,'2026-09-24','good',3,NULL),(281,262,'2026-09-24','good',2,NULL),(282,279,'2026-09-24','good',3,NULL),(283,293,'2026-09-24','good',3,NULL),(284,301,'2026-09-24','good',3,NULL),(285,329,'2026-09-24','good',2,NULL),(286,296,'2026-09-25','good',2,NULL),(287,341,'2026-09-25','good',2,NULL),(288,294,'2026-09-26','good',3,NULL),(289,300,'2026-09-26','good',2,NULL),(290,302,'2026-09-26','good',3,NULL),(291,315,'2026-09-26','good',3,NULL),(292,339,'2026-09-26','fair',3,NULL),(293,240,'2026-09-27','fair',2,NULL),(294,328,'2026-09-27','good',2,NULL),(295,333,'2026-09-27','good',2,NULL),(296,346,'2026-09-27','fair',2,NULL),(297,291,'2026-09-28','good',2,NULL),(298,311,'2026-09-28','fair',2,NULL),(299,326,'2026-09-28','good',2,NULL),(300,238,'2026-09-29','fair',3,NULL),(301,312,'2026-09-29','good',3,NULL),(302,317,'2026-09-29','good',3,NULL),(303,330,'2026-09-29','good',2,NULL),(304,344,'2026-09-29','good',3,NULL),(305,281,'2026-09-30','good',3,NULL),(306,334,'2026-09-30','good',3,NULL),(307,347,'2026-09-30','good',2,NULL),(308,310,'2026-10-01','good',3,NULL),(309,313,'2026-10-01','good',2,NULL),(310,325,'2026-10-01','fair',2,NULL),(311,332,'2026-10-01','good',2,NULL),(312,349,'2026-10-01','fair',3,NULL),(313,154,'2026-10-02','fair',3,NULL),(314,249,'2026-10-02','good',2,NULL),(315,336,'2026-10-02','good',2,NULL),(316,366,'2026-10-02','good',2,NULL),(317,374,'2026-10-02','good',2,NULL),(318,323,'2026-10-03','good',3,NULL),(319,340,'2026-10-03','damaged',3,NULL),(320,350,'2026-10-03','good',3,NULL),(321,364,'2026-10-03','fair',3,NULL),(322,264,'2026-10-04','good',2,NULL),(323,298,'2026-10-04','good',2,NULL),(324,335,'2026-10-04','good',3,NULL),(325,352,'2026-10-04','good',3,NULL),(326,253,'2026-10-05','lost',3,NULL),(327,270,'2026-10-05','good',3,NULL),(328,297,'2026-10-05','good',3,NULL),(329,348,'2026-10-05','good',2,NULL),(330,361,'2026-10-05','good',2,NULL),(331,387,'2026-10-05','good',2,NULL),(332,234,'2026-10-06','fair',2,NULL),(333,285,'2026-10-06','good',2,NULL),(334,338,'2026-10-06','good',3,NULL),(335,343,'2026-10-06','good',3,NULL),(336,357,'2026-10-06','good',2,NULL),(337,373,'2026-10-06','good',2,NULL),(338,385,'2026-10-06','good',2,NULL),(339,394,'2026-10-06','good',3,NULL),(340,283,'2026-10-07','good',3,NULL),(341,391,'2026-10-07','good',2,NULL),(342,226,'2026-10-08','lost',3,NULL),(343,372,'2026-10-08','good',3,NULL),(344,384,'2026-10-08','good',3,NULL),(345,195,'2026-10-09','good',2,NULL),(346,274,'2026-10-09','fair',3,NULL),(347,359,'2026-10-09','good',3,NULL),(348,390,'2026-10-09','good',3,NULL),(349,395,'2026-10-09','good',2,NULL),(350,314,'2026-10-10','good',2,NULL),(351,360,'2026-10-10','good',2,NULL),(352,369,'2026-10-10','good',3,NULL),(353,379,'2026-10-10','fair',3,NULL),(354,386,'2026-10-10','good',3,NULL),(355,393,'2026-10-10','fair',3,NULL),(356,362,'2026-10-11','good',2,NULL),(357,363,'2026-10-11','good',3,NULL),(358,376,'2026-10-11','good',3,NULL),(359,418,'2026-10-11','good',3,NULL),(360,421,'2026-10-11','fair',3,NULL),(361,290,'2026-10-12','good',2,NULL),(362,345,'2026-10-12','good',2,NULL),(363,354,'2026-10-12','good',3,NULL),(364,370,'2026-10-12','good',2,NULL),(365,378,'2026-10-12','fair',2,NULL),(366,400,'2026-10-12','good',2,NULL),(367,413,'2026-10-12','fair',3,NULL),(368,278,'2026-10-13','good',2,NULL),(369,409,'2026-10-13','good',3,NULL),(370,427,'2026-10-13','good',3,NULL),(371,429,'2026-10-13','good',2,NULL),(372,382,'2026-10-14','good',2,NULL),(373,405,'2026-10-14','good',3,NULL),(374,406,'2026-10-14','good',3,NULL),(375,319,'2026-10-15','good',2,NULL),(376,381,'2026-10-15','fair',3,NULL),(377,397,'2026-10-15','damaged',3,NULL),(378,402,'2026-10-15','good',2,NULL),(379,407,'2026-10-15','good',3,NULL),(380,426,'2026-10-15','good',3,NULL),(381,392,'2026-10-16','good',3,NULL),(382,411,'2026-10-16','good',2,NULL),(383,417,'2026-10-16','good',2,NULL),(384,441,'2026-10-16','good',3,NULL),(385,331,'2026-10-17','good',3,NULL),(386,398,'2026-10-17','good',3,NULL),(387,399,'2026-10-17','fair',3,NULL),(388,450,'2026-10-17','good',3,NULL),(389,451,'2026-10-17','good',2,NULL),(390,321,'2026-10-18','good',2,NULL),(391,351,'2026-10-18','fair',3,NULL),(392,377,'2026-10-18','good',3,NULL),(393,396,'2026-10-18','fair',3,NULL),(394,434,'2026-10-18','good',3,NULL),(395,460,'2026-10-18','good',3,NULL),(396,337,'2026-10-19','fair',3,NULL),(397,422,'2026-10-19','damaged',2,NULL),(398,440,'2026-10-19','good',3,NULL),(399,412,'2026-10-20','good',3,NULL),(400,414,'2026-10-20','fair',3,NULL),(401,420,'2026-10-20','good',3,NULL),(402,423,'2026-10-20','good',2,NULL),(403,452,'2026-10-20','good',3,NULL),(404,461,'2026-10-20','good',3,NULL),(405,463,'2026-10-20','good',3,NULL),(406,342,'2026-10-21','good',3,NULL),(407,356,'2026-10-21','good',2,NULL),(408,358,'2026-10-21','good',2,NULL),(409,425,'2026-10-21','good',2,NULL),(410,435,'2026-10-21','good',2,NULL),(411,439,'2026-10-21','good',2,NULL),(412,467,'2026-10-21','good',2,NULL),(413,353,'2026-10-22','good',2,NULL),(414,365,'2026-10-22','good',2,NULL),(415,408,'2026-10-22','good',3,NULL),(416,432,'2026-10-22','good',3,NULL),(417,223,'2026-10-23','good',2,NULL),(418,237,'2026-10-23','good',3,NULL),(419,260,'2026-10-23','good',3,NULL),(420,322,'2026-10-23','good',3,NULL),(421,436,'2026-10-23','fair',2,NULL),(422,437,'2026-10-23','good',2,NULL),(423,388,'2026-10-24','good',3,NULL),(424,403,'2026-10-24','good',2,NULL),(425,447,'2026-10-24','good',3,NULL),(426,449,'2026-10-24','good',2,NULL),(427,456,'2026-10-24','good',3,NULL),(428,462,'2026-10-24','fair',3,NULL),(429,465,'2026-10-24','good',2,NULL),(430,476,'2026-10-24','good',2,NULL),(431,477,'2026-10-24','good',2,NULL),(432,433,'2026-10-25','good',2,NULL),(433,464,'2026-10-25','good',2,NULL),(434,380,'2026-10-26','good',3,NULL),(435,428,'2026-10-26','good',2,NULL),(436,446,'2026-10-26','fair',2,NULL),(437,455,'2026-10-26','good',3,NULL),(438,458,'2026-10-26','good',2,NULL),(439,471,'2026-10-26','good',2,NULL),(440,478,'2026-10-26','good',2,NULL),(441,480,'2026-10-26','good',2,NULL),(442,488,'2026-10-26','good',2,NULL),(443,490,'2026-10-26','fair',3,NULL),(444,368,'2026-10-27','good',3,NULL),(445,375,'2026-10-27','good',3,NULL),(446,410,'2026-10-27','fair',3,NULL),(447,448,'2026-10-27','fair',2,NULL),(448,469,'2026-10-27','good',2,NULL),(449,489,'2026-10-27','good',3,NULL),(450,415,'2026-10-28','fair',3,NULL),(451,453,'2026-10-28','good',2,NULL),(452,454,'2026-10-28','good',3,NULL),(453,457,'2026-10-28','good',2,NULL),(454,466,'2026-10-28','good',3,NULL),(455,468,'2026-10-28','good',2,NULL),(456,472,'2026-10-28','good',2,NULL),(457,486,'2026-10-28','fair',3,NULL),(458,492,'2026-10-28','fair',3,NULL),(459,286,'2026-10-29','good',2,NULL),(460,295,'2026-10-29','good',2,NULL),(461,367,'2026-10-29','good',3,NULL),(462,404,'2026-10-29','good',3,NULL),(463,416,'2026-10-29','good',2,NULL),(464,470,'2026-10-29','good',3,NULL),(465,491,'2026-10-29','fair',2,NULL),(466,299,'2026-10-30','good',3,NULL),(467,383,'2026-10-30','good',3,NULL),(468,483,'2026-10-30','good',2,NULL),(469,485,'2026-10-30','fair',3,NULL),(470,233,'2026-10-31','good',3,NULL),(471,355,'2026-10-31','fair',2,NULL),(472,444,'2026-10-31','good',2,NULL),(473,474,'2026-10-31','good',2,NULL),(474,479,'2026-10-31','good',3,NULL),(475,503,'2026-10-31','good',2,NULL),(476,401,'2026-11-01','good',2,NULL),(477,424,'2026-11-01','good',2,NULL),(478,473,'2026-11-01','good',2,NULL),(479,487,'2026-11-01','fair',3,NULL),(480,495,'2026-11-01','fair',2,NULL),(481,497,'2026-11-01','good',2,NULL),(482,500,'2026-11-01','good',2,NULL),(483,389,'2026-11-02','good',3,NULL),(484,482,'2026-11-02','good',3,NULL),(485,502,'2026-11-03','good',2,NULL),(486,511,'2026-11-03','good',3,NULL),(487,512,'2026-11-03','good',3,NULL),(488,515,'2026-11-03','damaged',3,NULL),(489,419,'2026-11-04','good',3,NULL),(490,494,'2026-11-04','good',2,NULL),(491,523,'2026-11-04','good',2,NULL),(492,525,'2026-11-04','good',3,NULL),(493,532,'2026-11-04','good',2,NULL),(494,521,'2026-11-05','good',2,NULL),(495,438,'2026-11-06','good',2,NULL),(496,496,'2026-11-06','good',2,NULL),(497,507,'2026-11-06','damaged',3,NULL),(498,430,'2026-11-07','good',2,NULL),(499,431,'2026-11-07','good',3,NULL),(500,445,'2026-11-07','fair',3,NULL),(501,499,'2026-11-07','good',3,NULL),(502,508,'2026-11-07','good',3,NULL),(503,510,'2026-11-07','good',2,NULL),(504,517,'2026-11-07','good',3,NULL),(505,551,'2026-11-07','good',2,NULL),(506,493,'2026-11-08','good',3,NULL),(507,513,'2026-11-08','good',2,NULL),(508,524,'2026-11-08','good',3,NULL),(509,544,'2026-11-08','good',2,NULL),(510,509,'2026-11-09','good',3,NULL),(511,527,'2026-11-09','good',3,NULL),(512,533,'2026-11-09','good',3,NULL),(513,526,'2026-11-10','good',2,NULL),(514,537,'2026-11-10','good',3,NULL),(515,538,'2026-11-10','good',2,NULL),(516,540,'2026-11-10','fair',3,NULL),(517,545,'2026-11-10','fair',2,NULL),(518,442,'2026-11-11','good',3,NULL),(519,547,'2026-11-11','good',2,NULL),(520,548,'2026-11-11','fair',3,NULL),(521,559,'2026-11-11','damaged',3,NULL),(522,563,'2026-11-11','good',3,NULL),(523,555,'2026-11-12','good',2,NULL),(524,560,'2026-11-12','good',3,NULL),(525,561,'2026-11-12','good',2,NULL),(526,475,'2026-11-13','good',2,NULL),(527,481,'2026-11-13','good',2,NULL),(528,501,'2026-11-13','good',3,NULL),(529,518,'2026-11-13','good',3,NULL),(530,531,'2026-11-13','good',2,NULL),(531,541,'2026-11-13','fair',2,NULL),(532,459,'2026-11-14','good',3,NULL),(533,589,'2026-11-14','good',3,NULL),(534,520,'2026-11-15','fair',2,NULL),(535,562,'2026-11-15','good',2,NULL),(536,484,'2026-11-16','good',2,NULL),(537,514,'2026-11-16','good',2,NULL),(538,522,'2026-11-16','good',3,NULL),(539,552,'2026-11-16','good',3,NULL),(540,553,'2026-11-16','good',2,NULL),(541,583,'2026-11-16','good',3,NULL),(542,586,'2026-11-16','good',2,NULL),(543,591,'2026-11-16','good',2,NULL),(544,516,'2026-11-17','good',3,NULL),(545,582,'2026-11-17','good',3,NULL),(546,530,'2026-11-18','good',3,NULL),(547,546,'2026-11-18','good',3,NULL),(548,550,'2026-11-18','fair',2,NULL),(549,558,'2026-11-18','good',2,NULL),(550,566,'2026-11-18','good',2,NULL),(551,569,'2026-11-18','good',2,NULL),(552,587,'2026-11-18','good',3,NULL),(553,557,'2026-11-19','good',3,NULL),(554,564,'2026-11-19','good',3,NULL),(555,580,'2026-11-19','good',2,NULL),(556,588,'2026-11-19','good',2,NULL),(557,607,'2026-11-19','good',2,NULL),(558,371,'2026-11-20','good',2,NULL),(559,568,'2026-11-20','good',2,NULL),(560,576,'2026-11-20','good',3,NULL),(561,579,'2026-11-20','good',2,NULL),(562,597,'2026-11-20','good',2,NULL),(563,609,'2026-11-20','good',2,NULL),(564,622,'2026-11-20','good',3,NULL),(565,506,'2026-11-21','good',2,NULL),(566,565,'2026-11-21','good',3,NULL),(567,571,'2026-11-21','damaged',3,NULL),(568,573,'2026-11-21','good',2,NULL),(569,574,'2026-11-21','damaged',2,NULL),(570,590,'2026-11-21','good',2,NULL),(571,593,'2026-11-21','good',3,NULL),(572,594,'2026-11-21','good',3,NULL),(573,624,'2026-11-21','good',3,NULL),(574,604,'2026-11-22','good',3,NULL),(575,610,'2026-11-22','good',3,NULL),(576,625,'2026-11-22','good',2,NULL),(577,519,'2026-11-23','good',2,NULL),(578,528,'2026-11-23','good',2,NULL),(579,542,'2026-11-23','fair',3,NULL),(580,601,'2026-11-23','good',2,NULL),(581,608,'2026-11-23','good',3,NULL),(582,638,'2026-11-23','good',2,NULL),(583,570,'2026-11-24','fair',2,NULL),(584,603,'2026-11-24','fair',2,NULL),(585,605,'2026-11-24','damaged',2,NULL),(586,616,'2026-11-24','damaged',2,NULL),(587,505,'2026-11-25','good',2,NULL),(588,595,'2026-11-25','fair',2,NULL),(589,598,'2026-11-25','fair',2,NULL),(590,612,'2026-11-25','good',3,NULL),(591,617,'2026-11-25','good',3,NULL),(592,621,'2026-11-25','good',3,NULL),(593,626,'2026-11-25','good',3,NULL),(594,639,'2026-11-25','good',3,NULL),(595,536,'2026-11-26','good',3,NULL),(596,606,'2026-11-26','good',3,NULL),(597,629,'2026-11-26','fair',3,NULL),(598,631,'2026-11-26','good',2,NULL),(599,636,'2026-11-26','good',2,NULL),(600,655,'2026-11-26','good',2,NULL),(601,657,'2026-11-26','good',2,NULL),(602,599,'2026-11-27','good',3,NULL),(603,628,'2026-11-27','good',3,NULL),(604,535,'2026-11-28','good',3,NULL),(605,618,'2026-11-28','fair',3,NULL),(606,620,'2026-11-28','good',2,NULL),(607,642,'2026-11-28','good',2,NULL),(608,614,'2026-11-29','good',3,NULL),(609,643,'2026-11-29','good',2,NULL),(610,647,'2026-11-29','fair',3,NULL),(611,653,'2026-11-29','good',3,NULL),(612,543,'2026-11-30','good',3,NULL),(613,585,'2026-11-30','good',2,NULL),(614,650,'2026-11-30','good',2,NULL),(615,662,'2026-11-30','good',2,NULL),(616,674,'2026-11-30','good',3,NULL),(617,632,'2026-12-01','good',2,NULL),(618,634,'2026-12-01','good',2,NULL),(619,640,'2026-12-01','damaged',2,NULL),(620,652,'2026-12-01','damaged',3,NULL),(621,675,'2026-12-01','good',2,NULL),(622,567,'2026-12-02','good',2,NULL),(623,584,'2026-12-02','good',2,NULL),(624,592,'2026-12-02','good',2,NULL),(625,627,'2026-12-02','damaged',2,NULL),(626,633,'2026-12-02','good',3,NULL),(627,635,'2026-12-02','good',3,NULL),(628,645,'2026-12-02','good',3,NULL),(629,651,'2026-12-02','good',3,NULL),(630,556,'2026-12-03','good',2,NULL),(631,659,'2026-12-03','fair',2,NULL),(632,676,'2026-12-03','fair',3,NULL),(633,690,'2026-12-03','good',3,NULL),(634,691,'2026-12-03','good',3,NULL),(635,692,'2026-12-03','good',2,NULL),(636,554,'2026-12-04','good',2,NULL),(637,613,'2026-12-04','good',3,NULL),(638,644,'2026-12-04','good',3,NULL),(639,660,'2026-12-04','good',3,NULL),(640,665,'2026-12-04','good',3,NULL),(641,682,'2026-12-04','good',3,NULL),(642,695,'2026-12-04','good',3,NULL),(643,701,'2026-12-04','fair',3,NULL),(644,654,'2026-12-05','good',2,NULL),(645,661,'2026-12-05','good',3,NULL),(646,704,'2026-12-05','good',2,NULL),(647,549,'2026-12-06','lost',2,NULL),(648,623,'2026-12-06','fair',3,NULL),(649,646,'2026-12-06','good',3,NULL),(650,664,'2026-12-06','good',3,NULL),(651,667,'2026-12-06','good',3,NULL),(652,673,'2026-12-06','good',3,NULL),(653,539,'2026-12-07','lost',3,NULL),(654,578,'2026-12-07','lost',3,NULL),(655,581,'2026-12-07','good',2,NULL),(656,602,'2026-12-07','fair',2,NULL),(657,656,'2026-12-07','fair',2,NULL),(658,443,'2026-12-08','good',3,NULL),(659,663,'2026-12-08','good',3,NULL),(660,681,'2026-12-08','good',2,NULL),(661,703,'2026-12-08','fair',3,NULL),(662,712,'2026-12-08','good',3,NULL),(663,716,'2026-12-08','good',3,NULL),(664,719,'2026-12-08','good',2,NULL),(665,498,'2026-12-09','good',2,NULL),(666,575,'2026-12-09','good',2,NULL),(667,672,'2026-12-09','good',3,NULL),(668,702,'2026-12-09','good',2,NULL),(669,710,'2026-12-09','good',2,NULL),(670,641,'2026-12-10','good',2,NULL),(671,666,'2026-12-10','good',2,NULL),(672,678,'2026-12-10','damaged',3,NULL),(673,686,'2026-12-10','good',2,NULL),(674,687,'2026-12-10','good',3,NULL),(675,715,'2026-12-10','fair',3,NULL),(676,730,'2026-12-10','good',2,NULL),(677,577,'2026-12-11','fair',3,NULL),(678,600,'2026-12-11','good',2,NULL),(679,677,'2026-12-11','good',3,NULL),(680,680,'2026-12-11','good',3,NULL),(681,694,'2026-12-11','fair',2,NULL),(682,714,'2026-12-11','good',2,NULL),(683,724,'2026-12-11','good',2,NULL),(684,733,'2026-12-11','good',3,NULL),(685,688,'2026-12-12','good',2,NULL),(686,705,'2026-12-12','good',2,NULL),(687,670,'2026-12-13','fair',2,NULL),(688,693,'2026-12-13','fair',3,NULL),(689,696,'2026-12-13','good',3,NULL),(690,728,'2026-12-13','good',3,NULL),(691,742,'2026-12-13','good',3,NULL),(692,534,'2026-12-14','good',3,NULL),(693,706,'2026-12-14','good',2,NULL),(694,529,'2026-12-15','good',3,NULL),(695,611,'2026-12-15','good',3,NULL),(696,649,'2026-12-15','good',3,NULL),(697,699,'2026-12-15','good',3,NULL),(698,735,'2026-12-15','good',2,NULL),(699,752,'2026-12-15','good',3,NULL);
/*!40000 ALTER TABLE `returns` ENABLE KEYS */;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_returns_before_insert` BEFORE INSERT ON `returns` FOR EACH ROW BEGIN
    DECLARE v_status    VARCHAR(10) DEFAULT NULL;
    DECLARE v_loan_date DATE;

    IF NEW.return_date IS NULL THEN
        SET NEW.return_date = CURDATE();
    END IF;

    SELECT status, loan_date INTO v_status, v_loan_date
      FROM loans WHERE loan_id = NEW.loan_id;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan does not exist.';
    END IF;
    IF v_status <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This loan has already been returned.';
    END IF;
    IF NEW.return_date < v_loan_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be before the loan date.';
    END IF;
    IF NEW.return_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Return date cannot be in the future.';
    END IF;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_returns_after_insert` AFTER INSERT ON `returns` FOR EACH ROW BEGIN
    DECLARE v_copy_id   INT;
    DECLARE v_member_id INT;
    DECLARE v_due_date  DATE;

    SELECT copy_id, member_id, due_date
      INTO v_copy_id, v_member_id, v_due_date
      FROM loans WHERE loan_id = NEW.loan_id;

    -- 1. close the loan (must happen before the copy is freed)
    UPDATE loans SET status = 'returned' WHERE loan_id = NEW.loan_id;

    -- 2. put the copy back (or into maintenance / lost)
    UPDATE book_copies
       SET status = CASE NEW.condition_on_return
                      WHEN 'damaged' THEN 'maintenance'
                      WHEN 'lost'    THEN 'lost'
                      ELSE 'available'
                    END,
           copy_condition = CASE
                      WHEN NEW.condition_on_return = 'lost' THEN copy_condition
                      ELSE NEW.condition_on_return
                    END
     WHERE copy_id = v_copy_id;

    -- 3. fines
    -- fees set to 0 by an admin mean "no fine" (amount must stay > 0)
    IF NEW.return_date > v_due_date AND fn_overdue_fine(v_due_date, NEW.return_date) > 0 THEN
        INSERT INTO fines (loan_id, member_id, fine_type, days_overdue, amount, issued_date)
        VALUES (NEW.loan_id, v_member_id, 'overdue',
                DATEDIFF(NEW.return_date, v_due_date),
                fn_overdue_fine(v_due_date, NEW.return_date),
                NEW.return_date);
    END IF;
    IF NEW.condition_on_return = 'damaged' AND fn_setting('damage_fee') > 0 THEN
        INSERT INTO fines (loan_id, member_id, fine_type, amount, issued_date)
        VALUES (NEW.loan_id, v_member_id, 'damage', fn_setting('damage_fee'), NEW.return_date);
    ELSEIF NEW.condition_on_return = 'lost' AND fn_setting('lost_book_fee') > 0 THEN
        INSERT INTO fines (loan_id, member_id, fine_type, amount, issued_date)
        VALUES (NEW.loan_id, v_member_id, 'lost', fn_setting('lost_book_fee'), NEW.return_date);
    END IF;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_returns_before_update` BEFORE UPDATE ON `returns` FOR EACH ROW BEGIN
    IF NEW.loan_id <> OLD.loan_id OR NEW.return_date <> OLD.return_date
       OR NEW.condition_on_return <> OLD.condition_on_return THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Returns are permanent; only remarks can be edited.';
    END IF;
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
/*!50003 CREATE*/ /*!50017 */ /*!50003 TRIGGER `trg_returns_before_delete` BEFORE DELETE ON `returns` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Returns cannot be deleted.';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `v_active_loans`
--

DROP TABLE IF EXISTS `v_active_loans`;
/*!50001 DROP VIEW IF EXISTS `v_active_loans`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_active_loans` AS SELECT 
 1 AS `loan_id`,
 1 AS `member_id`,
 1 AS `member_name`,
 1 AS `email`,
 1 AS `copy_id`,
 1 AS `barcode`,
 1 AS `book_id`,
 1 AS `title`,
 1 AS `loan_date`,
 1 AS `due_date`,
 1 AS `renewal_count`,
 1 AS `days_left`,
 1 AS `is_overdue`,
 1 AS `reminder_sent_on`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_available_books`
--

DROP TABLE IF EXISTS `v_available_books`;
/*!50001 DROP VIEW IF EXISTS `v_available_books`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_available_books` AS SELECT 
 1 AS `book_id`,
 1 AS `isbn`,
 1 AS `title`,
 1 AS `author`,
 1 AS `genre`,
 1 AS `publish_year`,
 1 AS `available_copies`,
 1 AS `total_copies`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_book_catalog`
--

DROP TABLE IF EXISTS `v_book_catalog`;
/*!50001 DROP VIEW IF EXISTS `v_book_catalog`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_book_catalog` AS SELECT 
 1 AS `book_id`,
 1 AS `isbn`,
 1 AS `title`,
 1 AS `author`,
 1 AS `author_id`,
 1 AS `genre`,
 1 AS `publisher`,
 1 AS `publish_year`,
 1 AS `total_copies`,
 1 AS `available_copies`,
 1 AS `availability`,
 1 AS `times_borrowed`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_due_soon`
--

DROP TABLE IF EXISTS `v_due_soon`;
/*!50001 DROP VIEW IF EXISTS `v_due_soon`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_due_soon` AS SELECT 
 1 AS `loan_id`,
 1 AS `member_id`,
 1 AS `member_name`,
 1 AS `email`,
 1 AS `title`,
 1 AS `due_date`,
 1 AS `days_left`,
 1 AS `reminder_sent_on`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_fine_details`
--

DROP TABLE IF EXISTS `v_fine_details`;
/*!50001 DROP VIEW IF EXISTS `v_fine_details`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_fine_details` AS SELECT 
 1 AS `fine_id`,
 1 AS `loan_id`,
 1 AS `member_id`,
 1 AS `member_name`,
 1 AS `email`,
 1 AS `title`,
 1 AS `fine_type`,
 1 AS `days_overdue`,
 1 AS `amount`,
 1 AS `issued_date`,
 1 AS `status`,
 1 AS `paid_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_genre_stats`
--

DROP TABLE IF EXISTS `v_genre_stats`;
/*!50001 DROP VIEW IF EXISTS `v_genre_stats`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_genre_stats` AS SELECT 
 1 AS `genre`,
 1 AS `titles`,
 1 AS `copies`,
 1 AS `loans`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_member_summary`
--

DROP TABLE IF EXISTS `v_member_summary`;
/*!50001 DROP VIEW IF EXISTS `v_member_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_member_summary` AS SELECT 
 1 AS `member_id`,
 1 AS `member_name`,
 1 AS `email`,
 1 AS `phone`,
 1 AS `role`,
 1 AS `status`,
 1 AS `membership_date`,
 1 AS `months_as_member`,
 1 AS `max_loans`,
 1 AS `total_loans`,
 1 AS `active_loans`,
 1 AS `overdue_loans`,
 1 AS `unpaid_fines`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_monthly_activity`
--

DROP TABLE IF EXISTS `v_monthly_activity`;
/*!50001 DROP VIEW IF EXISTS `v_monthly_activity`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_monthly_activity` AS SELECT 
 1 AS `month`,
 1 AS `loans_issued`,
 1 AS `returned`,
 1 AS `returned_late`*/;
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
 1 AS `author`,
 1 AS `genre`,
 1 AS `times_borrowed`,
 1 AS `unique_readers`,
 1 AS `last_borrowed`,
 1 AS `popularity_rank`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_overdue_loans`
--

DROP TABLE IF EXISTS `v_overdue_loans`;
/*!50001 DROP VIEW IF EXISTS `v_overdue_loans`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_overdue_loans` AS SELECT 
 1 AS `loan_id`,
 1 AS `member_id`,
 1 AS `member_name`,
 1 AS `email`,
 1 AS `barcode`,
 1 AS `title`,
 1 AS `loan_date`,
 1 AS `due_date`,
 1 AS `days_overdue`,
 1 AS `fine_to_date`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'library_db'
--

--
-- Dumping routines for database 'library_db'
--
/*!50003 DROP FUNCTION IF EXISTS `fn_member_active_loans` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  FUNCTION `fn_member_active_loans`(p_member_id INT) RETURNS int
    READS SQL DATA
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count
      FROM loans WHERE member_id = p_member_id AND status = 'active';
    RETURN v_count;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_member_unpaid_fines` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  FUNCTION `fn_member_unpaid_fines`(p_member_id INT) RETURNS decimal(10,2)
    READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);
    SELECT COALESCE(SUM(amount), 0) INTO v_total
      FROM fines WHERE member_id = p_member_id AND status = 'unpaid';
    RETURN v_total;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_overdue_fine` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  FUNCTION `fn_overdue_fine`(p_due DATE, p_returned DATE) RETURNS decimal(8,2)
    READS SQL DATA
BEGIN
    RETURN LEAST(
        GREATEST(DATEDIFF(p_returned, p_due), 0) * fn_setting('fine_per_day'),
        fn_setting('max_overdue_fine'));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_setting` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  FUNCTION `fn_setting`(p_key VARCHAR(40)) RETURNS decimal(10,2)
    READS SQL DATA
BEGIN
    DECLARE v_value DECIMAL(10,2) DEFAULT NULL;
    SELECT setting_value INTO v_value
      FROM library_settings WHERE setting_key = p_key;
    IF v_value IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unknown library setting.';
    END IF;
    RETURN v_value;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_authenticate` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_authenticate`(IN p_email VARCHAR(100), IN p_password VARCHAR(100))
BEGIN
    SELECT member_id, first_name, last_name, email, role, status
      FROM members
     WHERE email = LOWER(TRIM(p_email))
       AND password_hash = SHA2(CONCAT(password_salt, p_password), 256);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_due_reminders` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_due_reminders`(IN p_days INT)
BEGIN
    DECLARE v_days INT DEFAULT COALESCE(p_days, fn_setting('reminder_days'));
    SELECT l.loan_id,
           m.member_id,
           CONCAT(m.first_name, ' ', m.last_name) AS member_name,
           m.email,
           b.title,
           l.due_date,
           DATEDIFF(l.due_date, CURDATE())        AS days_left,
           l.reminder_sent_on,
           CASE
             WHEN l.due_date < CURDATE() THEN
               CONCAT('Dear ', m.first_name, ', "', b.title, '" was due on ',
                      DATE_FORMAT(l.due_date, '%d %b %Y'), ' (',
                      DATEDIFF(CURDATE(), l.due_date),
                      IF(DATEDIFF(CURDATE(), l.due_date) = 1, ' day', ' days'), ' ago). Fine so far: Rs. ',
                      fn_overdue_fine(l.due_date, CURDATE()), '. Please return it soon.')
             WHEN l.due_date = CURDATE() THEN
               CONCAT('Dear ', m.first_name, ', "', b.title, '" is due TODAY (',
                      DAYNAME(l.due_date), '). Please return or renew it.')
             ELSE
               CONCAT('Dear ', m.first_name, ', "', b.title, '" is due on ',
                      DAYNAME(l.due_date), ', ', DATE_FORMAT(l.due_date, '%d %b %Y'),
                      ' (in ', DATEDIFF(l.due_date, CURDATE()),
                      IF(DATEDIFF(l.due_date, CURDATE()) = 1, ' day).', ' days).'))
           END AS reminder_message
      FROM loans l
      JOIN members m     ON m.member_id = l.member_id
      JOIN book_copies c ON c.copy_id   = l.copy_id
      JOIN books b       ON b.book_id   = c.book_id
     WHERE l.status = 'active'
       AND l.due_date <= DATE_ADD(CURDATE(), INTERVAL v_days DAY)
     ORDER BY l.due_date, member_name;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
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
CREATE  PROCEDURE `sp_issue_book`(
    IN  p_member_id INT,
    IN  p_book_id   INT,
    IN  p_issued_by INT,
    OUT p_loan_id   INT)
BEGIN
    DECLARE v_copy_id INT DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        SELECT copy_id INTO v_copy_id
          FROM book_copies
         WHERE book_id = p_book_id AND status = 'available'
         ORDER BY FIELD(copy_condition, 'new', 'good', 'fair', 'damaged'), copy_id
         LIMIT 1
         FOR UPDATE;

        IF v_copy_id IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No copy of this book is available right now.';
        END IF;

        INSERT INTO loans (copy_id, member_id, issued_by)
        VALUES (v_copy_id, p_member_id, p_issued_by);
        SET p_loan_id = LAST_INSERT_ID();
    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_mark_reminders_sent` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_mark_reminders_sent`(IN p_days INT, OUT p_count INT)
BEGIN
    DECLARE v_days INT DEFAULT COALESCE(p_days, fn_setting('reminder_days'));
    UPDATE loans
       SET reminder_sent_on = CURDATE()
     WHERE status = 'active'
       AND due_date <= DATE_ADD(CURDATE(), INTERVAL v_days DAY)
       AND (reminder_sent_on IS NULL OR reminder_sent_on < CURDATE());
    SET p_count = ROW_COUNT();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_overdue_report` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_overdue_report`(IN p_as_of DATE)
BEGIN
    DECLARE v_as_of DATE DEFAULT COALESCE(p_as_of, CURDATE());
    SELECT l.loan_id,
           CONCAT(m.first_name, ' ', m.last_name)  AS member_name,
           m.email,
           b.title,
           c.barcode,
           l.loan_date,
           l.due_date,
           DATEDIFF(v_as_of, l.due_date)           AS days_overdue,
           fn_overdue_fine(l.due_date, v_as_of)    AS fine_if_returned
      FROM loans l
      JOIN members m     ON m.member_id = l.member_id
      JOIN book_copies c ON c.copy_id   = l.copy_id
      JOIN books b       ON b.book_id   = c.book_id
     WHERE l.status = 'active' AND l.due_date < v_as_of
     ORDER BY days_overdue DESC, l.loan_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pay_fine` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_pay_fine`(IN p_fine_id INT, IN p_new_status VARCHAR(10))
BEGIN
    IF p_new_status NOT IN ('paid', 'waived') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status must be paid or waived.';
    END IF;
    UPDATE fines
       SET status = p_new_status, paid_date = CURDATE()
     WHERE fine_id = p_fine_id AND status = 'unpaid';
    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Fine not found or already settled.';
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_recommend_books` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_recommend_books`(IN p_member_id INT, IN p_limit INT)
BEGIN
    WITH history AS (
        SELECT DISTINCT c.book_id
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         WHERE l.member_id = p_member_id
    ),
    genre_pref AS (
        SELECT b.genre, COUNT(*) AS n
          FROM loans l
          JOIN book_copies c ON c.copy_id = l.copy_id
          JOIN books b       ON b.book_id = c.book_id
         WHERE l.member_id = p_member_id
         GROUP BY b.genre
    ),
    author_pref AS (
        SELECT b.author_id, COUNT(*) AS n
          FROM loans l
          JOIN book_copies c ON c.copy_id = l.copy_id
          JOIN books b       ON b.book_id = c.book_id
         WHERE l.member_id = p_member_id
         GROUP BY b.author_id
    ),
    similar_readers AS (
        SELECT DISTINCT l.member_id
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         WHERE c.book_id IN (SELECT book_id FROM history)
           AND l.member_id <> p_member_id
    ),
    co_borrowed AS (
        SELECT c.book_id, COUNT(DISTINCT l.member_id) AS readers
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         WHERE l.member_id IN (SELECT member_id FROM similar_readers)
         GROUP BY c.book_id
    ),
    popularity AS (
        SELECT c.book_id, COUNT(*) AS times_borrowed
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id
         GROUP BY c.book_id
    )
    SELECT b.book_id,
           b.title,
           CONCAT(a.first_name, ' ', a.last_name) AS author,
           b.genre,
           b.available_copies,
           COALESCE(p.times_borrowed, 0)          AS times_borrowed,
           ROUND(3 * COALESCE(gp.n, 0) + 2 * COALESCE(ap.n, 0)
                 + 1.5 * COALESCE(cb.readers, 0)
                 + LN(1 + COALESCE(p.times_borrowed, 0)), 2) AS score,
           CASE
             WHEN ap.n IS NOT NULL THEN CONCAT('You have borrowed books by ', a.first_name, ' ', a.last_name)
             WHEN gp.n IS NOT NULL AND cb.readers IS NOT NULL
                  THEN CONCAT('You enjoy ', b.genre, ' and similar readers borrowed it')
             WHEN gp.n IS NOT NULL THEN CONCAT('Because you read ', b.genre)
             WHEN cb.readers IS NOT NULL THEN 'Readers with similar taste borrowed this'
             ELSE 'Popular in the library'
           END AS reason
      FROM books b
      JOIN authors a          ON a.author_id = b.author_id
      LEFT JOIN genre_pref gp ON gp.genre = b.genre
      LEFT JOIN author_pref ap ON ap.author_id = b.author_id
      LEFT JOIN co_borrowed cb ON cb.book_id = b.book_id
      LEFT JOIN popularity p   ON p.book_id = b.book_id
     WHERE b.book_id NOT IN (SELECT book_id FROM history)
     ORDER BY score DESC, b.available_copies > 0 DESC, times_borrowed DESC, b.title
     LIMIT p_limit;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_register_member` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_register_member`(
    IN  p_first_name VARCHAR(50),
    IN  p_last_name  VARCHAR(50),
    IN  p_email      VARCHAR(100),
    IN  p_phone      CHAR(10),
    IN  p_role       VARCHAR(10),
    IN  p_password   VARCHAR(100),
    OUT p_member_id  INT)
BEGIN
    DECLARE v_salt CHAR(16);
    IF CHAR_LENGTH(p_password) < 6 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password must be at least 6 characters.';
    END IF;
    SET v_salt = LEFT(SHA2(UUID(), 256), 16);
    INSERT INTO members (first_name, last_name, email, phone, role,
                         password_salt, password_hash)
    VALUES (TRIM(p_first_name), TRIM(p_last_name), LOWER(TRIM(p_email)),
            NULLIF(TRIM(p_phone), ''), COALESCE(NULLIF(p_role, ''), 'member'),
            v_salt, SHA2(CONCAT(v_salt, p_password), 256));
    SET p_member_id = LAST_INSERT_ID();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_renew_loan` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_renew_loan`(IN p_loan_id INT, OUT p_new_due_date DATE)
BEGIN
    DECLARE v_status   VARCHAR(10);
    DECLARE v_due      DATE;
    DECLARE v_renewals INT;
    DECLARE v_member   INT;

    SELECT status, due_date, renewal_count, member_id
      INTO v_status, v_due, v_renewals, v_member
      FROM loans WHERE loan_id = p_loan_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found.';
    ELSEIF v_status <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only active loans can be renewed.';
    ELSEIF v_due < CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overdue loans cannot be renewed. Please return the book.';
    ELSEIF (SELECT status FROM members WHERE member_id = v_member) <> 'active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal blocked: this account is not active.';
    ELSEIF v_renewals >= fn_setting('max_renewals') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal limit reached for this loan.';
    ELSEIF fn_member_unpaid_fines(v_member) >= fn_setting('fine_block_threshold') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renewal blocked: please clear unpaid fines first.';
    END IF;

    SET p_new_due_date = DATE_ADD(v_due, INTERVAL fn_setting('loan_period_days') DAY);
    UPDATE loans
       SET due_date = p_new_due_date,
           renewal_count = renewal_count + 1,
           reminder_sent_on = NULL
     WHERE loan_id = p_loan_id;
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
CREATE  PROCEDURE `sp_return_book`(
    IN  p_loan_id     INT,
    IN  p_condition   VARCHAR(10),
    IN  p_received_by INT,
    OUT p_total_fine  DECIMAL(8,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO returns (loan_id, return_date, condition_on_return, received_by)
        VALUES (p_loan_id, CURDATE(), COALESCE(NULLIF(p_condition, ''), 'good'), p_received_by);

        SELECT COALESCE(SUM(amount), 0) INTO p_total_fine
          FROM fines WHERE loan_id = p_loan_id;
    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_run_tests` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_run_tests`()
BEGIN
    DECLARE v_error VARCHAR(500);
    DECLARE v_text  VARCHAR(255);

    DROP TEMPORARY TABLE IF EXISTS test_results;
    CREATE TEMPORARY TABLE test_results (
        test_no   INT AUTO_INCREMENT PRIMARY KEY,
        test_name VARCHAR(120),
        expected  VARCHAR(255),
        actual    VARCHAR(500),
        result    CHAR(4)
    ) ENGINE = MEMORY;

    
    START TRANSACTION;
        CALL sp_test_fixture();
        SELECT CONCAT(total_copies, '/', available_copies) INTO v_text FROM books WHERE book_id = @t_book_a;
        CALL sp_test_check('Adding copies updates total/available counters', '2/2', v_text);

        UPDATE book_copies SET status = 'maintenance' WHERE copy_id = @t_copy_a2;
        SELECT CONCAT(total_copies, '/', available_copies) INTO v_text FROM books WHERE book_id = @t_book_a;
        CALL sp_test_check('Copy sent to maintenance -> available count drops', '2/1', v_text);

        DELETE FROM book_copies WHERE copy_id = @t_copy_a2;
        SELECT CONCAT(total_copies, '/', available_copies) INTO v_text FROM books WHERE book_id = @t_book_a;
        CALL sp_test_check('Deleting a copy updates counters', '1/1', v_text);
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m1);
        SET @t_loan = LAST_INSERT_ID();
        SELECT CONCAT(DATEDIFF(l.due_date, l.loan_date), ' days/', c.status, '/', b.available_copies)
          INTO v_text
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id JOIN books b ON b.book_id = c.book_id
         WHERE l.loan_id = @t_loan;
        CALL sp_test_check('Issue: due date = +14 days, copy on_loan, available 1', '14 days/on_loan/1', v_text);

        CALL sp_test_expect_error('Cannot borrow a copy that is already on loan',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m2)', 'is not available');
        CALL sp_test_expect_error('Member cannot hold two copies of the same book',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a2, @t_m1)', 'already has a copy');
        CALL sp_test_expect_error('Cannot free a copy that is on an active loan',
            'UPDATE book_copies SET status = ''available'' WHERE copy_id = @t_copy_a1', 'active loan');

        INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE());
        SELECT CONCAT(l.status, '/', c.status, '/', b.available_copies, '/', COUNT(f.fine_id))
          INTO v_text
          FROM loans l JOIN book_copies c ON c.copy_id = l.copy_id JOIN books b ON b.book_id = c.book_id
          LEFT JOIN fines f ON f.loan_id = l.loan_id
         WHERE l.loan_id = @t_loan
         GROUP BY l.status, c.status, b.available_copies;
        CALL sp_test_check('On-time return: loan closed, copy back, no fine', 'returned/available/2/0', v_text);

        CALL sp_test_expect_error('A loan cannot be returned twice',
            'INSERT INTO returns (loan_id) VALUES (@t_loan)', 'already been returned');
        CALL sp_test_expect_error('Returns cannot be deleted',
            'DELETE FROM returns WHERE loan_id = @t_loan', 'cannot be deleted');
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        UPDATE members SET max_loans = 1 WHERE member_id = @t_m1;
        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m1);
        CALL sp_test_expect_error('Loan limit (max_loans) is enforced',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m1)', 'Loan limit reached');
        UPDATE members SET status = 'suspended' WHERE member_id = @t_m2;
        CALL sp_test_expect_error('Suspended member cannot borrow',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m2)', 'suspended');
        CALL sp_test_expect_error('Loan date cannot be in the future',
            'INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a2, @t_m1, CURDATE() + INTERVAL 1 DAY)',
            'future');
    ROLLBACK;

    
    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a1, @t_m1, CURDATE() - INTERVAL 20 DAY);
        SET @t_loan = LAST_INSERT_ID();
        SELECT CAST(fine_to_date AS CHAR) INTO v_text FROM v_overdue_loans WHERE loan_id = @t_loan;
        CALL sp_test_check('v_overdue_loans shows 6 days late = Rs. 30', '30.00', v_text);

        CALL sp_test_expect_error('Return date cannot be before loan date',
            'INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE() - INTERVAL 30 DAY)', 'before the loan date');

        INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE());
        SELECT CONCAT(fine_type, '/', days_overdue, '/', amount, '/', status) INTO v_text
          FROM fines WHERE loan_id = @t_loan;
        CALL sp_test_check('Late return raises overdue fine automatically', 'overdue/6/30.00/unpaid', v_text);

        SELECT fine_id INTO @t_fine FROM fines WHERE loan_id = @t_loan;
        CALL sp_pay_fine(@t_fine, 'paid');
        SELECT CONCAT(status, '/', paid_date = CURDATE()) INTO v_text FROM fines WHERE fine_id = @t_fine;
        CALL sp_test_check('sp_pay_fine marks fine paid today', 'paid/1', v_text);
        SELECT COUNT(*) INTO v_text FROM audit_log WHERE table_name = 'fines' AND record_id = @t_fine;
        CALL sp_test_check('Fine payment is written to audit_log', '1', v_text);
        CALL sp_test_expect_error('A settled fine cannot be changed',
            'UPDATE fines SET amount = 1 WHERE fine_id = @t_fine', 'already settled');
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a1, @t_m1, CURDATE() - INTERVAL 150 DAY);
        SET @t_loan = LAST_INSERT_ID();
        INSERT INTO returns (loan_id, return_date) VALUES (@t_loan, CURDATE());
        SELECT CAST(amount AS CHAR) INTO v_text FROM fines WHERE loan_id = @t_loan;
        CALL sp_test_check('Overdue fine is capped at max_overdue_fine', '500.00', v_text);
        CALL sp_test_expect_error('Unpaid fines >= Rs. 200 block new loans',
            'INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m1)', 'Borrowing blocked');
    ROLLBACK;

    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_a1, @t_m1);
        INSERT INTO returns (loan_id, condition_on_return) VALUES (LAST_INSERT_ID(), 'damaged');
        SELECT CONCAT(c.status, '/', f.fine_type, '/', f.amount, '/', b.available_copies) INTO v_text
          FROM book_copies c JOIN books b ON b.book_id = c.book_id
          JOIN loans l ON l.copy_id = c.copy_id JOIN fines f ON f.loan_id = l.loan_id
         WHERE c.copy_id = @t_copy_a1;
        CALL sp_test_check('Damaged return: copy to maintenance + damage fee', 'maintenance/damage/150.00/1', v_text);

        INSERT INTO loans (copy_id, member_id) VALUES (@t_copy_b1, @t_m2);
        INSERT INTO returns (loan_id, condition_on_return) VALUES (LAST_INSERT_ID(), 'lost');
        SELECT CONCAT(c.status, '/', f.amount, '/', b.total_copies, '/', b.available_copies) INTO v_text
          FROM book_copies c JOIN books b ON b.book_id = c.book_id
          JOIN loans l ON l.copy_id = c.copy_id JOIN fines f ON f.loan_id = l.loan_id
         WHERE c.copy_id = @t_copy_b1;
        CALL sp_test_check('Lost copy: status lost + replacement fee', 'lost/800.00/1/0', v_text);
    ROLLBACK;

    
    START TRANSACTION;
        CALL sp_test_fixture();
        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_a1, @t_m1, CURDATE() - INTERVAL 5 DAY);
        SET @t_loan = LAST_INSERT_ID();
        CALL sp_renew_loan(@t_loan, @t_new_due);
        SELECT CONCAT(DATEDIFF(due_date, loan_date), '/', renewal_count) INTO v_text FROM loans WHERE loan_id = @t_loan;
        CALL sp_test_check('Renewal extends due date by 14 days', '28/1', v_text);
        CALL sp_renew_loan(@t_loan, @t_new_due);
        CALL sp_test_expect_error('Renewal limit (2) is enforced',
            'CALL sp_renew_loan(@t_loan, @t_new_due)', 'Renewal limit');

        INSERT INTO loans (copy_id, member_id, loan_date) VALUES (@t_copy_b1, @t_m2, CURDATE() - INTERVAL 30 DAY);
        SET @t_loan2 = LAST_INSERT_ID();
        CALL sp_test_expect_error('Overdue loans cannot be renewed',
            'CALL sp_renew_loan(@t_loan2, @t_new_due)', 'Overdue loans cannot');
    ROLLBACK;

    
    START TRANSACTION;
        CALL sp_test_fixture();
        CALL sp_test_expect_error('CHECK: ISBN must be 13 digits starting 978/979',
            'INSERT INTO books (isbn, title, author_id) VALUES (''12345'', ''Bad'', @t_author)', 'chk_books_isbn');
        CALL sp_test_expect_error('UNIQUE: duplicate ISBN rejected',
            'INSERT INTO books (isbn, title, author_id) VALUES (''9780000000001'', ''Copy'', @t_author)', 'Duplicate entry');
        CALL sp_test_expect_error('FOREIGN KEY: book needs an existing author',
            'INSERT INTO books (isbn, title, author_id) VALUES (''9780000000003'', ''Orphan'', 999999)', 'foreign key constraint fails');
        CALL sp_test_expect_error('FOREIGN KEY: author with books cannot be deleted',
            'DELETE FROM authors WHERE author_id = @t_author', 'foreign key constraint fails');
        CALL sp_test_expect_error('UNIQUE: duplicate member e-mail rejected',
            'INSERT INTO members (first_name, last_name, email, password_salt, password_hash) VALUES (''X'', ''Y'', ''test.one@example.com'', ''s'', ''h'')',
            'Duplicate entry');
        CALL sp_test_expect_error('CHECK: invalid e-mail rejected',
            'UPDATE members SET email = ''not-an-email'' WHERE member_id = @t_m1', 'chk_members_email');
        CALL sp_test_expect_error('CHECK: phone must be 10 digits',
            'UPDATE members SET phone = ''12AB'' WHERE member_id = @t_m1', 'chk_members_phone');
        CALL sp_test_expect_error('CHECK: due date must be after loan date',
            'INSERT INTO loans (copy_id, member_id, loan_date, due_date) VALUES (@t_copy_a1, @t_m1, CURDATE(), CURDATE() - INTERVAL 1 DAY)',
            'chk_loans_due_after_loan');
        CALL sp_test_expect_error('NOT NULL: book title is required',
            'INSERT INTO books (isbn, title, author_id) VALUES (''9780000000004'', NULL, @t_author)', 'cannot be null');
    ROLLBACK;

    
    CALL sp_test_check('fn_overdue_fine: returned on time = 0',
        '0.00', CAST(fn_overdue_fine('2026-01-10', '2026-01-08') AS CHAR));
    CALL sp_test_check('fn_overdue_fine: 7 days late = 35',
        '35.00', CAST(fn_overdue_fine('2026-01-10', '2026-01-17') AS CHAR));
    CALL sp_test_check('fn_overdue_fine: capped at 500',
        '500.00', CAST(fn_overdue_fine('2026-01-10', '2026-12-31') AS CHAR));

    
    SELECT COUNT(*) INTO v_text FROM books b
     WHERE total_copies <> (SELECT COUNT(*) FROM book_copies c WHERE c.book_id = b.book_id)
        OR available_copies <> (SELECT COUNT(*) FROM book_copies c WHERE c.book_id = b.book_id AND c.status = 'available');
    CALL sp_test_check('Data: book counters match copies table', '0', v_text);
    SELECT COUNT(*) INTO v_text FROM book_copies c
     WHERE (c.status = 'on_loan') <> EXISTS (SELECT 1 FROM loans l WHERE l.copy_id = c.copy_id AND l.status = 'active');
    CALL sp_test_check('Data: on_loan copies = copies with an active loan', '0', v_text);
    SELECT COUNT(*) INTO v_text FROM loans l LEFT JOIN returns r ON r.loan_id = l.loan_id
     WHERE (l.status = 'returned') <> (r.return_id IS NOT NULL);
    CALL sp_test_check('Data: every returned loan has exactly one return row', '0', v_text);

    SELECT * FROM test_results ORDER BY test_no;
    SELECT SUM(result = 'PASS') AS passed, SUM(result = 'FAIL') AS failed, COUNT(*) AS total
      FROM test_results;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_test_check` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_test_check`(IN p_name VARCHAR(120), IN p_expected VARCHAR(255), IN p_actual VARCHAR(255))
BEGIN
    INSERT INTO test_results (test_name, expected, actual, result)
    VALUES (p_name, p_expected, COALESCE(p_actual, 'NULL'),
            IF(p_expected <=> p_actual, 'PASS', 'FAIL'));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_test_expect_error` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_test_expect_error`(IN p_name VARCHAR(120), IN p_sql TEXT, IN p_pattern VARCHAR(100))
BEGIN
    DECLARE v_error VARCHAR(500);
    CALL sp_test_try(p_sql, v_error);
    INSERT INTO test_results (test_name, expected, actual, result)
    VALUES (p_name, CONCAT('error ~ "', p_pattern, '"'), COALESCE(v_error, 'no error'),
            IF(v_error LIKE CONCAT('%', p_pattern, '%'), 'PASS', 'FAIL'));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_test_fixture` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_test_fixture`()
BEGIN
    INSERT INTO authors (first_name, last_name) VALUES ('Test', 'Fixture-Author');
    SET @t_author = LAST_INSERT_ID();
    INSERT INTO books (isbn, title, author_id, genre) VALUES ('9780000000001', 'Test Book A', @t_author, 'Testing');
    SET @t_book_a = LAST_INSERT_ID();
    INSERT INTO books (isbn, title, author_id, genre) VALUES ('9780000000002', 'Test Book B', @t_author, 'Testing');
    SET @t_book_b = LAST_INSERT_ID();
    INSERT INTO book_copies (book_id, barcode) VALUES (@t_book_a, 'TST-A-01');
    SET @t_copy_a1 = LAST_INSERT_ID();
    INSERT INTO book_copies (book_id, barcode) VALUES (@t_book_a, 'TST-A-02');
    SET @t_copy_a2 = LAST_INSERT_ID();
    INSERT INTO book_copies (book_id, barcode) VALUES (@t_book_b, 'TST-B-01');
    SET @t_copy_b1 = LAST_INSERT_ID();
    INSERT INTO members (first_name, last_name, email, password_salt, password_hash)
    VALUES ('Test', 'One', 'test.one@example.com', 'aaaaaaaaaaaaaaaa', SHA2('aaaaaaaaaaaaaaaapass123', 256));
    SET @t_m1 = LAST_INSERT_ID();
    INSERT INTO members (first_name, last_name, email, password_salt, password_hash)
    VALUES ('Test', 'Two', 'test.two@example.com', 'bbbbbbbbbbbbbbbb', SHA2('bbbbbbbbbbbbbbbbpass123', 256));
    SET @t_m2 = LAST_INSERT_ID();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_test_try` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `sp_test_try`(IN p_sql TEXT, OUT p_error VARCHAR(500))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 p_error = MESSAGE_TEXT;
    END;
    SET p_error = NULL;
    SET @test_sql = p_sql;
    PREPARE test_stmt FROM @test_sql;
    EXECUTE test_stmt;
    DEALLOCATE PREPARE test_stmt;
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
-- Final view structure for view `v_active_loans`
--

/*!50001 DROP VIEW IF EXISTS `v_active_loans`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_active_loans` AS select `l`.`loan_id` AS `loan_id`,`l`.`member_id` AS `member_id`,concat(`m`.`first_name`,' ',`m`.`last_name`) AS `member_name`,`m`.`email` AS `email`,`c`.`copy_id` AS `copy_id`,`c`.`barcode` AS `barcode`,`b`.`book_id` AS `book_id`,`b`.`title` AS `title`,`l`.`loan_date` AS `loan_date`,`l`.`due_date` AS `due_date`,`l`.`renewal_count` AS `renewal_count`,(to_days(`l`.`due_date`) - to_days(curdate())) AS `days_left`,(`l`.`due_date` < curdate()) AS `is_overdue`,`l`.`reminder_sent_on` AS `reminder_sent_on` from (((`loans` `l` join `members` `m` on((`m`.`member_id` = `l`.`member_id`))) join `book_copies` `c` on((`c`.`copy_id` = `l`.`copy_id`))) join `books` `b` on((`b`.`book_id` = `c`.`book_id`))) where (`l`.`status` = 'active') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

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
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_available_books` AS select `v_book_catalog`.`book_id` AS `book_id`,`v_book_catalog`.`isbn` AS `isbn`,`v_book_catalog`.`title` AS `title`,`v_book_catalog`.`author` AS `author`,`v_book_catalog`.`genre` AS `genre`,`v_book_catalog`.`publish_year` AS `publish_year`,`v_book_catalog`.`available_copies` AS `available_copies`,`v_book_catalog`.`total_copies` AS `total_copies` from `v_book_catalog` where (`v_book_catalog`.`available_copies` > 0) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_book_catalog`
--

/*!50001 DROP VIEW IF EXISTS `v_book_catalog`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_book_catalog` AS select `b`.`book_id` AS `book_id`,`b`.`isbn` AS `isbn`,`b`.`title` AS `title`,concat(`a`.`first_name`,' ',`a`.`last_name`) AS `author`,`b`.`author_id` AS `author_id`,`b`.`genre` AS `genre`,`b`.`publisher` AS `publisher`,`b`.`publish_year` AS `publish_year`,`b`.`total_copies` AS `total_copies`,`b`.`available_copies` AS `available_copies`,(case when (`b`.`available_copies` > 0) then 'Available' when (`b`.`total_copies` = 0) then 'No copies' else 'All on loan' end) AS `availability`,(select count(0) from (`loans` `l` join `book_copies` `c` on((`c`.`copy_id` = `l`.`copy_id`))) where (`c`.`book_id` = `b`.`book_id`)) AS `times_borrowed` from (`books` `b` join `authors` `a` on((`a`.`author_id` = `b`.`author_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_due_soon`
--

/*!50001 DROP VIEW IF EXISTS `v_due_soon`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_due_soon` AS select `v_active_loans`.`loan_id` AS `loan_id`,`v_active_loans`.`member_id` AS `member_id`,`v_active_loans`.`member_name` AS `member_name`,`v_active_loans`.`email` AS `email`,`v_active_loans`.`title` AS `title`,`v_active_loans`.`due_date` AS `due_date`,`v_active_loans`.`days_left` AS `days_left`,`v_active_loans`.`reminder_sent_on` AS `reminder_sent_on` from `v_active_loans` where (`v_active_loans`.`days_left` between 0 and `fn_setting`('reminder_days')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_fine_details`
--

/*!50001 DROP VIEW IF EXISTS `v_fine_details`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_fine_details` AS select `f`.`fine_id` AS `fine_id`,`f`.`loan_id` AS `loan_id`,`f`.`member_id` AS `member_id`,concat(`m`.`first_name`,' ',`m`.`last_name`) AS `member_name`,`m`.`email` AS `email`,`b`.`title` AS `title`,`f`.`fine_type` AS `fine_type`,`f`.`days_overdue` AS `days_overdue`,`f`.`amount` AS `amount`,`f`.`issued_date` AS `issued_date`,`f`.`status` AS `status`,`f`.`paid_date` AS `paid_date` from ((((`fines` `f` join `members` `m` on((`m`.`member_id` = `f`.`member_id`))) join `loans` `l` on((`l`.`loan_id` = `f`.`loan_id`))) join `book_copies` `c` on((`c`.`copy_id` = `l`.`copy_id`))) join `books` `b` on((`b`.`book_id` = `c`.`book_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_genre_stats`
--

/*!50001 DROP VIEW IF EXISTS `v_genre_stats`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_genre_stats` AS select `b`.`genre` AS `genre`,count(distinct `b`.`book_id`) AS `titles`,count(distinct `c`.`copy_id`) AS `copies`,count(`l`.`loan_id`) AS `loans` from ((`books` `b` left join `book_copies` `c` on((`c`.`book_id` = `b`.`book_id`))) left join `loans` `l` on((`l`.`copy_id` = `c`.`copy_id`))) group by `b`.`genre` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_member_summary`
--

/*!50001 DROP VIEW IF EXISTS `v_member_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_member_summary` AS select `m`.`member_id` AS `member_id`,concat(`m`.`first_name`,' ',`m`.`last_name`) AS `member_name`,`m`.`email` AS `email`,`m`.`phone` AS `phone`,`m`.`role` AS `role`,`m`.`status` AS `status`,`m`.`membership_date` AS `membership_date`,timestampdiff(MONTH,`m`.`membership_date`,curdate()) AS `months_as_member`,`m`.`max_loans` AS `max_loans`,count(`l`.`loan_id`) AS `total_loans`,coalesce(sum((`l`.`status` = 'active')),0) AS `active_loans`,coalesce(sum(((`l`.`status` = 'active') and (`l`.`due_date` < curdate()))),0) AS `overdue_loans`,`fn_member_unpaid_fines`(`m`.`member_id`) AS `unpaid_fines` from (`members` `m` left join `loans` `l` on((`l`.`member_id` = `m`.`member_id`))) group by `m`.`member_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_monthly_activity`
--

/*!50001 DROP VIEW IF EXISTS `v_monthly_activity`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_monthly_activity` AS select date_format(`l`.`loan_date`,'%Y-%m') AS `month`,count(0) AS `loans_issued`,count(`r`.`return_id`) AS `returned`,coalesce(sum((`r`.`return_date` > `l`.`due_date`)),0) AS `returned_late` from (`loans` `l` left join `returns` `r` on((`r`.`loan_id` = `l`.`loan_id`))) group by date_format(`l`.`loan_date`,'%Y-%m') */;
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
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_most_borrowed` AS select `b`.`book_id` AS `book_id`,`b`.`title` AS `title`,concat(`a`.`first_name`,' ',`a`.`last_name`) AS `author`,`b`.`genre` AS `genre`,count(`l`.`loan_id`) AS `times_borrowed`,count(distinct `l`.`member_id`) AS `unique_readers`,max(`l`.`loan_date`) AS `last_borrowed`,dense_rank() OVER (ORDER BY count(`l`.`loan_id`) desc )  AS `popularity_rank` from (((`books` `b` join `authors` `a` on((`a`.`author_id` = `b`.`author_id`))) join `book_copies` `c` on((`c`.`book_id` = `b`.`book_id`))) join `loans` `l` on((`l`.`copy_id` = `c`.`copy_id`))) group by `b`.`book_id`,`b`.`title`,`a`.`first_name`,`a`.`last_name`,`b`.`genre` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_overdue_loans`
--

/*!50001 DROP VIEW IF EXISTS `v_overdue_loans`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_overdue_loans` AS select `v_active_loans`.`loan_id` AS `loan_id`,`v_active_loans`.`member_id` AS `member_id`,`v_active_loans`.`member_name` AS `member_name`,`v_active_loans`.`email` AS `email`,`v_active_loans`.`barcode` AS `barcode`,`v_active_loans`.`title` AS `title`,`v_active_loans`.`loan_date` AS `loan_date`,`v_active_loans`.`due_date` AS `due_date`,(to_days(curdate()) - to_days(`v_active_loans`.`due_date`)) AS `days_overdue`,`fn_overdue_fine`(`v_active_loans`.`due_date`,curdate()) AS `fine_to_date` from `v_active_loans` where (`v_active_loans`.`due_date` < curdate()) */;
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

-- Dump completed on 2026-12-15 12:00:52
