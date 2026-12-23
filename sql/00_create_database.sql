-- =====================================================================
-- Movie Ratings & Recommendation Database
-- 00_create_database.sql  -  creates an empty database
-- Run order: 00 -> 01 -> 02 -> 03 -> 04 -> 05   (06 and 07 are optional)
-- WARNING: drops any existing movie_db.
-- =====================================================================
DROP DATABASE IF EXISTS movie_db;
CREATE DATABASE movie_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;
USE movie_db;
