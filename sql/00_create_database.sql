-- =====================================================================
-- Smart Library Management System
-- 00_create_database.sql  -  creates an empty database
-- Run order: 00 -> 01 -> 02 -> 03 -> 04 -> 05   (06 and 07 are optional)
-- WARNING: drops any existing library_db.
-- =====================================================================
DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE library_db;
