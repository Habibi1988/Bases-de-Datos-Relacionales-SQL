-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 07-views.sql
-- Purpose: Create the three metadata views required by
--          the final project.
--
-- Views:
--   1. info_tablas
--   2. registros_tablas
--   3. estructura_bbdd
--
-- These views read metadata from INFORMATION_SCHEMA and
-- provide a central overview of the database.
-- =====================================================

USE tienda_moda_omnicanal;


-- =====================================================
-- VIEW 1. info_tablas
-- Displays the columns and structural metadata of every
-- table in the current database.
-- =====================================================

CREATE OR REPLACE VIEW info_tablas AS
SELECT
    TABLE_NAME AS `Tabla`,
    COLUMN_NAME AS `Campo`,
    DATA_TYPE AS `Tipo`,
    CHARACTER_MAXIMUM_LENGTH AS `Tamano`,
    COLUMN_KEY AS `Claves`,
    COLUMN_COMMENT AS `Comentarios del campo`,
    ORDINAL_POSITION AS posicion_columna,
    COLUMN_TYPE AS tipo_completo,
    IS_NULLABLE AS permite_null,
    COLUMN_DEFAULT AS valor_por_defecto,
    EXTRA AS atributos_adicionales
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE();


-- =====================================================
-- VIEW 2. registros_tablas
-- Displays the current number of records in each project
-- table. UNION ALL preserves one result row per table.
--
-- COUNT(*) is used instead of INFORMATION_SCHEMA.TABLES
-- TABLE_ROWS because InnoDB row counts can be estimates.
-- =====================================================

CREATE OR REPLACE VIEW registros_tablas AS
SELECT 'CATEGORIAS' AS nombre_tabla, COUNT(*) AS total_registros FROM CATEGORIAS
UNION ALL
SELECT 'SUBCATEGORIAS', COUNT(*) FROM SUBCATEGORIAS
UNION ALL
SELECT 'PRODUCTOS', COUNT(*) FROM PRODUCTOS
UNION ALL
SELECT 'ROPA', COUNT(*) FROM ROPA
UNION ALL
SELECT 'CALZADO', COUNT(*) FROM CALZADO
UNION ALL
SELECT 'COMPLEMENTOS', COUNT(*) FROM COMPLEMENTOS
UNION ALL
SELECT 'VARIANTES_PRODUCTO', COUNT(*) FROM VARIANTES_PRODUCTO
UNION ALL
SELECT 'PUBLICOS_OBJETIVO', COUNT(*) FROM PUBLICOS_OBJETIVO
UNION ALL
SELECT 'PRODUCTO_PUBLICO', COUNT(*) FROM PRODUCTO_PUBLICO
UNION ALL
SELECT 'SUCURSALES', COUNT(*) FROM SUCURSALES
UNION ALL
SELECT 'INVENTARIO', COUNT(*) FROM INVENTARIO
UNION ALL
SELECT 'CLIENTES', COUNT(*) FROM CLIENTES
UNION ALL
SELECT 'VENTAS', COUNT(*) FROM VENTAS
UNION ALL
SELECT 'DETALLE_VENTA', COUNT(*) FROM DETALLE_VENTA
UNION ALL
SELECT 'PAGOS', COUNT(*) FROM PAGOS;


-- =====================================================
-- VIEW 3. estructura_bbdd
-- Provides a unified inventory of database tables,
-- triggers and stored routines.
--
-- The three SELECT statements have the same columns so
-- they can be combined using UNION ALL.
-- =====================================================

CREATE OR REPLACE VIEW estructura_bbdd AS
SELECT
    'TABLA' AS tipo_objeto,
    TABLE_NAME AS nombre_objeto,
    TABLE_TYPE AS detalle,
    ENGINE AS caracteristica
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE()

UNION ALL

SELECT
    'TRIGGER' AS tipo_objeto,
    TRIGGER_NAME AS nombre_objeto,
    EVENT_MANIPULATION AS detalle,
    ACTION_TIMING AS caracteristica
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = DATABASE()

UNION ALL

SELECT
    ROUTINE_TYPE AS tipo_objeto,
    ROUTINE_NAME AS nombre_objeto,
    DATA_TYPE AS detalle,
    ROUTINE_SCHEMA AS caracteristica
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE();


-- =====================================================
-- VERIFICATION
-- Execute these statements after creating the views.
-- =====================================================

SELECT *
FROM info_tablas
ORDER BY `Tabla`, posicion_columna;

SELECT *
FROM registros_tablas
ORDER BY nombre_tabla;

SELECT *
FROM estructura_bbdd
ORDER BY tipo_objeto, nombre_objeto;


-- =====================================================
-- END OF SCRIPT 07
-- Next script: 08-functions.sql
-- =====================================================
