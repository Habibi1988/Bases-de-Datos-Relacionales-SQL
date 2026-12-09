-- Exercise 19: MySQL user management and least-privilege access
-- Database: jardineria
-- MySQL: 8.x
--
-- IMPORTANT:
-- Replace the password placeholders with strong, unique passwords.
-- Run this script using an administrative account with CREATE USER
-- and GRANT OPTION privileges (for example, your adm account).
-- This script does not drop existing users.

USE jardineria;

-- ------------------------------------------------------------
-- 1. Create the read-only user
-- ------------------------------------------------------------

CREATE USER IF NOT EXISTS 'lector_jardineria'@'localhost'
IDENTIFIED BY 'REPLACE_WITH_A_STRONG_PASSWORD';

GRANT SELECT ON `jardineria`.*
TO 'lector_jardineria'@'localhost';

-- ------------------------------------------------------------
-- 2. Create the sales-management user
-- ------------------------------------------------------------

CREATE USER IF NOT EXISTS 'gestor_ventas_jardineria'@'localhost'
IDENTIFIED BY 'REPLACE_WITH_A_DIFFERENT_STRONG_PASSWORD';

-- Read access to all tables in jardineria.
GRANT SELECT ON `jardineria`.*
TO 'gestor_ventas_jardineria'@'localhost';

-- Write access only to pedido and pago.
GRANT INSERT, UPDATE ON `jardineria`.`pedido`
TO 'gestor_ventas_jardineria'@'localhost';

GRANT INSERT, UPDATE ON `jardineria`.`pago`
TO 'gestor_ventas_jardineria'@'localhost';

-- ------------------------------------------------------------
-- 3. Verify assigned privileges
-- ------------------------------------------------------------

SHOW GRANTS FOR 'lector_jardineria'@'localhost';

SHOW GRANTS FOR 'gestor_ventas_jardineria'@'localhost';

-- Expected:
-- lector_jardineria:
--   USAGE ON *.*
--   SELECT ON jardineria.*
--
-- gestor_ventas_jardineria:
--   USAGE ON *.*
--   SELECT ON jardineria.*
--   INSERT, UPDATE ON jardineria.pedido
--   INSERT, UPDATE ON jardineria.pago
--
-- Neither user should have DELETE or administrative privileges.

-- ------------------------------------------------------------
-- 4. Permission tests
-- ------------------------------------------------------------
-- Connect separately as each user in MySQL Workbench.
-- The examples below use predicates that should match no rows,
-- so permitted UPDATE/DELETE tests do not alter existing records.

-- As lector_jardineria:
-- USE jardineria;
-- SELECT * FROM cliente LIMIT 5;
-- Expected: allowed.
--
-- UPDATE cliente
-- SET nombre_cliente = nombre_cliente
-- WHERE codigo_cliente = 1;
-- Expected: denied (ERROR 1142).

-- As gestor_ventas_jardineria:
-- USE jardineria;
-- SELECT * FROM cliente LIMIT 5;
-- Expected: allowed.
--
-- UPDATE pedido
-- SET comentarios = comentarios
-- WHERE pk_pedido = -1;
-- Expected: allowed; zero rows matched.
--
-- UPDATE pago
-- SET total = total
-- WHERE id_transaccion = 'NON_EXISTENT_TEST';
-- Expected: allowed; zero rows matched.
--
-- UPDATE cliente
-- SET nombre_cliente = nombre_cliente
-- WHERE codigo_cliente = 1;
-- Expected: denied (ERROR 1142).
--
-- DELETE FROM pedido
-- WHERE pk_pedido = -1;
-- Expected: denied (ERROR 1142).

-- ------------------------------------------------------------
-- 5. Optional cleanup (run only if you want to remove the users)
-- ------------------------------------------------------------
-- DROP USER IF EXISTS 'lector_jardineria'@'localhost';
-- DROP USER IF EXISTS 'gestor_ventas_jardineria'@'localhost';
