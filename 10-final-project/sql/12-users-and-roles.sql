-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 12-users-and-roles.sql
-- Purpose: Define roles, users and least-privilege permissions.
--
-- Roles:
--   rol_admin_tienda  - full privileges inside this database.
--   rol_usuario_tienda - operational access without schema or
--                         account administration privileges.
--
-- Users:
--   admin_tienda      - assigned rol_admin_tienda.
--   usuario_tienda    - assigned rol_usuario_tienda.
--
-- Security:
--   MySQL generates random passwords at execution time.
--   Passwords are not stored in this repository.
-- =====================================================

USE tienda_moda_omnicanal;

-- =====================================================
-- 1. CREATE ROLES
-- =====================================================

CREATE ROLE IF NOT EXISTS 'rol_admin_tienda'@'%';
CREATE ROLE IF NOT EXISTS 'rol_usuario_tienda'@'%';

-- =====================================================
-- 2. GRANT PRIVILEGES TO ROLES
-- =====================================================

-- Database administrator:
-- Full control over objects and data in this project database.
-- This does not grant global server administration privileges.
GRANT ALL PRIVILEGES
ON tienda_moda_omnicanal.*
TO 'rol_admin_tienda'@'%';

-- Standard application user:
-- Can read data and perform common operational inserts/updates.
-- Cannot delete records, alter the schema, or manage accounts.
GRANT SELECT, INSERT, UPDATE
ON tienda_moda_omnicanal.*
TO 'rol_usuario_tienda'@'%';

-- Allow the standard user to execute project stored routines.
GRANT EXECUTE
ON tienda_moda_omnicanal.*
TO 'rol_usuario_tienda'@'%';

-- =====================================================
-- 3. CREATE TWO USERS WITH GENERATED PASSWORDS
-- =====================================================

-- MySQL generates a random password for each newly created user.
-- Save the generated passwords securely when Workbench displays them.
-- Do not copy passwords into this script or commit them to GitHub.

CREATE USER IF NOT EXISTS 'admin_tienda'@'localhost'
    IDENTIFIED BY RANDOM PASSWORD;

CREATE USER IF NOT EXISTS 'usuario_tienda'@'localhost'
    IDENTIFIED BY RANDOM PASSWORD;

-- =====================================================
-- 4. ASSIGN ROLES TO USERS
-- =====================================================

GRANT 'rol_admin_tienda'@'%'
TO 'admin_tienda'@'localhost';

GRANT 'rol_usuario_tienda'@'%'
TO 'usuario_tienda'@'localhost';

-- Activate the assigned role automatically at login.
SET DEFAULT ROLE 'rol_admin_tienda'@'%'
TO 'admin_tienda'@'localhost';

SET DEFAULT ROLE 'rol_usuario_tienda'@'%'
TO 'usuario_tienda'@'localhost';

-- =====================================================
-- 5. VERIFICATION
-- =====================================================

-- List the project roles.
SELECT
    USER,
    HOST
FROM mysql.user
WHERE ACCOUNT_LOCKED = 'N'
  AND USER IN ('rol_admin_tienda', 'rol_usuario_tienda');

-- List the two project users.
SELECT
    USER,
    HOST,
    ACCOUNT_LOCKED,
    PASSWORD_EXPIRED
FROM mysql.user
WHERE USER IN ('admin_tienda', 'usuario_tienda');

-- Review role assignments (FROM_USER is the granted role).
SELECT
    FROM_USER AS role_name,
    FROM_HOST AS role_host,
    TO_USER AS assigned_user,
    TO_HOST AS assigned_user_host,
    WITH_ADMIN_OPTION
FROM mysql.role_edges
WHERE TO_USER IN ('admin_tienda', 'usuario_tienda');

-- Review the default role activated at login.
SELECT
    USER,
    HOST,
    DEFAULT_ROLE_USER,
    DEFAULT_ROLE_HOST
FROM mysql.default_roles
WHERE USER IN ('admin_tienda', 'usuario_tienda');

-- Review the privileges granted to each role.
SHOW GRANTS FOR 'rol_admin_tienda'@'%';
SHOW GRANTS FOR 'rol_usuario_tienda'@'%';

-- Review role assignments for each user.
SHOW GRANTS FOR 'admin_tienda'@'localhost';
SHOW GRANTS FOR 'usuario_tienda'@'localhost';

-- =====================================================
-- PERMISSION JUSTIFICATION
-- =====================================================
-- The administrator role needs full control over this project's
-- database to manage tables, views, routines and data.
--
-- The standard-user role follows the principle of least privilege:
-- it can consult data and perform operational inserts/updates, and
-- execute stored routines, but cannot delete data or change schema
-- objects and user accounts.
--
-- These are database-level roles, not server-wide administrator roles.
