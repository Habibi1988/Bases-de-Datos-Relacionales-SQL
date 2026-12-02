-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 03-add-constraints.sql
-- Purpose: Add CHECK constraints for domain and value rules.
--
-- Prerequisite: Run 01-create-database.sql and
-- 02-create-tables.sql before executing this script.
--
-- This script is designed to be re-runnable. MySQL 8.4 does
-- not support ADD CONSTRAINT IF NOT EXISTS for CHECK constraints,
-- so each constraint is added only when its name is not present
-- in the current database.
-- =====================================================

USE tienda_moda_omnicanal;


-- =====================================================
-- 1. PRODUCTOS
-- Base price must be positive.
-- VAT percentage must be between 0 and 100.
-- =====================================================

SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'PRODUCTOS'
      AND CONSTRAINT_NAME = 'chk_productos_precio_base'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE PRODUCTOS
     ADD CONSTRAINT chk_productos_precio_base
     CHECK (precio_base > 0)',
    'SELECT ''Constraint chk_productos_precio_base already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'PRODUCTOS'
      AND CONSTRAINT_NAME = 'chk_productos_porcentaje_iva'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE PRODUCTOS
     ADD CONSTRAINT chk_productos_porcentaje_iva
     CHECK (porcentaje_iva BETWEEN 0 AND 100)',
    'SELECT ''Constraint chk_productos_porcentaje_iva already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- =====================================================
-- 2. VARIANTES_PRODUCTO
-- An optional variant price, when supplied, must be positive.
-- NULL means that the product base price is used.
-- =====================================================

SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'VARIANTES_PRODUCTO'
      AND CONSTRAINT_NAME = 'chk_variantes_precio_variante'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE VARIANTES_PRODUCTO
     ADD CONSTRAINT chk_variantes_precio_variante
     CHECK (precio_variante IS NULL OR precio_variante > 0)',
    'SELECT ''Constraint chk_variantes_precio_variante already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- =====================================================
-- 3. INVENTARIO
-- Available stock and minimum stock cannot be negative.
-- =====================================================

SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'INVENTARIO'
      AND CONSTRAINT_NAME = 'chk_inventario_cantidad_disponible'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE INVENTARIO
     ADD CONSTRAINT chk_inventario_cantidad_disponible
     CHECK (cantidad_disponible >= 0)',
    'SELECT ''Constraint chk_inventario_cantidad_disponible already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'INVENTARIO'
      AND CONSTRAINT_NAME = 'chk_inventario_stock_minimo'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE INVENTARIO
     ADD CONSTRAINT chk_inventario_stock_minimo
     CHECK (stock_minimo >= 0)',
    'SELECT ''Constraint chk_inventario_stock_minimo already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- =====================================================
-- 4. VENTAS
-- The sales channel must be Online or Tienda.
-- =====================================================

SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'VENTAS'
      AND CONSTRAINT_NAME = 'chk_ventas_canal_venta'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE VENTAS
     ADD CONSTRAINT chk_ventas_canal_venta
     CHECK (canal_venta IN (''Online'', ''Tienda''))',
    'SELECT ''Constraint chk_ventas_canal_venta already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- =====================================================
-- 5. DETALLE_VENTA
-- Quantity must be positive.
-- Unit price cannot be negative.
-- VAT percentage must be between 0 and 100.
-- =====================================================

SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'DETALLE_VENTA'
      AND CONSTRAINT_NAME = 'chk_detalle_venta_cantidad'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE DETALLE_VENTA
     ADD CONSTRAINT chk_detalle_venta_cantidad
     CHECK (cantidad > 0)',
    'SELECT ''Constraint chk_detalle_venta_cantidad already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'DETALLE_VENTA'
      AND CONSTRAINT_NAME = 'chk_detalle_venta_precio_unitario'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE DETALLE_VENTA
     ADD CONSTRAINT chk_detalle_venta_precio_unitario
     CHECK (precio_unitario >= 0)',
    'SELECT ''Constraint chk_detalle_venta_precio_unitario already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'DETALLE_VENTA'
      AND CONSTRAINT_NAME = 'chk_detalle_venta_porcentaje_iva'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE DETALLE_VENTA
     ADD CONSTRAINT chk_detalle_venta_porcentaje_iva
     CHECK (porcentaje_iva BETWEEN 0 AND 100)',
    'SELECT ''Constraint chk_detalle_venta_porcentaje_iva already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- =====================================================
-- 6. PAGOS
-- Payment amount must be positive.
-- =====================================================

SET @constraint_exists = (
    SELECT COUNT(*)
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'PAGOS'
      AND CONSTRAINT_NAME = 'chk_pagos_importe'
);

SET @sql = IF(
    @constraint_exists = 0,
    'ALTER TABLE PAGOS
     ADD CONSTRAINT chk_pagos_importe
     CHECK (importe > 0)',
    'SELECT ''Constraint chk_pagos_importe already exists'' AS message'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- =====================================================
-- VERIFICATION
-- List all CHECK constraints in this database.
-- =====================================================

SELECT
    tc.TABLE_NAME AS tabla,
    cc.CONSTRAINT_NAME AS restriccion,
    cc.CHECK_CLAUSE AS condicion
FROM information_schema.CHECK_CONSTRAINTS AS cc
INNER JOIN information_schema.TABLE_CONSTRAINTS AS tc
    ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
   AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE cc.CONSTRAINT_SCHEMA = DATABASE()
  AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY tc.TABLE_NAME, cc.CONSTRAINT_NAME;


-- =====================================================
-- END OF ADDITIONAL CONSTRAINTS
-- Total CHECK constraints added by this script: 10
--
-- Note:
-- Cross-table business rules such as total and disjoint
-- product specialization cannot be enforced by CHECK
-- constraints. They require triggers or application logic.
-- =====================================================
