/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.19-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: task_mamagement_system
-- ------------------------------------------------------
-- Server version	10.11.19-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `department`
--

DROP TABLE IF EXISTS `department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `department` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `name_2` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `department`
--

LOCK TABLES `department` WRITE;
/*!40000 ALTER TABLE `department` DISABLE KEYS */;
INSERT INTO `department` VALUES
(1,'It','Information Technology Department','2026-11-22 01:29:31','2026-12-10 14:42:33'),
(2,'HR','Human Resources Department','2026-11-22 01:29:31','2026-11-22 01:29:31'),
(3,'Finance','Finance Department','2026-11-22 01:29:31','2026-11-22 01:29:31'),
(4,'Marketing','Marketing Department','2026-11-22 01:29:31','2026-11-22 01:29:31');
/*!40000 ALTER TABLE `department` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES
(1,'2026_11_22_180103_create_personal_access_tokens_table',1),
(2,'2026_12_04_180000_add_deleted_at_to_tasks_table',2),
(3,'2026_12_19_235000_create_task_archive_tables',3),
(4,'2026_12_20_000000_make_task_archive_identity_snapshots_nullable',4),
(5,'2026_12_23_000000_add_completed_at_to_tasks_table',5);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `task_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `type` varchar(50) NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `task_id` (`task_id`),
  CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `notifications_ibfk_2` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES
(13,3,9,'Task assigned','You have been assigned to ةت.','task_assigned',1,'2026-12-26 10:33:08'),
(14,11,9,'Task assigned','You have been assigned to ةت.','task_assigned',0,'2026-12-26 10:33:08'),
(15,11,9,'Task assigned','You have been assigned to ةت.','task_assigned',0,'2026-12-26 10:33:29'),
(16,3,7,'Task assigned','You have been assigned to Uuu.','task_assigned',1,'2026-12-26 10:34:32'),
(17,11,7,'Task assigned','You have been assigned to Uuu.','task_assigned',0,'2026-12-26 10:34:32'),
(18,14,7,'Task assigned','You have been assigned to Uuu.','task_assigned',0,'2026-12-26 10:34:32'),
(19,9,9,'Task status changed','Task status changed from pending to cancelled.','task_status_changed',1,'2026-12-26 13:04:38'),
(20,9,9,'Task status changed','Task status changed from cancelled to pending.','task_status_changed',1,'2026-12-26 13:05:09'),
(21,9,9,'Task status changed','Task status changed from pending to in_progress.','task_status_changed',1,'2026-12-26 13:05:20'),
(22,3,9,'Task status changed','Task status changed from in_progress to completed.','task_status_changed',1,'2026-12-26 13:07:08'),
(23,9,9,'Task status changed','Task status changed from in_progress to completed.','task_status_changed',1,'2026-12-26 13:07:08'),
(24,9,9,'Task status changed','Task status changed from completed to in_progress.','task_status_changed',1,'2026-12-29 13:42:18'),
(25,2,9,'Task status changed','Task status changed from completed to in_progress.','task_status_changed',1,'2026-12-29 13:42:18'),
(26,13,9,'Task status changed','Task status changed from completed to in_progress.','task_status_changed',0,'2026-12-29 13:42:18'),
(27,3,9,'New task comment','A new comment was added to ةت.','task_comment_added',0,'2026-12-30 10:40:35'),
(28,2,9,'New task comment','A new comment was added to ةت.','task_comment_added',0,'2026-12-30 10:40:35'),
(29,13,9,'New task comment','A new comment was added to ةت.','task_comment_added',0,'2026-12-30 10:40:35');
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) unsigned NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
INSERT INTO `personal_access_tokens` VALUES
(1,'App\\Models\\User',9,'flutter-app','5dd093476a28f2715aa92f0cbfbb3444ff2bc1f5a2365bb19a9543a0b3494ee8','[\"*\"]',NULL,NULL,'2026-11-23 10:04:29','2026-11-23 10:04:29'),
(2,'App\\Models\\User',9,'flutter-app','d6bd71188c4c09f819fa560ed54bc4f69015db817bb3e5b436036230bb5e2407','[\"*\"]','2026-11-23 10:07:39',NULL,'2026-11-23 10:07:38','2026-11-23 10:07:39'),
(3,'App\\Models\\User',9,'flutter-app','f35462d0a37517cabcb79c5b5b6ec5048a5c7cebdf378538f13380ca417c94b6','[\"*\"]','2026-11-23 11:03:59',NULL,'2026-11-23 11:03:35','2026-11-23 11:03:59'),
(4,'App\\Models\\User',11,'flutter-app','1dcfb82ea550e1bf2151cc80abc2e7bcfaddc1661bb0459a9a172f98e1b47d80','[\"*\"]','2026-11-23 11:39:30',NULL,'2026-11-23 11:08:46','2026-11-23 11:39:30'),
(5,'App\\Models\\User',9,'flutter-app','fa698ef522d1d06757ca869f04556c8f28876a3ed8939ea2bb62346478ce9e1a','[\"*\"]','2026-12-09 15:00:39',NULL,'2026-12-09 11:03:39','2026-12-09 15:00:39'),
(6,'App\\Models\\User',9,'flutter-app','68544dd3ea6849a89804db61775d03859b226b608019aa6d8adfca1c03282f07','[\"*\"]','2026-12-09 16:15:19',NULL,'2026-12-09 15:56:03','2026-12-09 16:15:19'),
(7,'App\\Models\\User',9,'flutter-app','cd0c829db1dc4a87ec22cadf3e0104e64d53cd0d4ac83851e97798e32c6d3889','[\"*\"]','2026-12-09 16:38:24',NULL,'2026-12-09 16:21:18','2026-12-09 16:38:24'),
(8,'App\\Models\\User',9,'flutter-app','af8a0733aa14f6f4b5f9e642adbc1f29e04e77a0cb797bd2e45a8309cf5c6738','[\"*\"]','2026-12-17 12:57:16',NULL,'2026-12-10 14:07:21','2026-12-17 12:57:16'),
(10,'App\\Models\\User',14,'flutter-app','9a72c728dfebc8821dc43d59741fc976559557ed6344f71bc7cd50442cc50ee7','[\"*\"]','2026-12-17 10:30:24',NULL,'2026-12-17 10:29:43','2026-12-17 10:30:24'),
(12,'App\\Models\\User',9,'flutter-app','842467c23e4e3218085c4c43ab86380fa81b98aff8be44ea744f68a86da0af75','[\"*\"]','2026-12-22 17:06:53',NULL,'2026-12-19 14:25:14','2026-12-22 17:06:53'),
(25,'App\\Models\\User',9,'flutter-app','a249038c1ac3d09f4b393ffbcf64d4c2848bbd461dc26efc69a02349b2046923','[\"*\"]','2026-12-28 09:58:00',NULL,'2026-12-28 09:57:11','2026-12-28 09:58:00'),
(30,'App\\Models\\User',9,'flutter-app','cfdfe98eb688ad1c914c8e76907046d0346018aae676fdfd2fdbcb4913bc61b1','[\"*\"]','2026-12-30 17:43:00',NULL,'2026-12-30 12:28:41','2026-12-30 17:43:00');
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  CONSTRAINT `chk_role_name` CHECK (`name` in ('admin','department_manager','employee'))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES
(1,'admin','developer','2026-11-22 01:10:06','2026-11-22 01:10:06'),
(2,'employee','موظف','2026-11-22 01:10:36','2026-11-22 01:11:42'),
(3,'department_manager','مدير قسم','2026-11-22 01:11:42','2026-11-22 01:11:42');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_archive_assignments`
--

DROP TABLE IF EXISTS `task_archive_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_archive_assignments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `task_archive_id` bigint(20) unsigned NOT NULL,
  `source_assignment_id` int(11) NOT NULL,
  `source_task_id` int(11) NOT NULL,
  `source_user_id` int(11) NOT NULL,
  `assignee_name` varchar(255) DEFAULT NULL,
  `assignee_email` varchar(255) DEFAULT NULL,
  `assignee_role` varchar(255) DEFAULT NULL,
  `is_responsible` tinyint(1) NOT NULL,
  `assigned_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `task_archive_assignments_source_unique` (`task_archive_id`,`source_assignment_id`),
  CONSTRAINT `task_archive_assignments_task_archive_id_foreign` FOREIGN KEY (`task_archive_id`) REFERENCES `task_archives` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_archive_assignments`
--

LOCK TABLES `task_archive_assignments` WRITE;
/*!40000 ALTER TABLE `task_archive_assignments` DISABLE KEYS */;
INSERT INTO `task_archive_assignments` VALUES
(1,1,4,3,3,'ali','ali@gemail.com','employee',1,'2026-12-10 17:08:48'),
(2,2,1,2,2,'HUSSEIN','hussein@gmail.com','department_manager',0,'2026-11-23 14:39:30'),
(3,2,2,2,9,'hussein','husseinali@gmail.com','admin',0,'2026-11-23 14:39:30'),
(4,2,3,2,3,'ali','ali@gemail.com','employee',1,'2026-12-10 17:07:51'),
(5,3,5,4,14,'Hussein','hussein2027@gmail.com','employee',1,'2026-12-17 13:28:42');
/*!40000 ALTER TABLE `task_archive_assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_archive_attachments`
--

DROP TABLE IF EXISTS `task_archive_attachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_archive_attachments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `task_archive_id` bigint(20) unsigned NOT NULL,
  `source_attachment_id` int(11) NOT NULL,
  `source_task_id` int(11) NOT NULL,
  `source_user_id` int(11) NOT NULL,
  `uploader_name` varchar(255) DEFAULT NULL,
  `uploader_email` varchar(255) DEFAULT NULL,
  `uploader_role` varchar(255) DEFAULT NULL,
  `file_path` varchar(500) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_type` varchar(100) DEFAULT NULL,
  `file_size` bigint(20) unsigned DEFAULT NULL,
  `attachment_created_at` timestamp NULL DEFAULT NULL,
  `cleanup_status` varchar(20) NOT NULL DEFAULT 'pending',
  `cleanup_attempts` int(10) unsigned NOT NULL DEFAULT 0,
  `cleanup_attempted_at` timestamp NULL DEFAULT NULL,
  `cleanup_completed_at` timestamp NULL DEFAULT NULL,
  `last_cleanup_error` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `task_archive_attachments_source_unique` (`task_archive_id`,`source_attachment_id`),
  CONSTRAINT `task_archive_attachments_task_archive_id_foreign` FOREIGN KEY (`task_archive_id`) REFERENCES `task_archives` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_archive_attachments`
--

LOCK TABLES `task_archive_attachments` WRITE;
/*!40000 ALTER TABLE `task_archive_attachments` DISABLE KEYS */;
INSERT INTO `task_archive_attachments` VALUES
(1,1,9,3,9,'hussein','husseinali@gmail.com','admin','task-attachments/3/5a5ad2ff-4ab3-4ce8-ba9d-7ea28e926dfc.jpg','IMG-20261215-WA0013.jpg','image/jpeg',26839,'2026-12-17 07:15:46','pending',0,NULL,NULL,NULL),
(2,1,10,3,9,'hussein','husseinali@gmail.com','admin','task-attachments/3/7444166d-2462-45c2-9420-1ab70707aaab.docx','ardouin.docx','application/vnd.openxmlformats-officedocument.wordprocessingml.document',1365917,'2026-12-17 07:16:11','pending',0,NULL,NULL,NULL),
(3,2,1,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/e87f5481-42f8-4d76-975b-057771868b90.jpg','20261210212556.jpg','image/jpeg',310002,'2026-12-10 15:38:58','pending',0,NULL,NULL,NULL),
(4,2,2,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/909967b0-e3d1-47b9-981f-c2a2b12c16ab.jpg','IMG-20261210-WA0014.jpg','image/jpeg',46565,'2026-12-10 15:39:04','pending',0,NULL,NULL,NULL),
(5,2,3,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/dc4c5217-728e-4a67-a840-a70bdfe8041c.jpg','IMG-20261209-WA0019.jpg','image/jpeg',205618,'2026-12-10 15:39:26','pending',0,NULL,NULL,NULL),
(6,2,4,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/f2a53e7e-3573-4229-a875-454b60bf6d1e.jpg','20261210212556.jpg','image/jpeg',310002,'2026-12-10 15:42:44','pending',0,NULL,NULL,NULL),
(7,2,5,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/3f2ab31a-7ddf-4ad1-a054-e5fe9658e8b8.jpg','20261210212556.jpg','image/jpeg',310002,'2026-12-10 15:42:53','pending',0,NULL,NULL,NULL),
(8,2,6,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/0e2a5639-17b9-4f8f-9791-37755d580cae.jpg','IMG-20261210-WA0022.jpg','image/jpeg',539963,'2026-12-10 15:50:54','pending',0,NULL,NULL,NULL),
(9,2,7,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/372b7a23-6c06-48d6-8694-4076621b731f.jpg','20261210215110.jpg','image/jpeg',422892,'2026-12-10 15:51:25','pending',0,NULL,NULL,NULL),
(10,2,8,2,9,'hussein','husseinali@gmail.com','admin','task-attachments/2/6055facd-4f00-4379-9fed-9206b6fe827d.jpg','IMG-20261207-WA0240.jpg','image/jpeg',664934,'2026-12-10 15:56:30','pending',0,NULL,NULL,NULL),
(11,3,11,4,14,'Hussein','hussein2027@gmail.com','employee','task-attachments/4/1e2090de-380b-410a-98ab-a05c1150b911.webp','IMG_20261216_191756_748.webp','image/webp',487272,'2026-12-17 10:30:13','pending',0,NULL,NULL,NULL);
/*!40000 ALTER TABLE `task_archive_attachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_archive_comments`
--

DROP TABLE IF EXISTS `task_archive_comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_archive_comments` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `task_archive_id` bigint(20) unsigned NOT NULL,
  `source_comment_id` int(11) NOT NULL,
  `source_task_id` int(11) NOT NULL,
  `source_user_id` int(11) NOT NULL,
  `author_name` varchar(255) DEFAULT NULL,
  `author_email` varchar(255) DEFAULT NULL,
  `author_role` varchar(255) DEFAULT NULL,
  `comment` text NOT NULL,
  `comment_created_at` timestamp NULL DEFAULT NULL,
  `comment_updated_at` timestamp NULL DEFAULT NULL,
  `comment_deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `task_archive_comments_source_unique` (`task_archive_id`,`source_comment_id`),
  CONSTRAINT `task_archive_comments_task_archive_id_foreign` FOREIGN KEY (`task_archive_id`) REFERENCES `task_archives` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_archive_comments`
--

LOCK TABLES `task_archive_comments` WRITE;
/*!40000 ALTER TABLE `task_archive_comments` DISABLE KEYS */;
INSERT INTO `task_archive_comments` VALUES
(1,2,1,2,9,'hussein','husseinali@gmail.com','admin','Hii','2026-12-10 15:25:03','2026-12-10 15:25:03',NULL),
(2,5,2,8,9,'hussein','husseinali@gmail.com','admin','اىت','2026-12-26 10:31:22','2026-12-26 10:31:22',NULL);
/*!40000 ALTER TABLE `task_archive_comments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_archive_history`
--

DROP TABLE IF EXISTS `task_archive_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_archive_history` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `task_archive_id` bigint(20) unsigned NOT NULL,
  `source_history_id` int(11) NOT NULL,
  `source_task_id` int(11) NOT NULL,
  `sequence` int(10) unsigned NOT NULL,
  `source_user_id` int(11) NOT NULL,
  `actor_name` varchar(255) DEFAULT NULL,
  `actor_email` varchar(255) DEFAULT NULL,
  `actor_role` varchar(255) DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `old_value` text DEFAULT NULL,
  `new_value` text DEFAULT NULL,
  `event_created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `task_archive_history_source_unique` (`task_archive_id`,`source_history_id`),
  UNIQUE KEY `task_archive_history_sequence_unique` (`task_archive_id`,`sequence`),
  CONSTRAINT `task_archive_history_task_archive_id_foreign` FOREIGN KEY (`task_archive_id`) REFERENCES `task_archives` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_archive_history`
--

LOCK TABLES `task_archive_history` WRITE;
/*!40000 ALTER TABLE `task_archive_history` DISABLE KEYS */;
INSERT INTO `task_archive_history` VALUES
(1,1,5,3,1,9,'hussein','husseinali@gmail.com','admin','task_created',NULL,'{\"title\":\"Hyu\",\"status\":null,\"priority\":\"medium\",\"department_id\":2}','2026-12-10 14:08:32'),
(2,1,6,3,2,9,'hussein','husseinali@gmail.com','admin','employee_assigned',NULL,'{\"user_id\":3,\"name\":\"ali\",\"email\":\"ali@gemail.com\"}','2026-12-10 14:08:48'),
(3,1,7,3,3,9,'hussein','husseinali@gmail.com','admin','responsible_changed',NULL,'3','2026-12-10 14:08:48'),
(4,2,1,2,1,9,'hussein','husseinali@gmail.com','admin','employee_assigned',NULL,'{\"user_id\":3,\"name\":\"ali\",\"email\":\"ali@gemail.com\"}','2026-12-10 14:07:51'),
(5,2,2,2,2,9,'hussein','husseinali@gmail.com','admin','responsible_changed','2','3','2026-12-10 14:07:51'),
(6,2,3,2,3,9,'hussein','husseinali@gmail.com','admin','status_changed','pending','in_progress','2026-12-10 14:08:00'),
(7,2,4,2,4,9,'hussein','husseinali@gmail.com','admin','status_changed','in_progress','cancelled','2026-12-10 14:08:03'),
(8,2,11,2,5,9,'hussein','husseinali@gmail.com','admin','task_restored','2026-12-22 16:28:26','restored','2026-12-22 14:41:28'),
(9,3,8,4,1,9,'hussein','husseinali@gmail.com','admin','task_created',NULL,'{\"title\":\"Test App\",\"status\":null,\"priority\":\"medium\",\"department_id\":1}','2026-12-17 10:21:45'),
(10,3,9,4,2,15,'Ahmad','Ahmad2027@gmail.com','department_manager','employee_assigned',NULL,'{\"user_id\":14,\"name\":\"Hussein\",\"email\":\"hussein2027@gmail.com\"}','2026-12-17 10:28:42'),
(11,3,10,4,3,15,'Ahmad','Ahmad2027@gmail.com','department_manager','responsible_changed',NULL,'14','2026-12-17 10:28:42'),
(12,3,12,4,4,9,'hussein','husseinali@gmail.com','admin','task_restored','2026-12-22 17:43:37','restored','2026-12-22 14:44:13'),
(13,4,13,5,1,9,'hussein','husseinali@gmail.com','admin','task_created',NULL,'{\"title\":\"J j\",\"status\":null,\"priority\":\"medium\",\"department_id\":3}','2026-12-22 17:06:29'),
(14,5,16,8,1,9,'hussein','husseinali@gmail.com','admin','created',NULL,'Nj','2026-12-26 09:16:28'),
(15,5,17,8,2,9,'hussein','husseinali@gmail.com','admin','deleted',NULL,'Nj','2026-12-26 10:31:31');
/*!40000 ALTER TABLE `task_archive_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_archives`
--

DROP TABLE IF EXISTS `task_archives`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_archives` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `source_task_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `status` varchar(20) NOT NULL,
  `priority` varchar(20) NOT NULL,
  `due_date` datetime DEFAULT NULL,
  `source_created_by` int(11) NOT NULL,
  `creator_name` varchar(255) DEFAULT NULL,
  `creator_email` varchar(255) DEFAULT NULL,
  `creator_role` varchar(255) DEFAULT NULL,
  `source_department_id` int(11) NOT NULL,
  `department_name` varchar(255) DEFAULT NULL,
  `task_created_at` timestamp NULL DEFAULT NULL,
  `task_updated_at` timestamp NULL DEFAULT NULL,
  `task_deleted_at` timestamp NULL DEFAULT NULL,
  `archiver_user_id` int(11) NOT NULL,
  `archiver_name` varchar(255) DEFAULT NULL,
  `archiver_email` varchar(255) DEFAULT NULL,
  `archiver_role` varchar(255) DEFAULT NULL,
  `archived_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `task_archives_source_task_id_unique` (`source_task_id`),
  KEY `task_archives_department_archived_index` (`source_department_id`,`archived_at`,`id`),
  KEY `task_archives_archived_index` (`archived_at`,`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_archives`
--

LOCK TABLES `task_archives` WRITE;
/*!40000 ALTER TABLE `task_archives` DISABLE KEYS */;
INSERT INTO `task_archives` VALUES
(1,3,'Hyu','Hhhj','pending','medium','2026-12-10 00:00:00',9,'hussein','husseinali@gmail.com','admin',2,'HR','2026-12-10 14:08:32','2026-12-22 13:55:14','2026-12-22 13:55:14',9,'hussein','husseinali@gmail.com','admin','2026-12-22 14:41:33'),
(2,2,'Prepare Marketing Campaign','Prepare a marketing campaign with the assigned team.','cancelled','high',NULL,11,'Project Admin','admin2@test.com','admin',4,'Marketing','2026-11-23 11:23:31','2026-12-22 14:41:51','2026-12-22 14:41:51',9,'hussein','husseinali@gmail.com','admin','2026-12-22 14:42:18'),
(3,4,'Test App','Hh','pending','medium','2026-12-18 00:00:00',9,'hussein','husseinali@gmail.com','admin',1,'It','2026-12-17 10:21:45','2026-12-22 15:21:47','2026-12-22 15:21:47',9,'hussein','husseinali@gmail.com','admin','2026-12-22 15:21:57'),
(4,5,'J j','Jvkv','pending','medium','2026-12-22 00:00:00',9,'hussein','husseinali@gmail.com','admin',3,'Finance','2026-12-22 17:06:29','2026-12-22 17:06:34','2026-12-22 17:06:34',9,'hussein','husseinali@gmail.com','admin','2026-12-22 17:06:45'),
(5,8,'Nj','Gu','pending','medium','2026-12-26 00:00:00',9,'hussein','husseinali@gmail.com','admin',2,'HR','2026-12-26 09:16:28','2026-12-26 10:31:31','2026-12-26 10:31:31',9,'hussein','husseinali@gmail.com','admin','2026-12-26 10:31:40');
/*!40000 ALTER TABLE `task_archives` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_assignments`
--

DROP TABLE IF EXISTS `task_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_assignments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `task_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `is_responsible` tinyint(1) NOT NULL DEFAULT 0,
  `assigned_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `task_id` (`task_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `task_assignments_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`),
  CONSTRAINT `task_assignments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_assignments`
--

LOCK TABLES `task_assignments` WRITE;
/*!40000 ALTER TABLE `task_assignments` DISABLE KEYS */;
INSERT INTO `task_assignments` VALUES
(6,9,3,1,'2026-12-26 13:33:08'),
(9,7,3,0,'2026-12-26 13:34:32'),
(10,7,11,1,'2026-12-26 13:34:32'),
(11,7,14,0,'2026-12-26 13:34:32');
/*!40000 ALTER TABLE `task_assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_attachments`
--

DROP TABLE IF EXISTS `task_attachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_attachments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `task_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_path` varchar(500) NOT NULL,
  `file_type` varchar(100) DEFAULT NULL,
  `file_size` bigint(20) unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `task_id` (`task_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `task_attachments_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`),
  CONSTRAINT `task_attachments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_attachments`
--

LOCK TABLES `task_attachments` WRITE;
/*!40000 ALTER TABLE `task_attachments` DISABLE KEYS */;
INSERT INTO `task_attachments` VALUES
(12,9,9,'Screenshot_٢٠٢٦١٢٢٦-١٧١١٠٩.jpg','task-attachments/9/b0a13138-11be-4dfa-ae0e-1c39b3841972.jpg','image/jpeg',367859,'2026-12-26 11:16:51'),
(13,9,9,'Screenshot_٢٠٢٦١٢٢٦-١٧١١٠٩.jpg','task-attachments/9/934c99d8-2afe-4db6-a181-397da5f74f90.jpg','image/jpeg',367859,'2026-12-26 11:17:17'),
(14,9,9,'Suggested problems in Chapter Two.pdf','task-attachments/9/9b6a1e61-28a0-4df5-aa8d-1cb7ac791754.pdf','application/pdf',2498520,'2026-12-26 11:18:06'),
(15,6,9,'IMG-20261219-WA0028.jpg','task-attachments/6/65d3037f-e4d1-4904-a16f-4271fcaaede2.jpg','image/jpeg',95981,'2026-12-26 12:57:34'),
(16,9,3,'IMG-20261226-WA0077.jpg','task-attachments/9/5f47430b-abe8-4695-8477-210c77f96d75.jpg','image/jpeg',586815,'2026-12-26 14:07:58');
/*!40000 ALTER TABLE `task_attachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_comments`
--

DROP TABLE IF EXISTS `task_comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_comments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `task_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `comment` text NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `task_id` (`task_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `task_comments_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`),
  CONSTRAINT `task_comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_comments`
--

LOCK TABLES `task_comments` WRITE;
/*!40000 ALTER TABLE `task_comments` DISABLE KEYS */;
INSERT INTO `task_comments` VALUES
(3,9,9,'Cjj','2026-12-30 10:40:35','2026-12-30 10:40:40','2026-12-30 10:40:40');
/*!40000 ALTER TABLE `task_comments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `task_history`
--

DROP TABLE IF EXISTS `task_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `task_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `task_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `action` varchar(100) NOT NULL,
  `old_value` text DEFAULT NULL,
  `new_value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `task_id` (`task_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `task_history_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`),
  CONSTRAINT `task_history_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `task_history`
--

LOCK TABLES `task_history` WRITE;
/*!40000 ALTER TABLE `task_history` DISABLE KEYS */;
INSERT INTO `task_history` VALUES
(14,6,9,'created',NULL,'Jjvj','2026-12-26 08:11:26'),
(15,7,9,'created',NULL,'Uuu','2026-12-26 08:55:23'),
(18,9,9,'created',NULL,'ةت','2026-12-26 10:32:54'),
(19,9,9,'employee_assigned',NULL,'{\"user_id\":3,\"name\":\"ali\",\"email\":\"ali@gemail.com\"}','2026-12-26 10:33:08'),
(20,9,9,'employee_assigned',NULL,'{\"user_id\":11,\"name\":\"Project Admin\",\"email\":\"admin2@test.com\"}','2026-12-26 10:33:08'),
(21,9,9,'responsible_changed',NULL,'3','2026-12-26 10:33:08'),
(22,9,9,'employee_removed','{\"user_id\":11,\"name\":\"Project Admin\",\"email\":\"admin2@test.com\",\"is_responsible\":false}',NULL,'2026-12-26 10:33:23'),
(23,9,9,'employee_assigned',NULL,'{\"user_id\":11,\"name\":\"Project Admin\",\"email\":\"admin2@test.com\"}','2026-12-26 10:33:29'),
(24,9,9,'employee_removed','{\"user_id\":11,\"name\":\"Project Admin\",\"email\":\"admin2@test.com\",\"is_responsible\":false}',NULL,'2026-12-26 10:34:04'),
(25,7,9,'employee_assigned',NULL,'{\"user_id\":3,\"name\":\"ali\",\"email\":\"ali@gemail.com\"}','2026-12-26 10:34:32'),
(26,7,9,'employee_assigned',NULL,'{\"user_id\":11,\"name\":\"Project Admin\",\"email\":\"admin2@test.com\"}','2026-12-26 10:34:32'),
(27,7,9,'employee_assigned',NULL,'{\"user_id\":14,\"name\":\"Hussein\",\"email\":\"hussein2027@gmail.com\"}','2026-12-26 10:34:32'),
(28,7,9,'responsible_changed',NULL,'11','2026-12-26 10:34:32'),
(29,9,3,'status_changed','pending','cancelled','2026-12-26 13:04:38'),
(30,9,3,'status_changed','cancelled','pending','2026-12-26 13:05:09'),
(31,9,3,'status_changed','pending','in_progress','2026-12-26 13:05:20'),
(32,9,2,'status_changed','in_progress','completed','2026-12-26 13:07:08'),
(33,7,2,'deleted',NULL,'Uuu','2026-12-26 13:12:15'),
(34,9,3,'status_changed','completed','in_progress','2026-12-29 13:42:18'),
(35,9,9,'commented',NULL,'Cjj','2026-12-30 10:40:35');
/*!40000 ALTER TABLE `task_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tasks`
--

DROP TABLE IF EXISTS `tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tasks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'pending',
  `priority` varchar(20) NOT NULL DEFAULT 'medium',
  `due_date` datetime DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `created_by` int(11) NOT NULL,
  `department_id` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `created_by` (`created_by`),
  KEY `department_id` (`department_id`),
  CONSTRAINT `tasks_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `tasks_ibfk_2` FOREIGN KEY (`department_id`) REFERENCES `department` (`id`),
  CONSTRAINT `CONSTRAINT_1` CHECK (`status` in ('pending','in_progress','on_hold','completed','cancelled')),
  CONSTRAINT `CONSTRAINT_2` CHECK (`priority` in ('low','medium','high','urgent'))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tasks`
--

LOCK TABLES `tasks` WRITE;
/*!40000 ALTER TABLE `tasks` DISABLE KEYS */;
INSERT INTO `tasks` VALUES
(6,'Jjvj','Nvjv','pending','medium','2026-12-26 00:00:00',NULL,9,2,'2026-12-26 08:11:26','2026-12-26 08:11:26',NULL),
(7,'Uuu','Vg','pending','medium','2026-12-27 00:00:00',NULL,9,2,'2026-12-26 08:55:23','2026-12-26 13:12:15','2026-12-26 13:12:15'),
(9,'ةت','لاغ','in_progress','medium',NULL,NULL,9,2,'2026-12-26 10:32:54','2026-12-29 13:42:18',NULL);
/*!40000 ALTER TABLE `tasks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `role_id` int(11) NOT NULL,
  `department_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  KEY `role_id` (`role_id`),
  KEY `department_id` (`department_id`),
  CONSTRAINT `users_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`),
  CONSTRAINT `users_ibfk_2` FOREIGN KEY (`department_id`) REFERENCES `department` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'System Admin','admin@test.com','$2y$12$Tir5vMI9iHV9yp5sRPaSGuqLKSNQ0tTP/UMc225PQUKNJ9Y7D9xd.','inactive',1,NULL,'2026-11-22 01:44:23','2026-12-26 05:47:51'),
(2,'HUSSEIN','hussein@gmail.com','$2y$12$17lAB6cNsPpeYuY/ctXLZ.pMS953rb2sBwk5pc243XWELKrPF0AOa','active',3,2,'2026-11-22 01:45:25','2026-12-26 08:28:08'),
(3,'ali','ali@gemail.com','$2y$12$/gJXplTB3o574BvO.xKbJelTsFyRtQcnPTOtUXstQugtN0J1JyOPO','active',2,2,'2026-11-22 01:48:11','2026-12-26 08:31:21'),
(9,'hussein','husseinali@gmail.com','$2y$12$9GIvpgMxv7JJZX3An9wZzuzAqcO2MULn4pIU9CjIV6Da8gFU6Jnum','active',1,NULL,'2026-11-23 12:53:50','2026-12-09 14:05:26'),
(10,'','','','inactive',3,NULL,'2026-11-23 12:53:50','2026-12-17 10:26:14'),
(11,'Project Admin','admin2@test.com','$2y$12$/SitQJgAL4qhgmkzL8iiLO3fdUs1WA8YSx1OWVDpDkUDBXhbqjhUC','active',2,2,'2026-11-23 11:07:45','2026-12-26 08:31:43'),
(13,'hussein','alii@gmail.com','123456','active',3,2,'2026-12-09 14:01:31','2026-12-09 14:01:31'),
(14,'Hussein','hussein2027@gmail.com','$2y$12$nzMSK/anILuSYOXPOhM6ue79dfjr2v/eG/8wfNl4A5dLaPx6/qGYO','active',2,1,'2026-12-17 10:20:33','2026-12-17 10:20:33'),
(15,'Ahmad','Ahmad2027@gmail.com','$2y$12$JfkHMylPkccF846x2ZnGbe631jHAbxAhYuQRBpYguYSSdQCrOYmEy','active',3,1,'2026-12-17 10:22:43','2026-12-17 10:27:25');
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

-- Dump completed on 2026-12-30 23:47:32
