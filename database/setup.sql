-- Run once as a MySQL administrator. Replace the password with your own local value.
CREATE DATABASE IF NOT EXISTS digital_library CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'library_app'@'localhost' IDENTIFIED BY 'choose-a-local-password';
GRANT ALL PRIVILEGES ON digital_library.* TO 'library_app'@'localhost';
FLUSH PRIVILEGES;
