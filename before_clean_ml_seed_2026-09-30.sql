-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: siksha_sarathi
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.3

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
-- Table structure for table `attendance_records`
--

DROP TABLE IF EXISTS `attendance_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_records` (
  `id` int NOT NULL AUTO_INCREMENT,
  `attendance_session_id` int NOT NULL,
  `student_id` int NOT NULL,
  `status` varchar(20) NOT NULL,
  `note` varchar(255) NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_attendance_session_student` (`attendance_session_id`,`student_id`),
  KEY `fk_attendance_records_student` (`student_id`),
  CONSTRAINT `fk_attendance_records_session` FOREIGN KEY (`attendance_session_id`) REFERENCES `attendance_sessions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_attendance_records_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_records`
--

LOCK TABLES `attendance_records` WRITE;
/*!40000 ALTER TABLE `attendance_records` DISABLE KEYS */;
INSERT INTO `attendance_records` VALUES (3,1,3,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(4,1,4,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(5,1,5,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(6,1,6,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(7,1,7,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(8,1,8,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(9,1,9,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(10,1,10,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(11,1,11,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(12,1,12,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41'),(13,1,1,'present','','2026-09-17 05:54:41','2026-09-17 05:54:41');
/*!40000 ALTER TABLE `attendance_records` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_sessions`
--

DROP TABLE IF EXISTS `attendance_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_sessions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `teacher_user_id` int NOT NULL,
  `class_id` int NOT NULL,
  `attendance_date` date NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_daily_class_attendance` (`class_id`,`attendance_date`),
  KEY `idx_attendance_class_date` (`class_id`,`attendance_date`),
  KEY `fk_attendance_sessions_teacher` (`teacher_user_id`),
  CONSTRAINT `fk_attendance_sessions_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_attendance_sessions_teacher` FOREIGN KEY (`teacher_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_sessions`
--

LOCK TABLES `attendance_sessions` WRITE;
/*!40000 ALTER TABLE `attendance_sessions` DISABLE KEYS */;
INSERT INTO `attendance_sessions` VALUES (1,6,1,'2026-09-16','2026-09-16 06:40:57','2026-09-16 06:40:57');
/*!40000 ALTER TABLE `attendance_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_history`
--

DROP TABLE IF EXISTS `chat_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_history` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `question` text,
  `answer` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `chat_history_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_history`
--

LOCK TABLES `chat_history` WRITE;
/*!40000 ALTER TABLE `chat_history` DISABLE KEYS */;
INSERT INTO `chat_history` VALUES (1,2,'What is photosynthesis?','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-17 13:02:19'),(2,2,'what is photosynthesis?','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-17 13:10:43'),(3,2,'What is photosynthesis?','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-18 01:28:12'),(4,2,'what is photosynthesis','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-18 01:48:06'),(5,2,'what is photosynthesis','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-18 01:56:26'),(6,2,'What is a quadratic equation?','I am Siksha Sarathi AI Assistant. I can help you with secondary level subjects. Please ask a specific question.','2026-08-18 14:14:13'),(7,2,'what is photosynthesis','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-18 14:19:40'),(8,2,'what is photosynthesis?','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-18 14:20:37'),(9,2,'what is photosynthesis?','Photosynthesis is the process where green plants prepare food using sunlight, carbon dioxide and water.','2026-08-18 14:20:37'),(10,2,'Explain Newton’s first law of motion.','I am Siksha Sarathi AI Assistant. I can help you with secondary level subjects. Please ask a specific question.','2026-09-16 05:39:10'),(11,2,'Explain Newton’s first law of motion.','I am Siksha Sarathi AI Assistant. I can help you with secondary level subjects. Please ask a specific question.','2026-09-16 05:39:15'),(12,2,'Explain Newton\'s second law with a simple Grade 10 example.','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept such as photosynthesis, cells, democracy or Muna Madan, or ask your teacher.','2026-09-20 13:38:20'),(13,2,'newtons 2nd law','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept such as photosynthesis, cells, democracy or Muna Madan, or ask your teacher.','2026-09-20 13:50:14'),(14,2,'Explain Newton’s second law of motion with a simple Grade 10 numerical example.','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept such as photosynthesis, cells, democracy or Muna Madan, or ask your teacher.','2026-09-20 13:52:05'),(15,2,'Explain newthons 3rd law','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept such as photosynthesis, cells, democracy or Muna Madan, or ask your teacher.','2026-09-20 14:13:13'),(16,2,'Explain Newton\'s @nd law of motion','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept such as photosynthesis, cells, democracy or Muna Madan, or ask your teacher.','2026-09-23 08:51:18'),(17,2,'Explain Newton’s first law of motion.','Newton\'s first law says that an object remains at rest or keeps moving unless a net force changes its state of motion.','2026-09-29 17:08:42'),(18,2,'Explain Newton’s first law of motion.','Newton\'s first law says that an object remains at rest or keeps moving unless a net force changes its state of motion.','2026-09-29 21:59:14'),(19,2,'Explain Newton’s first law of motion.','Newton\'s first law says that an object remains at rest or keeps moving unless a net force changes its state of motion.','2026-09-29 21:59:25'),(20,2,'What is science?','I can help with this topic using the learning context available for your class. Please read the relevant note or recommendation and ask a specific follow-up question if needed.','2026-09-29 22:05:20'),(21,2,'Explain Newton’s first law of motion.','Newton\'s first law says that an object remains at rest or keeps moving unless a net force changes its state of motion.','2026-09-29 22:06:46'),(22,2,'What is science?','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept, or check the textbook or teacher guidance for the exact school material.','2026-09-29 22:19:07'),(23,2,'what is photosynthesis?','Photosynthesis is the process in which green plants use sunlight, carbon dioxide and water to make glucose, releasing oxygen.','2026-09-29 22:24:13'),(24,2,'What is science?','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept, or check the textbook or teacher guidance for the exact school material.','2026-09-29 22:24:55'),(25,2,'Define science?','The online tutor is unavailable, so I can only provide limited offline help for this question. Please ask about a specific concept, or check the textbook or teacher guidance for the exact school material.','2026-09-29 22:29:13');
/*!40000 ALTER TABLE `chat_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_messages`
--

DROP TABLE IF EXISTS `chat_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_messages` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `room_id` int NOT NULL,
  `sender_user_id` int NOT NULL,
  `message` varchar(2000) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_chat_messages_room_page` (`room_id`,`id`),
  KEY `idx_chat_messages_sender` (`sender_user_id`,`id`),
  CONSTRAINT `fk_chat_messages_room` FOREIGN KEY (`room_id`) REFERENCES `chat_rooms` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_chat_messages_sender` FOREIGN KEY (`sender_user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_messages`
--

LOCK TABLES `chat_messages` WRITE;
/*!40000 ALTER TABLE `chat_messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `chat_messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_rooms`
--

DROP TABLE IF EXISTS `chat_rooms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_rooms` (
  `id` int NOT NULL AUTO_INCREMENT,
  `room_type` enum('class','subject','staff') NOT NULL,
  `class_id` int DEFAULT NULL,
  `subject_id` int DEFAULT NULL,
  `class_room_key` int GENERATED ALWAYS AS ((case when (`room_type` = _utf8mb4'class') then `class_id` else NULL end)) VIRTUAL,
  `subject_room_class_key` int GENERATED ALWAYS AS ((case when (`room_type` = _utf8mb4'subject') then `class_id` else NULL end)) VIRTUAL,
  `subject_room_subject_key` int GENERATED ALWAYS AS ((case when (`room_type` = _utf8mb4'subject') then `subject_id` else NULL end)) VIRTUAL,
  `staff_room_key` tinyint GENERATED ALWAYS AS ((case when (`room_type` = _utf8mb4'staff') then 1 else NULL end)) VIRTUAL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_chat_class_room` (`class_room_key`),
  UNIQUE KEY `uq_chat_subject_room` (`subject_room_class_key`,`subject_room_subject_key`),
  UNIQUE KEY `uq_chat_staff_room` (`staff_room_key`),
  KEY `idx_chat_rooms_class_subject` (`class_id`,`subject_id`),
  KEY `fk_chat_rooms_subject` (`subject_id`),
  CONSTRAINT `fk_chat_rooms_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_chat_rooms_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_chat_room_scope` CHECK ((((`room_type` = _utf8mb4'class') and (`class_id` is not null) and (`subject_id` is null)) or ((`room_type` = _utf8mb4'subject') and (`class_id` is not null) and (`subject_id` is not null)) or ((`room_type` = _utf8mb4'staff') and (`class_id` is null) and (`subject_id` is null))))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_rooms`
--

LOCK TABLES `chat_rooms` WRITE;
/*!40000 ALTER TABLE `chat_rooms` DISABLE KEYS */;
INSERT INTO `chat_rooms` (`id`, `room_type`, `class_id`, `subject_id`, `created_at`) VALUES (1,'subject',1,1,'2026-09-29 17:46:17'),(2,'class',1,NULL,'2026-09-29 17:46:17'),(3,'staff',NULL,NULL,'2026-09-29 17:46:17'),(4,'class',2,NULL,'2026-09-30 07:34:36');
/*!40000 ALTER TABLE `chat_rooms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `class_teacher_assignments`
--

DROP TABLE IF EXISTS `class_teacher_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `class_teacher_assignments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `teacher_user_id` int NOT NULL,
  `class_id` int NOT NULL,
  `academic_year` varchar(20) DEFAULT NULL,
  `started_at` datetime NOT NULL,
  `ended_at` datetime DEFAULT NULL,
  `active_class_id` int GENERATED ALWAYS AS ((case when (`ended_at` is null) then `class_id` else NULL end)) VIRTUAL,
  `active_teacher_user_id` int GENERATED ALWAYS AS ((case when (`ended_at` is null) then `teacher_user_id` else NULL end)) VIRTUAL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_class_teacher_active_class` (`active_class_id`),
  UNIQUE KEY `uq_class_teacher_active_teacher` (`active_teacher_user_id`),
  KEY `idx_class_teacher_class_status` (`class_id`,`ended_at`),
  KEY `idx_teacher_class_teacher_current` (`teacher_user_id`,`ended_at`),
  CONSTRAINT `fk_class_teacher_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_class_teacher_teacher` FOREIGN KEY (`teacher_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `class_teacher_assignments`
--

LOCK TABLES `class_teacher_assignments` WRITE;
/*!40000 ALTER TABLE `class_teacher_assignments` DISABLE KEYS */;
INSERT INTO `class_teacher_assignments` (`id`, `teacher_user_id`, `class_id`, `academic_year`, `started_at`, `ended_at`, `created_at`) VALUES (1,6,1,NULL,'2026-09-16 12:07:26','2026-09-29 23:07:58','2026-09-16 06:22:26'),(2,6,1,'2083/2084','2026-09-29 23:07:58',NULL,'2026-09-29 17:22:58');
/*!40000 ALTER TABLE `class_teacher_assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `classes`
--

DROP TABLE IF EXISTS `classes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `classes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `grade` varchar(20) NOT NULL,
  `section` varchar(50) NOT NULL DEFAULT 'Default',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_class_grade_section` (`grade`,`section`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `classes`
--

LOCK TABLES `classes` WRITE;
/*!40000 ALTER TABLE `classes` DISABLE KEYS */;
INSERT INTO `classes` VALUES (1,'Grade 10','10','Default','2026-09-14 08:59:30'),(2,'Grade 9 A','9','A','2026-09-25 08:46:11');
/*!40000 ALTER TABLE `classes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ml_prediction_audits`
--

DROP TABLE IF EXISTS `ml_prediction_audits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ml_prediction_audits` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `teacher_user_id` int NOT NULL,
  `class_id` int NOT NULL,
  `subject` varchar(100) NOT NULL,
  `as_of_date` date NOT NULL,
  `prediction_status` varchar(40) NOT NULL DEFAULT 'model_unavailable',
  `prediction_percent` decimal(5,2) DEFAULT NULL,
  `fallback` varchar(50) DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `model_version` varchar(64) NOT NULL,
  `model_type` varchar(64) DEFAULT NULL,
  `artifact_version` varchar(64) DEFAULT NULL,
  `feature_contract_version` varchar(32) DEFAULT NULL,
  `validation_mae` decimal(10,4) DEFAULT NULL,
  `model_training_timestamp` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ml_prediction_audit_identity` (`student_id`,`class_id`,`subject`,`as_of_date`,`model_version`),
  KEY `idx_ml_prediction_audits_student_date` (`student_id`,`as_of_date`),
  KEY `idx_ml_prediction_audits_status` (`prediction_status`,`as_of_date`),
  KEY `idx_ml_prediction_audits_subject` (`subject`,`as_of_date`),
  KEY `idx_ml_prediction_audits_model_version` (`model_version`,`model_training_timestamp`),
  KEY `fk_ml_prediction_audits_teacher` (`teacher_user_id`),
  KEY `fk_ml_prediction_audits_class` (`class_id`),
  CONSTRAINT `fk_ml_prediction_audits_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ml_prediction_audits_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ml_prediction_audits_teacher` FOREIGN KEY (`teacher_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ml_prediction_audits`
--

LOCK TABLES `ml_prediction_audits` WRITE;
/*!40000 ALTER TABLE `ml_prediction_audits` DISABLE KEYS */;
/*!40000 ALTER TABLE `ml_prediction_audits` ENABLE KEYS */;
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
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_ml_prediction_audits_no_update` BEFORE UPDATE ON `ml_prediction_audits` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ml_prediction_audits rows are immutable';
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
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_ml_prediction_audits_no_delete` BEFORE DELETE ON `ml_prediction_audits` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ml_prediction_audits rows are immutable';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `monthly_attendance_records`
--

DROP TABLE IF EXISTS `monthly_attendance_records`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `monthly_attendance_records` (
  `id` int NOT NULL AUTO_INCREMENT,
  `summary_id` int NOT NULL,
  `student_id` int NOT NULL,
  `present_days` int NOT NULL,
  `note` varchar(255) NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_monthly_attendance_student` (`summary_id`,`student_id`),
  KEY `fk_monthly_attendance_student` (`student_id`),
  CONSTRAINT `fk_monthly_attendance_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_monthly_attendance_summary` FOREIGN KEY (`summary_id`) REFERENCES `monthly_attendance_summaries` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_monthly_present_days` CHECK ((`present_days` between 0 and 31))
) ENGINE=InnoDB AUTO_INCREMENT=49 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `monthly_attendance_records`
--

LOCK TABLES `monthly_attendance_records` WRITE;
/*!40000 ALTER TABLE `monthly_attendance_records` DISABLE KEYS */;
INSERT INTO `monthly_attendance_records` VALUES (38,1,3,25,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(39,1,4,26,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(40,1,5,22,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(41,1,6,20,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(42,1,7,22,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(43,1,8,21,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(44,1,9,20,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(45,1,10,22,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(46,1,11,25,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(47,1,12,23,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04'),(48,1,1,24,'Converted from existing daily attendance','2026-09-20 07:52:04','2026-09-20 07:52:04');
/*!40000 ALTER TABLE `monthly_attendance_records` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `monthly_attendance_summaries`
--

DROP TABLE IF EXISTS `monthly_attendance_summaries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `monthly_attendance_summaries` (
  `id` int NOT NULL AUTO_INCREMENT,
  `teacher_user_id` int NOT NULL,
  `class_id` int NOT NULL,
  `attendance_month` date NOT NULL,
  `total_school_days` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_monthly_class_attendance` (`class_id`,`attendance_month`),
  KEY `idx_monthly_attendance_class_month` (`class_id`,`attendance_month`),
  KEY `fk_monthly_attendance_teacher` (`teacher_user_id`),
  CONSTRAINT `fk_monthly_attendance_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_monthly_attendance_teacher` FOREIGN KEY (`teacher_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_monthly_total_days` CHECK ((`total_school_days` between 1 and 31))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `monthly_attendance_summaries`
--

LOCK TABLES `monthly_attendance_summaries` WRITE;
/*!40000 ALTER TABLE `monthly_attendance_summaries` DISABLE KEYS */;
INSERT INTO `monthly_attendance_summaries` VALUES (1,6,1,'2026-09-01',26,'2026-09-20 07:06:22','2026-09-20 07:11:47');
/*!40000 ALTER TABLE `monthly_attendance_summaries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `note_attachments`
--

DROP TABLE IF EXISTS `note_attachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `note_attachments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `note_id` int NOT NULL,
  `original_filename` varchar(255) NOT NULL,
  `stored_filename` varchar(64) NOT NULL,
  `mime_type` varchar(255) NOT NULL,
  `size_bytes` bigint unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_note_attachments_stored_filename` (`stored_filename`),
  KEY `idx_note_attachments_note_id` (`note_id`),
  CONSTRAINT `fk_note_attachments_note` FOREIGN KEY (`note_id`) REFERENCES `notes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `note_attachments`
--

LOCK TABLES `note_attachments` WRITE;
/*!40000 ALTER TABLE `note_attachments` DISABLE KEYS */;
/*!40000 ALTER TABLE `note_attachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notes`
--

DROP TABLE IF EXISTS `notes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(200) DEFAULT NULL,
  `subject` varchar(100) DEFAULT NULL,
  `chapter` varchar(100) DEFAULT NULL,
  `target_class_id` int DEFAULT NULL,
  `target_student_id` int DEFAULT NULL,
  `content` text,
  `uploaded_by` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `uploaded_by` (`uploaded_by`),
  KEY `idx_notes_target_class` (`target_class_id`),
  KEY `idx_notes_target_student` (`target_student_id`),
  CONSTRAINT `fk_notes_target_class` FOREIGN KEY (`target_class_id`) REFERENCES `classes` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_notes_target_student` FOREIGN KEY (`target_student_id`) REFERENCES `students` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `notes_ibfk_1` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`),
  CONSTRAINT `chk_notes_student_requires_class` CHECK (((`target_student_id` is null) or (`target_class_id` is not null)))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notes`
--

LOCK TABLES `notes` WRITE;
/*!40000 ALTER TABLE `notes` DISABLE KEYS */;
INSERT INTO `notes` VALUES (3,'Animals and Plants','Science','Chapter 5',NULL,NULL,'Plants and animals are distinct groups of multicellular eukaryotes that rely on each other for survival through complex ecological interactions. Plants are producers that create their own food via photosynthesis, while animals are consumers that ingest other organisms for energy. \n\nThe relationship between these groups is defined by several key factors:\n\nNutrition and Gas Exchange: Plants convert sunlight, water, and carbon dioxide into oxygen and nutrients. Animals breathe in this oxygen and exhale carbon dioxide, which plants require for photosynthesis.\nFood Webs: Plants form the base of the food chain, providing direct food for herbivores and indirect food for carnivores. Decomposing animal remains also return essential nutrients to the soil for plant growth. \nReproduction and Dispersal: Many plants depend on animals for pollination (transferring pollen via nectar or pollen) and seed dispersal (moving seeds through ingestion or attachment), ensuring plant reproduction and spread. \nCo-evolution: These species have evolved together for millions of years, developing specialized structures and behaviors, such as flower shapes matching pollinator tongues or defensive thorns deterring herbivores.',6,'2026-09-29 16:34:28');
/*!40000 ALTER TABLE `notes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notice_recipients`
--

DROP TABLE IF EXISTS `notice_recipients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notice_recipients` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `notice_id` int NOT NULL,
  `user_id` int NOT NULL,
  `delivered_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `read_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_notice_recipient` (`notice_id`,`user_id`),
  KEY `idx_notice_recipients_user_read` (`user_id`,`read_at`),
  KEY `idx_notice_recipients_notice` (`notice_id`),
  CONSTRAINT `fk_notice_recipients_notice` FOREIGN KEY (`notice_id`) REFERENCES `notices` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_notice_recipients_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notice_recipients`
--

LOCK TABLES `notice_recipients` WRITE;
/*!40000 ALTER TABLE `notice_recipients` DISABLE KEYS */;
INSERT INTO `notice_recipients` VALUES (1,1,6,'2026-09-29 17:38:38','2026-09-29 17:46:56'),(2,2,2,'2026-09-29 17:40:26','2026-09-29 20:24:39'),(3,2,12,'2026-09-29 17:40:26',NULL),(4,2,13,'2026-09-29 17:40:26',NULL),(5,2,14,'2026-09-29 17:40:26',NULL),(6,2,15,'2026-09-29 17:40:26',NULL),(7,2,16,'2026-09-29 17:40:26',NULL),(8,2,17,'2026-09-29 17:40:26',NULL),(9,2,18,'2026-09-29 17:40:26',NULL),(10,2,19,'2026-09-29 17:40:26',NULL),(11,2,20,'2026-09-29 17:40:26',NULL),(12,2,21,'2026-09-29 17:40:26',NULL);
/*!40000 ALTER TABLE `notice_recipients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notices`
--

DROP TABLE IF EXISTS `notices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notices` (
  `id` int NOT NULL AUTO_INCREMENT,
  `created_by_user_id` int NOT NULL,
  `title` varchar(200) NOT NULL,
  `body` text NOT NULL,
  `visibility` varchar(20) NOT NULL DEFAULT 'internal',
  `audience_type` varchar(20) NOT NULL,
  `target_class_id` int DEFAULT NULL,
  `target_subject_id` int DEFAULT NULL,
  `target_user_id` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_notices_visibility_created` (`visibility`,`created_at`),
  KEY `idx_notices_creator_created` (`created_by_user_id`,`created_at`),
  KEY `fk_notices_target_class` (`target_class_id`),
  KEY `fk_notices_target_subject` (`target_subject_id`),
  KEY `fk_notices_target_user` (`target_user_id`),
  CONSTRAINT `fk_notices_creator` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_notices_target_class` FOREIGN KEY (`target_class_id`) REFERENCES `classes` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_notices_target_subject` FOREIGN KEY (`target_subject_id`) REFERENCES `subjects` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `fk_notices_target_user` FOREIGN KEY (`target_user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_notices_audience` CHECK ((`audience_type` in (_utf8mb4'all',_utf8mb4'students',_utf8mb4'teachers',_utf8mb4'class',_utf8mb4'subject',_utf8mb4'student',_utf8mb4'teacher'))),
  CONSTRAINT `chk_notices_public_scope` CHECK (((`visibility` <> _utf8mb4'public') or (`audience_type` = _utf8mb4'all'))),
  CONSTRAINT `chk_notices_target_scope` CHECK ((((`audience_type` in (_utf8mb4'all',_utf8mb4'students',_utf8mb4'teachers')) and (`target_class_id` is null) and (`target_subject_id` is null) and (`target_user_id` is null)) or ((`audience_type` = _utf8mb4'class') and (`target_class_id` is not null) and (`target_subject_id` is null) and (`target_user_id` is null)) or ((`audience_type` = _utf8mb4'subject') and (`target_class_id` is not null) and (`target_subject_id` is not null) and (`target_user_id` is null)) or ((`audience_type` in (_utf8mb4'student',_utf8mb4'teacher')) and (`target_class_id` is null) and (`target_subject_id` is null) and (`target_user_id` is not null)))),
  CONSTRAINT `chk_notices_visibility` CHECK ((`visibility` in (_utf8mb4'internal',_utf8mb4'public')))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notices`
--

LOCK TABLES `notices` WRITE;
/*!40000 ALTER TABLE `notices` DISABLE KEYS */;
INSERT INTO `notices` VALUES (1,1,'meeting','meeting at staffroom at 10','internal','teachers',NULL,NULL,NULL,'2026-09-29 17:38:38'),(2,6,'Extra class off','This is to notify that class is off on saturday.','internal','subject',1,1,NULL,'2026-09-29 17:40:26');
/*!40000 ALTER TABLE `notices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paper_assessment_scores`
--

DROP TABLE IF EXISTS `paper_assessment_scores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paper_assessment_scores` (
  `id` int NOT NULL AUTO_INCREMENT,
  `assessment_id` int NOT NULL,
  `student_id` int NOT NULL,
  `marks_obtained` decimal(7,2) DEFAULT NULL,
  `is_absent` tinyint(1) NOT NULL DEFAULT '0',
  `remarks` varchar(500) NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_paper_assessment_student` (`assessment_id`,`student_id`),
  KEY `fk_paper_scores_student` (`student_id`),
  CONSTRAINT `fk_paper_scores_assessment` FOREIGN KEY (`assessment_id`) REFERENCES `paper_assessments` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_paper_scores_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=57 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paper_assessment_scores`
--

LOCK TABLES `paper_assessment_scores` WRITE;
/*!40000 ALTER TABLE `paper_assessment_scores` DISABLE KEYS */;
INSERT INTO `paper_assessment_scores` VALUES (46,1,3,70.00,0,'Good','2026-09-20 07:52:41','2026-09-20 07:52:41'),(47,1,4,49.00,0,'good','2026-09-20 07:52:41','2026-09-20 07:52:41'),(48,1,5,54.00,0,'good','2026-09-20 07:52:41','2026-09-20 07:52:41'),(49,1,6,46.00,0,'good','2026-09-20 07:52:41','2026-09-20 07:52:41'),(50,1,7,49.00,0,'good','2026-09-20 07:52:41','2026-09-20 07:52:41'),(51,1,8,64.00,0,'excellent','2026-09-20 07:52:41','2026-09-20 07:52:41'),(52,1,9,67.00,0,'excellent','2026-09-20 07:52:41','2026-09-20 07:52:41'),(53,1,10,48.00,0,'good','2026-09-20 07:52:41','2026-09-20 07:52:41'),(54,1,11,29.00,0,'Need mprovement','2026-09-20 07:52:41','2026-09-20 07:52:41'),(55,1,12,32.00,0,'Need improvement','2026-09-20 07:52:41','2026-09-20 07:52:41'),(56,1,1,45.00,0,'Average needs improvement','2026-09-20 07:52:41','2026-09-20 07:52:41');
/*!40000 ALTER TABLE `paper_assessment_scores` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paper_assessments`
--

DROP TABLE IF EXISTS `paper_assessments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paper_assessments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `teacher_user_id` int NOT NULL,
  `class_id` int NOT NULL,
  `subject` varchar(100) NOT NULL,
  `title` varchar(150) NOT NULL,
  `assessment_type` varchar(30) NOT NULL,
  `assessment_date` date NOT NULL,
  `max_marks` decimal(7,2) NOT NULL,
  `academic_year` varchar(20) NOT NULL DEFAULT '',
  `term` varchar(50) NOT NULL DEFAULT '',
  `is_published` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_paper_assessments_class_subject` (`class_id`,`subject`,`assessment_date`),
  KEY `fk_paper_assessments_teacher` (`teacher_user_id`),
  CONSTRAINT `fk_paper_assessments_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_paper_assessments_teacher` FOREIGN KEY (`teacher_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paper_assessments`
--

LOCK TABLES `paper_assessments` WRITE;
/*!40000 ALTER TABLE `paper_assessments` DISABLE KEYS */;
INSERT INTO `paper_assessments` VALUES (1,6,1,'Science','First Terminal','class_test','2026-09-16',73.00,'2083 BS','First',1,'2026-09-16 05:53:53');
/*!40000 ALTER TABLE `paper_assessments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `predictions`
--

DROP TABLE IF EXISTS `predictions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `predictions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `student_id` int DEFAULT NULL,
  `attendance` float DEFAULT NULL,
  `assignment_score` float DEFAULT NULL,
  `quiz_score` float DEFAULT NULL,
  `study_hours` float DEFAULT NULL,
  `prediction` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `student_id` (`student_id`),
  CONSTRAINT `predictions_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `predictions`
--

LOCK TABLES `predictions` WRITE;
/*!40000 ALTER TABLE `predictions` DISABLE KEYS */;
INSERT INTO `predictions` VALUES (1,1,89,45,45,4,'Needs Improvement'),(2,1,89,45,45,4,'Needs Improvement'),(3,1,86,75,74,5,'Good'),(4,1,87,79,85,3,'Good'),(5,1,98,95,99,4,'Excellent');
/*!40000 ALTER TABLE `predictions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `question_bank_options`
--

DROP TABLE IF EXISTS `question_bank_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `question_bank_options` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `question_id` bigint NOT NULL,
  `option_index` tinyint unsigned NOT NULL,
  `option_text` varchar(1000) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_question_bank_option_index` (`question_id`,`option_index`),
  CONSTRAINT `fk_question_bank_options_question` FOREIGN KEY (`question_id`) REFERENCES `question_bank_questions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_question_bank_option_index` CHECK ((`option_index` between 0 and 5))
) ENGINE=InnoDB AUTO_INCREMENT=121 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `question_bank_options`
--

LOCK TABLES `question_bank_options` WRITE;
/*!40000 ALTER TABLE `question_bank_options` DISABLE KEYS */;
INSERT INTO `question_bank_options` VALUES (1,1,0,'Newton'),(2,1,1,'Joule'),(3,1,2,'Watt'),(4,1,3,'Pascal'),(5,2,0,'An object remains at rest unless acted on by a force'),(6,2,1,'Force equals mass multiplied by acceleration'),(7,2,2,'Every action has an equal and opposite reaction'),(8,2,3,'Energy cannot be created or destroyed'),(9,3,0,'Distance divided by time'),(10,3,1,'Change in velocity divided by time'),(11,3,2,'Mass multiplied by velocity'),(12,3,3,'Force divided by distance'),(13,4,0,'Current divided by resistance'),(14,4,1,'Resistance divided by current'),(15,4,2,'Current multiplied by resistance'),(16,4,3,'Power multiplied by current'),(17,5,0,'P = VI'),(18,5,1,'P = V/I'),(19,5,2,'P = I/R'),(20,5,3,'P = V + I'),(21,6,0,'Voltage'),(22,6,1,'Current'),(23,6,2,'Resistance'),(24,6,3,'Power'),(25,7,0,'Voltage'),(26,7,1,'Current'),(27,7,2,'Resistance'),(28,7,3,'Charge used'),(29,8,0,'Acidic'),(30,8,1,'Neutral'),(31,8,2,'Basic'),(32,8,3,'Always salty'),(33,9,0,'Gain of electrons'),(34,9,1,'Loss of electrons'),(35,9,2,'Gain of neutrons'),(36,9,3,'Loss of protons'),(37,10,0,'It increases the mass of products'),(38,10,1,'It lowers activation energy'),(39,10,2,'It changes the equilibrium constant permanently'),(40,10,3,'It becomes the main product'),(41,11,0,'Carbon and oxygen'),(42,11,1,'Hydrogen and oxygen'),(43,11,2,'Carbon and hydrogen'),(44,11,3,'Carbon and nitrogen'),(45,12,0,'Hydroxyl (-OH)'),(46,12,1,'Carboxyl (-COOH)'),(47,12,2,'Amino (-NH2)'),(48,12,3,'Aldehyde (-CHO)'),(49,13,0,'Nucleus'),(50,13,1,'Chloroplast'),(51,13,2,'Mitochondrion'),(52,13,3,'Ribosome'),(53,14,0,'Four genetically different cells'),(54,14,1,'Two genetically identical daughter cells'),(55,14,2,'One cell with half the chromosome number'),(56,14,3,'Two gametes'),(57,15,0,'Adenine with cytosine'),(58,15,1,'Adenine with thymine'),(59,15,2,'Guanine with thymine'),(60,15,3,'Cytosine with adenine'),(61,16,0,'Neuron'),(62,16,1,'Alveolus'),(63,16,2,'Nephron'),(64,16,3,'Villus'),(65,17,0,'Right atrium'),(66,17,1,'Right ventricle'),(67,17,2,'Left atrium'),(68,17,3,'Left ventricle'),(69,18,0,'Phloem'),(70,18,1,'Xylem'),(71,18,2,'Epidermis'),(72,18,3,'Cambium'),(73,19,0,'Pole'),(74,19,1,'Principal focus'),(75,19,2,'Object'),(76,19,3,'Image screen'),(77,20,0,'Converging lens'),(78,20,1,'Diverging lens'),(79,20,2,'Plane mirror'),(80,20,3,'Opaque material'),(81,21,0,'v = fλ'),(82,21,1,'v = f/λ'),(83,21,2,'v = λ/f'),(84,21,3,'v = f + λ'),(85,22,0,'Sound needs a material medium for particle vibrations'),(86,22,1,'Sound is always absorbed by empty space'),(87,22,2,'Vacuum contains too much pressure'),(88,22,3,'Sound travels only through liquids'),(89,23,0,'Carbon dioxide'),(90,23,1,'Helium'),(91,23,2,'Neon'),(92,23,3,'Hydrogen'),(93,24,0,'Infrared radiation'),(94,24,1,'Ultraviolet radiation'),(95,24,2,'Radio waves'),(96,24,3,'Visible green light'),(97,25,0,'Coal'),(98,25,1,'Petroleum'),(99,25,2,'Solar energy'),(100,25,3,'Natural gas'),(101,26,0,'Mass divided by volume'),(102,26,1,'Volume divided by mass'),(103,26,2,'Mass multiplied by volume'),(104,26,3,'Weight divided by area'),(105,27,0,'Force multiplied by area'),(106,27,1,'Force divided by area'),(107,27,2,'Area divided by force'),(108,27,3,'Mass divided by volume'),(109,28,0,'Mass of the object'),(110,28,1,'Volume of the object'),(111,28,2,'Weight of the displaced fluid'),(112,28,3,'Density of the object'),(113,29,0,'Neutrons only'),(114,29,1,'Protons'),(115,29,2,'Protons plus neutrons'),(116,29,3,'Electron shells'),(117,30,0,'Sharing electron pairs equally'),(118,30,1,'Transfer of electrons between atoms'),(119,30,2,'Sharing protons'),(120,30,3,'Transfer of neutrons');
/*!40000 ALTER TABLE `question_bank_options` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `question_bank_questions`
--

DROP TABLE IF EXISTS `question_bank_questions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `question_bank_questions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_by` int NOT NULL,
  `subject_id` int NOT NULL,
  `question_text` text NOT NULL,
  `question_hash` char(64) NOT NULL,
  `topic` varchar(100) NOT NULL,
  `difficulty` varchar(20) NOT NULL,
  `curriculum_code` varchar(50) NOT NULL DEFAULT 'unspecified',
  `cognitive_level` varchar(30) NOT NULL DEFAULT 'unspecified',
  `correct_option_index` tinyint unsigned NOT NULL,
  `explanation` text,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_question_bank_owner_subject_hash` (`created_by`,`subject_id`,`question_hash`),
  KEY `idx_question_bank_owner_subject` (`created_by`,`subject_id`),
  KEY `idx_question_bank_subject_topic_difficulty` (`subject_id`,`topic`,`difficulty`),
  KEY `idx_question_bank_updated_at` (`updated_at`),
  CONSTRAINT `fk_question_bank_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_question_bank_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `chk_question_bank_cognitive_level` CHECK ((`cognitive_level` in (_utf8mb4'recall',_utf8mb4'understanding',_utf8mb4'application',_utf8mb4'higher_order',_utf8mb4'unspecified'))),
  CONSTRAINT `chk_question_bank_correct_option` CHECK ((`correct_option_index` between 0 and 5)),
  CONSTRAINT `chk_question_bank_difficulty` CHECK ((`difficulty` in (_utf8mb4'easy',_utf8mb4'medium',_utf8mb4'hard')))
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `question_bank_questions`
--

LOCK TABLES `question_bank_questions` WRITE;
/*!40000 ALTER TABLE `question_bank_questions` DISABLE KEYS */;
INSERT INTO `question_bank_questions` VALUES (1,6,1,'What is the SI unit of force?','85cb498297cdd977bc83763fd809458fc38f0c076fb209393792cb65a79cb766','Force and Motion','easy','SCI10-PHY-001','recall',0,'Force is measured in newtons (N).','2026-09-30 06:07:30','2026-09-30 06:07:30'),(2,6,1,'Which statement best describes Newton\'s Third Law of Motion?','cc9b466f6e3765efb271bc3663abc26bf07a2456eb404e128c1b45c6b508b0c0','Force and Motion','medium','SCI10-PHY-002','understanding',2,'Newton\'s Third Law states that forces occur in equal and opposite pairs.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(3,6,1,'Acceleration is calculated as:','b0df9693a5fe9f0ec1a115f99caa8d305ab8e853de3c9a2bc68eb7e9ec9f35ed','Force and Motion','easy','SCI10-PHY-003','recall',1,'Acceleration is the rate of change of velocity with time.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(4,6,1,'According to Ohm\'s law, voltage is equal to:','807717c8660072d28020eab06fed9aec3276f3ff2f981f9f92fa61cf4eecece7','Electricity','easy','SCI10-PHY-004','recall',2,'Ohm\'s law is V = IR.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(5,6,1,'Which expression gives electrical power?','d9ecc5c0eea7dae81995122745be0c22187322238984c2a6b66a80d657b722f6','Electricity','medium','SCI10-PHY-005','application',0,'Electrical power can be calculated using power = voltage × current.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(6,6,1,'In a simple series circuit, which quantity is the same through all components?','b7f8b3195d31101f650fb2c343821b05797a4b6efd5f2a29a46a2b7196477475','Electricity','medium','SCI10-PHY-006','understanding',1,'The same current flows through every component in a series circuit.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(7,6,1,'In a parallel circuit, which quantity is the same across each branch?','27c4685c5a7eb68b800949e4f6bd8bb289c3be8081e7b5196c0e4c774150b450','Electricity','medium','SCI10-PHY-007','understanding',0,'Each branch of a parallel circuit has the same potential difference.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(8,6,1,'A solution with pH 3 is:','366ee918da9a257fbf5bc1b07489f50b11579391667beb46fca190348cb50d7f','Acids and Bases','easy','SCI10-CHE-001','recall',0,'A pH below 7 indicates an acidic solution.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(9,6,1,'Oxidation can be described as:','14bd91466491e5e157a4c0f01e6fe4989b0a3e5a4f5a54085edca672cc2fc5d9','Chemical Reactions','medium','SCI10-CHE-002','understanding',1,'Oxidation is the loss of electrons.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(10,6,1,'What is the main effect of a catalyst on a chemical reaction?','7b07b9ed22bc3ceef30341d6310d91e028b25eaf7dcb1c891aee63d1ce322c55','Chemical Reactions','medium','SCI10-CHE-003','understanding',1,'A catalyst provides a reaction pathway with lower activation energy.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(11,6,1,'A hydrocarbon contains only:','ed0dc2f1a57ee04e874be856fff9e45aa09076535f9cf56f42395f9b23b55a60','Organic Chemistry','easy','SCI10-CHE-004','recall',2,'Hydrocarbons are compounds made only of carbon and hydrogen.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(12,6,1,'Which functional group is present in alcohols?','94fb2491a5676a3e3c08ce1d15e5c65f0b3cfc3f40002390342ce5b056bbe85d','Organic Chemistry','easy','SCI10-CHE-005','recall',0,'Alcohols contain the hydroxyl functional group, -OH.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(13,6,1,'In plant cells, photosynthesis mainly occurs in the:','fe3430713eb81df228396ffc62d64850938b982785320f6f0a4dcfcae320e3a4','Photosynthesis','easy','SCI10-BIO-001','recall',1,'Chloroplasts contain chlorophyll and are the main site of photosynthesis.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(14,6,1,'Mitosis usually produces:','29ad49df44f74ee00b41a446eec0848073bba15fd75dae8fe49a836753a17ca6','Cell Division','medium','SCI10-BIO-002','understanding',1,'Mitosis produces two daughter cells that are genetically similar to the parent cell.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(15,6,1,'Which DNA base pair is correct?','602da87b7e680447f035d2b6eee4d497fc959cab1e533b32b74e6795eac23ada','Genetics','easy','SCI10-BIO-003','recall',1,'In DNA, adenine pairs with thymine and guanine pairs with cytosine.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(16,6,1,'What is the functional unit of the kidney?','1c9ab424f7fa38f94d42633dee81cf575834de2aa278f08f1c8866742dea9abf','Human Biology','easy','SCI10-BIO-004','recall',2,'The nephron is the basic structural and functional unit of the kidney.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(17,6,1,'Which chamber of the human heart pumps oxygenated blood to the body?','7a4ed9954442eaacc7adba43684e7147f9099c7c304a8d6f510768a6e202efce','Circulatory System','medium','SCI10-BIO-005','understanding',3,'The left ventricle pumps oxygenated blood into the aorta and around the body.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(18,6,1,'Which plant tissue mainly transports water and mineral salts from roots upward?','317222e4042eb9d79d3771c4f389c95e91e69afbf5eb4d08aed98fa28d608f4d','Plant Transport','easy','SCI10-BIO-006','recall',1,'Xylem transports water and dissolved minerals from roots to other parts of the plant.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(19,6,1,'The focal length of a thin lens is the distance between the optical centre and the:','4001046809cb049e2e0bb3761e016e385e5d403782c577bd149bc3354d5f2342','Light','medium','SCI10-PHY-008','understanding',1,'Focal length is measured from the optical centre of the lens to its principal focus.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(20,6,1,'A convex lens is generally a:','25db4c0f513467ea60ce25577d49007ba6e8de243288a8a41d327cc705a3e250','Light','easy','SCI10-PHY-009','recall',0,'A convex lens brings parallel light rays toward a focus.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(21,6,1,'Which equation relates wave speed, frequency, and wavelength?','421ff117fec7bf718db7b14511a527f8316495aa8d469fefb322a403a795c468','Waves','medium','SCI10-PHY-010','application',0,'Wave speed equals frequency multiplied by wavelength.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(22,6,1,'Why can sound not travel through a perfect vacuum?','97db385d035ae11bac0e2cc5becc60d8b7ef2e46b17e245765e21a3fa70d3008','Sound','medium','SCI10-PHY-011','understanding',0,'Sound is a mechanical wave and requires particles in a medium to transmit vibrations.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(23,6,1,'Which gas is an important greenhouse gas released by burning fossil fuels?','aa830587800b08a052221b02b206b18b9f21fdf1efebc57695f0e7f296fe2359','Environment','easy','SCI10-ENV-001','recall',0,'Burning fossil fuels releases carbon dioxide, which contributes to the greenhouse effect.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(24,6,1,'The ozone layer is important because it absorbs much of the Sun\'s:','f4d342a9537058c24eefd89a89971892613642db6d91726f13c1d62c6ef9c3d1','Environment','easy','SCI10-ENV-002','recall',1,'Stratospheric ozone absorbs much of the Sun\'s harmful ultraviolet radiation.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(25,6,1,'Which of the following is a renewable energy source?','665c48e12839de3b7213cbfc482c0e9926ecd3b4953f119f20c0c9de202f19be','Energy','easy','SCI10-ENV-003','recall',2,'Solar energy is naturally replenished and is therefore renewable.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(26,6,1,'Density is calculated by:','0ff314ea4a0f9200e6b539c70f7de1faeb08a81951686554802e084d956f9fa7','Matter','easy','SCI10-PHY-012','recall',0,'Density = mass / volume.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(27,6,1,'Pressure on a surface is calculated as:','6061251e3fa73e666f1bd35dfc9abfebc0775764e7af06f05a66942d7ddc8cd3','Pressure','easy','SCI10-PHY-013','recall',1,'Pressure is force per unit area.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(28,6,1,'According to Archimedes\' principle, the buoyant force on an immersed object equals the:','ae7b6f8061a53550940cd87700c76165c946d0fca4e700699fb3c9687af2bc96','Fluids','hard','SCI10-PHY-014','understanding',2,'Archimedes\' principle states that upthrust equals the weight of fluid displaced.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(29,6,1,'The atomic number of an element is equal to the number of:','db36ca5c41c54ae5529309846e4a336c035266f2da918178b4f0767283102a09','Atomic Structure','easy','SCI10-CHE-006','recall',1,'Atomic number is defined by the number of protons in the nucleus.','2026-09-30 06:07:30','2026-09-30 06:07:30'),(30,6,1,'An ionic bond is formed mainly by:','ce997d6501c51563be3631cdcc2fbb469262cc752580a03d960f2bd0d3b393b6','Chemical Bonding','medium','SCI10-CHE-007','understanding',1,'Ionic bonding results from electron transfer and electrostatic attraction between ions.','2026-09-30 06:07:30','2026-09-30 06:07:30');
/*!40000 ALTER TABLE `question_bank_questions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `quiz_answer_results`
--

DROP TABLE IF EXISTS `quiz_answer_results`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_answer_results` (
  `id` int NOT NULL AUTO_INCREMENT,
  `quiz_result_id` int NOT NULL,
  `question_index` int NOT NULL,
  `question_text` text NOT NULL,
  `topic` varchar(100) NOT NULL,
  `difficulty` varchar(20) NOT NULL,
  `curriculum_code` varchar(50) NOT NULL DEFAULT 'unspecified',
  `cognitive_level` varchar(30) NOT NULL DEFAULT 'unspecified',
  `selected_answer` text,
  `correct_answer` text NOT NULL,
  `is_correct` tinyint(1) NOT NULL DEFAULT '0',
  `is_skipped` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_quiz_result_question` (`quiz_result_id`,`question_index`),
  CONSTRAINT `fk_quiz_answer_result_attempt` FOREIGN KEY (`quiz_result_id`) REFERENCES `quiz_results` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `quiz_answer_results`
--

LOCK TABLES `quiz_answer_results` WRITE;
/*!40000 ALTER TABLE `quiz_answer_results` DISABLE KEYS */;
INSERT INTO `quiz_answer_results` VALUES (1,20,0,'What is force?','Science','unspecified','unspecified','unspecified','A push or pull','A push or pull',1,0,'2026-09-13 08:51:56'),(2,20,1,'What is the SI unit of force?','Science','unspecified','unspecified','unspecified',NULL,'Newton',0,1,'2026-09-13 08:51:56'),(3,21,0,'What is measurement','Measurement','medium','unspecified','unspecified','The process of assigning a number to a performance or an attribute of a person/object','The process of assigning a number to a performance or an attribute of a person/object',1,0,'2026-09-13 09:27:03'),(4,22,0,'What is force?','Science','unspecified','unspecified','unspecified','A push or pull','A push or pull',1,0,'2026-09-13 09:39:55'),(5,22,1,'What is the SI unit of force?','Science','unspecified','unspecified','unspecified','Newton','Newton',1,0,'2026-09-13 09:39:55'),(6,23,0,'What is measurement','Measurement','medium','unspecified','unspecified','The process of assigning a number to a performance or an attribute of a person/object','The process of assigning a number to a performance or an attribute of a person/object',1,0,'2026-09-13 09:40:08'),(7,24,0,'What is measurement','Measurement','medium','unspecified','unspecified','The process of assigning a number to a performance or an attribute of a person/object','The process of assigning a number to a performance or an attribute of a person/object',1,0,'2026-09-16 05:16:04'),(8,25,0,'What is force?','Science','unspecified','unspecified','unspecified','A type of energy','A push or pull',0,0,'2026-09-17 05:40:19'),(9,25,1,'What is the SI unit of force?','Science','unspecified','unspecified','unspecified','Newton','Newton',1,0,'2026-09-17 05:40:19'),(10,26,0,'What is force?','Science','unspecified','unspecified','unspecified','A push or pull','A push or pull',1,0,'2026-09-26 18:25:30'),(11,26,1,'What is the SI unit of force?','Science','unspecified','unspecified','unspecified','Newton','Newton',1,0,'2026-09-26 18:25:30'),(12,27,0,'SI unit of force','Force','easy','unspecified','unspecified','Newton','Watt',0,0,'2026-09-29 17:07:46'),(13,27,1,'Which gas is released when zinc reacts with dilute hydrochloric acid?','Gases','easy','unspecified','unspecified',NULL,'oxygen',0,1,'2026-09-29 17:07:46'),(14,27,2,'which part of a plant cell performs photosythesis','Plants','easy','unspecified','unspecified','Nucleus','Nucleus',1,0,'2026-09-29 17:07:46'),(15,27,3,'A car travels 120 meters in 10 seconds. What is its speed?','Speed','easy','unspecified','unspecified','12 m/s','10 m/s',0,0,'2026-09-29 17:07:46'),(16,27,4,'which blood cells carry oxygen in human body','Human body','easy','unspecified','unspecified','Platelets','WBC',0,0,'2026-09-29 17:07:46'),(17,28,0,'SI unit of force','Force','easy','unspecified','unspecified','Newton','Newton',1,0,'2026-09-29 20:15:48'),(18,28,1,'Which gas is released when zinc reacts with dilute hydrochloric acid?','Gases','easy','unspecified','unspecified','Nitrogen','Nitrogen',1,0,'2026-09-29 20:15:48'),(19,28,2,'which part of a plant cell performs photosythesis','Plants','easy','unspecified','unspecified','Mitochondria','Mitochondria',1,0,'2026-09-29 20:15:48'),(20,28,3,'A car travels 120 meters in 10 seconds. What is its speed?','Speed','easy','unspecified','unspecified','20 m/s','20 m/s',1,0,'2026-09-29 20:15:48'),(21,28,4,'which blood cells carry oxygen in human body','Human body','easy','unspecified','unspecified','WBC','RBC',0,0,'2026-09-29 20:15:48'),(22,29,0,'What is force?','Science','unspecified','unspecified','unspecified','A push or pull','A push or pull',1,0,'2026-09-29 20:16:07'),(23,29,1,'What is the SI unit of force?','Science','unspecified','unspecified','unspecified','Newton','Newton',1,0,'2026-09-29 20:16:07');
/*!40000 ALTER TABLE `quiz_answer_results` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `quiz_results`
--

DROP TABLE IF EXISTS `quiz_results`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_results` (
  `id` int NOT NULL AUTO_INCREMENT,
  `student_id` int DEFAULT NULL,
  `quiz_id` int DEFAULT NULL,
  `score` int DEFAULT NULL,
  `total_questions` int DEFAULT NULL,
  `quiz_session_id` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_quiz_session_student_attempt` (`quiz_session_id`,`student_id`),
  KEY `student_id` (`student_id`),
  KEY `quiz_id` (`quiz_id`),
  CONSTRAINT `fk_quiz_results_session` FOREIGN KEY (`quiz_session_id`) REFERENCES `quiz_sessions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `quiz_results_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`),
  CONSTRAINT `quiz_results_ibfk_2` FOREIGN KEY (`quiz_id`) REFERENCES `quizzes` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `quiz_results`
--

LOCK TABLES `quiz_results` WRITE;
/*!40000 ALTER TABLE `quiz_results` DISABLE KEYS */;
INSERT INTO `quiz_results` VALUES (1,1,1,NULL,NULL,NULL,'2026-09-29 20:23:04'),(2,1,1,0,2,NULL,'2026-09-29 20:23:04'),(3,1,1,0,2,NULL,'2026-09-29 20:23:04'),(4,1,1,0,2,NULL,'2026-09-29 20:23:04'),(5,1,1,0,2,NULL,'2026-09-29 20:23:04'),(6,1,1,0,2,NULL,'2026-09-29 20:23:04'),(7,1,1,0,2,NULL,'2026-09-29 20:23:04'),(8,1,1,0,2,NULL,'2026-09-29 20:23:04'),(9,1,1,0,2,NULL,'2026-09-29 20:23:04'),(10,1,1,0,2,NULL,'2026-09-29 20:23:04'),(11,1,1,2,2,NULL,'2026-09-29 20:23:04'),(12,1,1,1,2,NULL,'2026-09-29 20:23:04'),(13,1,1,2,2,NULL,'2026-09-29 20:23:04'),(14,1,1,0,2,NULL,'2026-09-29 20:23:04'),(15,1,1,2,2,NULL,'2026-09-29 20:23:04'),(16,1,1,2,2,NULL,'2026-09-29 20:23:04'),(17,1,1,2,2,NULL,'2026-09-29 20:23:04'),(18,1,1,2,2,NULL,'2026-09-29 20:23:04'),(19,1,1,2,2,NULL,'2026-09-29 20:23:04'),(20,1,1,1,2,NULL,'2026-09-29 20:23:04'),(21,1,2,1,1,NULL,'2026-09-29 20:23:04'),(22,1,1,2,2,NULL,'2026-09-29 20:23:04'),(23,1,2,1,1,NULL,'2026-09-29 20:23:04'),(24,1,2,1,1,1,'2026-09-29 20:23:04'),(25,3,1,1,2,NULL,'2026-09-29 20:23:04'),(26,1,1,2,2,NULL,'2026-09-29 20:23:04'),(27,1,3,1,5,NULL,'2026-09-29 20:23:04'),(28,1,3,4,5,NULL,'2026-09-29 20:23:04'),(29,1,1,2,2,NULL,'2026-09-29 20:23:04');
/*!40000 ALTER TABLE `quiz_results` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `quiz_sessions`
--

DROP TABLE IF EXISTS `quiz_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_sessions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `quiz_id` int NOT NULL,
  `class_id` int NOT NULL,
  `created_by` int NOT NULL,
  `access_code_hash` varchar(255) NOT NULL,
  `starts_at` datetime NOT NULL,
  `ends_at` datetime NOT NULL,
  `is_closed` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_quiz_sessions_class_time` (`class_id`,`starts_at`,`ends_at`),
  KEY `fk_quiz_sessions_quiz` (`quiz_id`),
  KEY `fk_quiz_sessions_teacher` (`created_by`),
  CONSTRAINT `fk_quiz_sessions_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_quiz_sessions_quiz` FOREIGN KEY (`quiz_id`) REFERENCES `quizzes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_quiz_sessions_teacher` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `quiz_sessions`
--

LOCK TABLES `quiz_sessions` WRITE;
/*!40000 ALTER TABLE `quiz_sessions` DISABLE KEYS */;
INSERT INTO `quiz_sessions` VALUES (1,2,1,6,'scrypt:32768:8:1$nxak4eLnwIMZe66h$d829e197128b332c6fe706823d7776b90cf843f578d9b8b5532a4557ab4ef93cdb041c0b7bd1702838c2c102f58bb40a640ea1c2f11adaa46dab5d625cc1bce8','2026-09-16 05:15:00','2026-09-16 05:45:00',0,'2026-09-16 05:15:22');
/*!40000 ALTER TABLE `quiz_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `quizzes`
--

DROP TABLE IF EXISTS `quizzes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quizzes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(200) DEFAULT NULL,
  `subject` varchar(100) DEFAULT NULL,
  `questions` text,
  `created_by` int DEFAULT NULL,
  `is_published` tinyint(1) NOT NULL DEFAULT '1',
  `requires_session` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_quizzes_created_by` (`created_by`),
  CONSTRAINT `fk_quizzes_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `quizzes`
--

LOCK TABLES `quizzes` WRITE;
/*!40000 ALTER TABLE `quizzes` DISABLE KEYS */;
INSERT INTO `quizzes` VALUES (1,'Science - Force','Science','[{\"question\":\"What is force?\",\"options\":[\"A push or pull\",\"A type of energy\",\"A form of matter\",\"A chemical reaction\"],\"answer\":\"A push or pull\"},{\"question\":\"What is the SI unit of force?\",\"options\":[\"Newton\",\"Joule\",\"Watt\",\"Pascal\"],\"answer\":\"Newton\"}]',NULL,1,0,'2026-08-13 10:19:50'),(2,'Force','Science','[{\"question\": \"What is measurement\", \"options\": [\"The process of assigning a number to a performance or an attribute of a person/object\", \"The artistic interpretation of objects\", \"The random guessing of values\", \"The collection of data without analysis\"], \"answer\": \"The process of assigning a number to a performance or an attribute of a person/object\", \"topic\": \"Measurement\", \"difficulty\": \"medium\", \"curriculum_code\": \"unspecified\", \"cognitive_level\": \"unspecified\"}]',6,1,1,'2026-09-13 09:25:25'),(3,'Force','Science','[{\"question\": \"SI unit of force\", \"options\": [\"Watt\", \"Joule\", \"Pascal\", \"Newton\"], \"answer\": \"Newton\", \"topic\": \"Force\", \"difficulty\": \"easy\", \"curriculum_code\": \"unspecified\", \"cognitive_level\": \"unspecified\"}, {\"question\": \"Which gas is released when zinc reacts with dilute hydrochloric acid?\", \"options\": [\"oxygen\", \"Nitrogen\", \"Hydrogen\", \"Carbon\"], \"answer\": \"Nitrogen\", \"topic\": \"Gases\", \"difficulty\": \"easy\", \"curriculum_code\": \"unspecified\", \"cognitive_level\": \"unspecified\"}, {\"question\": \"which part of a plant cell performs photosythesis\", \"options\": [\"Nucleus\", \"Mitochondria\", \"Choloroplast\", \"Ribosome\"], \"answer\": \"Mitochondria\", \"topic\": \"Plants\", \"difficulty\": \"easy\", \"curriculum_code\": \"unspecified\", \"cognitive_level\": \"unspecified\"}, {\"question\": \"A car travels 120 meters in 10 seconds. What is its speed?\", \"options\": [\"10 m/s\", \"12 m/s\", \"20 m/s\", \"120 m/s\"], \"answer\": \"20 m/s\", \"topic\": \"Speed\", \"difficulty\": \"easy\", \"curriculum_code\": \"unspecified\", \"cognitive_level\": \"unspecified\"}, {\"question\": \"which blood cells carry oxygen in human body\", \"options\": [\"WBC\", \"Platelets\", \"RBC\", \"Plasma\"], \"answer\": \"RBC\", \"topic\": \"Human body\", \"difficulty\": \"easy\", \"curriculum_code\": \"unspecified\", \"cognitive_level\": \"unspecified\"}]',6,1,0,'2026-09-29 17:05:19');
/*!40000 ALTER TABLE `quizzes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_class_enrollments`
--

DROP TABLE IF EXISTS `student_class_enrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_class_enrollments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `class_id` int NOT NULL,
  `academic_year` varchar(20) DEFAULT NULL,
  `started_at` datetime NOT NULL,
  `ended_at` datetime DEFAULT NULL,
  `transfer_note` varchar(255) DEFAULT NULL,
  `active_student_id` int GENERATED ALWAYS AS ((case when (`ended_at` is null) then `student_id` else NULL end)) VIRTUAL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_student_active_enrollment` (`active_student_id`),
  KEY `fk_enrollment_class` (`class_id`),
  KEY `idx_student_enrollment_status` (`student_id`,`ended_at`),
  CONSTRAINT `fk_enrollment_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_enrollment_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_class_enrollments`
--

LOCK TABLES `student_class_enrollments` WRITE;
/*!40000 ALTER TABLE `student_class_enrollments` DISABLE KEYS */;
INSERT INTO `student_class_enrollments` (`id`, `student_id`, `class_id`, `academic_year`, `started_at`, `ended_at`, `transfer_note`, `created_at`) VALUES (1,1,1,NULL,'2026-09-14 14:44:30',NULL,NULL,'2026-09-14 08:59:30'),(2,3,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(3,4,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(4,5,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(5,6,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(6,7,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(7,8,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(8,9,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(9,10,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(10,11,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35'),(11,12,1,NULL,'2026-09-17 11:21:35',NULL,NULL,'2026-09-17 05:36:35');
/*!40000 ALTER TABLE `student_class_enrollments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `students`
--

DROP TABLE IF EXISTS `students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `grade` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_students_user` (`user_id`),
  CONSTRAINT `students_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `students`
--

LOCK TABLES `students` WRITE;
/*!40000 ALTER TABLE `students` DISABLE KEYS */;
INSERT INTO `students` VALUES (1,2,'Mahendra Budha','10'),(3,12,'Demo Student 01','10'),(4,13,'Demo Student 02','10'),(5,14,'Demo Student 03','10'),(6,15,'Demo Student 04','10'),(7,16,'Demo Student 05','10'),(8,17,'Demo Student 06','10'),(9,18,'Demo Student 07','10'),(10,19,'Demo Student 08','10'),(11,20,'Demo Student 09','10'),(12,21,'Demo Student 10','10');
/*!40000 ALTER TABLE `students` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subjects`
--

DROP TABLE IF EXISTS `subjects`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subjects` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `code` varchar(30) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_subject_name` (`name`),
  UNIQUE KEY `uq_subject_code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subjects`
--

LOCK TABLES `subjects` WRITE;
/*!40000 ALTER TABLE `subjects` DISABLE KEYS */;
INSERT INTO `subjects` VALUES (1,'Science',NULL,'2026-09-25 09:21:03');
/*!40000 ALTER TABLE `subjects` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_class_subjects`
--

DROP TABLE IF EXISTS `teacher_class_subjects`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_class_subjects` (
  `id` int NOT NULL AUTO_INCREMENT,
  `teacher_user_id` int NOT NULL,
  `class_id` int NOT NULL,
  `subject_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_teacher_class_subject_id` (`teacher_user_id`,`class_id`,`subject_id`),
  KEY `fk_teacher_assignment_class` (`class_id`),
  KEY `fk_teacher_assignment_subject` (`subject_id`),
  CONSTRAINT `fk_teacher_assignment_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_teacher_assignment_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_teacher_assignment_user` FOREIGN KEY (`teacher_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_class_subjects`
--

LOCK TABLES `teacher_class_subjects` WRITE;
/*!40000 ALTER TABLE `teacher_class_subjects` DISABLE KEYS */;
INSERT INTO `teacher_class_subjects` VALUES (1,6,1,1,'2026-09-14 09:02:55');
/*!40000 ALTER TABLE `teacher_class_subjects` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_interventions`
--

DROP TABLE IF EXISTS `teacher_interventions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_interventions` (
  `id` int NOT NULL AUTO_INCREMENT,
  `teacher_user_id` int NOT NULL,
  `student_id` int NOT NULL,
  `subject` varchar(100) NOT NULL,
  `source_kind` varchar(30) NOT NULL DEFAULT 'manual',
  `focus_area` varchar(150) NOT NULL,
  `evidence` varchar(500) NOT NULL DEFAULT '',
  `action_plan` text NOT NULL,
  `success_criteria` varchar(500) NOT NULL DEFAULT '',
  `status` varchar(30) NOT NULL DEFAULT 'planned',
  `review_date` date DEFAULT NULL,
  `outcome_note` varchar(1000) NOT NULL DEFAULT '',
  `baseline_quiz_accuracy` decimal(6,2) DEFAULT NULL,
  `baseline_quiz_questions` int NOT NULL DEFAULT '0',
  `baseline_paper_average` decimal(6,2) DEFAULT NULL,
  `baseline_paper_assessments` int NOT NULL DEFAULT '0',
  `baseline_attendance_percent` decimal(6,2) DEFAULT NULL,
  `baseline_attendance_days` int NOT NULL DEFAULT '0',
  `baseline_captured_at` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_intervention_teacher_student` (`teacher_user_id`,`student_id`,`subject`,`status`),
  KEY `idx_intervention_student_status` (`student_id`,`status`),
  CONSTRAINT `fk_intervention_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_intervention_teacher` FOREIGN KEY (`teacher_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_intervention_source` CHECK ((`source_kind` in (_utf8mb4'topic',_utf8mb4'paper',_utf8mb4'attendance',_utf8mb4'manual'))),
  CONSTRAINT `chk_intervention_status` CHECK ((`status` in (_utf8mb4'planned',_utf8mb4'in_progress',_utf8mb4'completed',_utf8mb4'cancelled')))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_interventions`
--

LOCK TABLES `teacher_interventions` WRITE;
/*!40000 ALTER TABLE `teacher_interventions` DISABLE KEYS */;
INSERT INTO `teacher_interventions` VALUES (1,6,1,'Science','attendance','Follow up on missed school days','2 absences in 26 recorded days','Check in privately and offer a way to catch up on missed lessons. Attendance alone does not explain learning performance.','His class performace','planned','2026-10-04','',NULL,0,NULL,0,NULL,0,NULL,NULL,'2026-09-20 07:36:38','2026-09-20 07:36:38'),(2,6,3,'Science','attendance','Follow up on missed school days','4 absences in 26 recorded days','Check in privately and offer a way to catch up on missed lessons. Attendance alone does not explain learning performance.','','planned','2026-10-04','',50.00,2,76.71,1,84.62,26,'2026-09-20 07:50:27',NULL,'2026-09-20 07:50:27','2026-09-20 07:50:27');
/*!40000 ALTER TABLE `teacher_interventions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(100) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('student','teacher','admin') DEFAULT 'student',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `must_change_password` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `deactivated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_users_role_active` (`role`,`is_active`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'admin','admin@siksha.com','scrypt:32768:8:1$eqWOi7ftUtsH1FbU$afbef9623690a6310a7d9bff9a04e2d15fa2580358feca2a7f1b7cdcfd52b82f8e51005e0130fbc8e9738e4c89895803f31e62ae91015631fb19c10113a237ba','admin','2026-08-07 10:05:19',0,1,NULL),(2,'sanji','mahendrabudha521@gmail.com','scrypt:32768:8:1$5TFmYH50CPDbcYp3$d2a4a8cb2333a18a9927d334989ea6355057b5516148f65ed4a16c979340377d4e84fd6c33bcdc1ffe5d8ba94147343f54076fd2ca54571976560ed967e3cc9f','student','2026-08-13 09:52:02',0,1,NULL),(6,'Mohan','mohanbudha521@gmail.com','scrypt:32768:8:1$oji9szuQhByRf6CJ$febc820469eb0140996b30b69e54f7b3c88bbe3cfcf926e69e730cae860c309b9f522836317fd808ca99123b058bdc33890dfd367230d69f6647f73dfeb5b12a','teacher','2026-08-20 15:13:57',0,1,NULL),(12,'Demo Student 01','siksha.demo01@example.invalid','scrypt:32768:8:1$qPex2287e7Ivt0Kn$c36dbe5c3fbf061631d7dee75746b6142b5c86fb6eebecd27b40513739c02b39a6c91ea4436c0d287d6d6fa951337a4bc41c209947b2de4da9c9bae14e6d0833','student','2026-09-17 05:36:30',0,1,NULL),(13,'Demo Student 02','siksha.demo02@example.invalid','scrypt:32768:8:1$k6IxugGFaA0C6rDq$3f22990bec325b60528bff8487eac0e7e4a8c2b7b61230ccc8abd5c19760033389ab7dd2eec403cd931854d488c94435fb53c0f463a896d03fb11efbce6d3263','student','2026-09-17 05:36:31',0,1,NULL),(14,'Demo Student 03','siksha.demo03@example.invalid','scrypt:32768:8:1$Y0BnA3DTTmVzAEa4$655b0b1efb2e0afc4259cdcfa6e58047722b5d626b2d4c1712ee8d5b926326422b48ad105f81d6f1b6f4f17930d696db67a429d64b47790e0f56963699ecec60','student','2026-09-17 05:36:31',0,1,NULL),(15,'Demo Student 04','siksha.demo04@example.invalid','scrypt:32768:8:1$ydFKPAQy4cnRbvFI$2e59b49bf51fed27586b93ef429c2b20ef34891b4c95fd99e690bf99d909a55c22319c2cca3604bf5d15f9801c5cac0ab5540044bd8086e4f7622923b0292889','student','2026-09-17 05:36:32',0,1,NULL),(16,'Demo Student 05','siksha.demo05@example.invalid','scrypt:32768:8:1$Afx31jTXTTyxgEIM$18254ae871a8b739c2a096510526ae007cbf2e1851575d217c8ff10b1d2de1a4512b727e67f93ddf2800a299411786812616fc143f4ec9bbe32b9f70ef5700f4','student','2026-09-17 05:36:32',0,1,NULL),(17,'Demo Student 06','siksha.demo06@example.invalid','scrypt:32768:8:1$Z85xEz2KPsN7SjfL$e7bcc0eb4d0133c99b3d9c767992a1127afba82852669fbc21510e896e78f0c75e745c354770fd7c3a0e880cbe5c29c75a8863d0e13d183169ae42a00c278b89','student','2026-09-17 05:36:33',0,1,NULL),(18,'Demo Student 07','siksha.demo07@example.invalid','scrypt:32768:8:1$bRVfHhbCgkxI2Q5m$4c990f8682d0782a1faf70426d41e2e6ce1ee74beedd7bc013cdc3dab3f8e4ce24f9398f672840d08ac5e89af4c6eab0dc4bd70c830e2da1f36d756b9faadcbe','student','2026-09-17 05:36:33',0,1,NULL),(19,'Demo Student 08','siksha.demo08@example.invalid','scrypt:32768:8:1$Wg28bgW85Ys4ltmu$9dd6438cbf71a92ab2ace91d9e7ebf92b38d3ddf802c5206764d881a5ad876aef341f1d930b04c23e8564a18b58d18171163987aaa52ab5e23f9215d3d119f83','student','2026-09-17 05:36:34',0,1,NULL),(20,'Demo Student 09','siksha.demo09@example.invalid','scrypt:32768:8:1$dkBlPqmRYelkHivO$cb9e37cfbcc1d3bb91f7fc7389a27d643d3c9eed8679fd0b2d05902e81f1b881c94d6f28230c6fff8856ecc4a09b3c1b5a0614270784fdfe265a5817927240e3','student','2026-09-17 05:36:34',0,1,NULL),(21,'Demo Student 10','siksha.demo10@example.invalid','scrypt:32768:8:1$PYAICxRs8GQxp0Os$f2040bef6ffe66d0d3d40a25d5bbe79b168be7a44e0ca6b17260208e2b264fad843a801ebb77ac834c5532577ff125b0a1b0a3b8b84198a821969f9d3c954e17','student','2026-09-17 05:36:35',0,1,NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-09-30 21:03:20
