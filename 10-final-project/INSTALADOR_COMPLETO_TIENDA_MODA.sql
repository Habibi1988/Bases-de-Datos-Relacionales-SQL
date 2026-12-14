-- =====================================================================
-- INSTALADOR COMPLETO: SISTEMA DE GESTION DE UNA TIENDA DE MODA OMNICANAL
-- Repositorio fuente: Habibi1988/Bases-de-Datos-Relacionales-SQL
-- Carpeta fuente: 10-final-project/sql/
-- Contiene los 14 scripts originales, concatenados en orden (01 a 14).
-- Motor previsto: MySQL Community Server 8.4.13
--
-- IMPORTANTE:
-- 1) Ejecutar en MySQL Workbench con un usuario con privilegios suficientes.
-- 2) Este instalador crea y carga la base tienda_moda_omnicanal.
-- 3) Incluye consultas de demostracion y diagnostico de solo lectura.
-- 4) El script 11 requiere event_scheduler habilitado para el evento diario.
-- 5) El script 12 crea usuarios/roles; puede requerir privilegios CREATE USER
--    y GRANT. Revisar las credenciales que define ese script antes de usarlo.
-- 6) Ejecutar en una base de datos de demostracion limpia. No usar sobre una
--    base de datos productiva que contenga informacion que se deba conservar.
-- 7) La concatenacion conserva el contenido de los scripts originales.
-- =====================================================================


-- #####################################################################
-- INICIO DEL SCRIPT 01: 01-create-database.sql
-- #####################################################################


-- Project: Omnichannel Fashion Retail Database
-- MySQL Server: 8.4.13 LTS

CREATE DATABASE IF NOT EXISTS tienda_moda_omnicanal
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tienda_moda_omnicanal;


-- FIN DEL SCRIPT 01: 01-create-database.sql



-- #####################################################################
-- INICIO DEL SCRIPT 02: 02-create-tables.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 02-create-tables.sql
-- Purpose: Create the 15 tables from the approved relational model.
--
-- Tables are created in dependency order.
-- Primary keys, UNIQUE constraints and foreign keys are defined here.
-- CHECK constraints and additional business rules will be added in
-- 03-add-constraints.sql.
--
-- Safe to re-run: CREATE TABLE IF NOT EXISTS avoids errors when a table
-- already exists. It does NOT modify the structure of existing tables.
-- =====================================================

USE tienda_moda_omnicanal;


-- =====================================================
-- 1. CATEGORIAS
-- Stores the main product categories.
-- =====================================================

CREATE TABLE IF NOT EXISTS CATEGORIAS (
    pk_categoria INT NOT NULL AUTO_INCREMENT,
    nombre_categoria VARCHAR(80) NOT NULL,
    descripcion VARCHAR(255),

    CONSTRAINT pk_categorias
        PRIMARY KEY (pk_categoria),

    CONSTRAINT uq_categorias_nombre
        UNIQUE (nombre_categoria)
) ENGINE = InnoDB;


-- =====================================================
-- 2. SUBCATEGORIAS
-- Each subcategory belongs to one category.
-- A category can contain multiple subcategories.
-- =====================================================

CREATE TABLE IF NOT EXISTS SUBCATEGORIAS (
    pk_subcategoria INT NOT NULL AUTO_INCREMENT,
    nombre_subcategoria VARCHAR(80) NOT NULL,
    descripcion VARCHAR(255),
    fk_categoria INT NOT NULL,

    CONSTRAINT pk_subcategorias
        PRIMARY KEY (pk_subcategoria),

    CONSTRAINT uq_subcategoria_categoria
        UNIQUE (fk_categoria, nombre_subcategoria),

    CONSTRAINT fk_subcategorias_categorias
        FOREIGN KEY (fk_categoria)
        REFERENCES CATEGORIAS (pk_categoria)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 3. PRODUCTOS
-- Stores the general information shared by all products.
-- Each product belongs to one subcategory.
-- =====================================================

CREATE TABLE IF NOT EXISTS PRODUCTOS (
    pk_producto INT NOT NULL AUTO_INCREMENT,
    nombre_producto VARCHAR(120) NOT NULL,
    descripcion VARCHAR(255),
    precio_base DECIMAL(10,2) NOT NULL,
    porcentaje_iva DECIMAL(5,2) NOT NULL,
    estado_producto VARCHAR(20) NOT NULL,
    fk_subcategoria INT NOT NULL,

    CONSTRAINT pk_productos
        PRIMARY KEY (pk_producto),

    CONSTRAINT fk_productos_subcategorias
        FOREIGN KEY (fk_subcategoria)
        REFERENCES SUBCATEGORIAS (pk_subcategoria)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 4. ROPA
-- Stores characteristics specific to clothing products.
-- pk_producto is both the primary key and a foreign key.
-- =====================================================

CREATE TABLE IF NOT EXISTS ROPA (
    pk_producto INT NOT NULL,
    material VARCHAR(80),
    tipo_prenda VARCHAR(80),

    CONSTRAINT pk_ropa
        PRIMARY KEY (pk_producto),

    CONSTRAINT fk_ropa_productos
        FOREIGN KEY (pk_producto)
        REFERENCES PRODUCTOS (pk_producto)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 5. CALZADO
-- Stores characteristics specific to footwear products.
-- pk_producto is both the primary key and a foreign key.
-- =====================================================

CREATE TABLE IF NOT EXISTS CALZADO (
    pk_producto INT NOT NULL,
    material VARCHAR(80),
    tipo_calzado VARCHAR(80),

    CONSTRAINT pk_calzado
        PRIMARY KEY (pk_producto),

    CONSTRAINT fk_calzado_productos
        FOREIGN KEY (pk_producto)
        REFERENCES PRODUCTOS (pk_producto)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 6. COMPLEMENTOS
-- Stores characteristics specific to accessory products.
-- pk_producto is both the primary key and a foreign key.
-- =====================================================

CREATE TABLE IF NOT EXISTS COMPLEMENTOS (
    pk_producto INT NOT NULL,
    material VARCHAR(80),
    tipo_complemento VARCHAR(80),

    CONSTRAINT pk_complementos
        PRIMARY KEY (pk_producto),

    CONSTRAINT fk_complementos_productos
        FOREIGN KEY (pk_producto)
        REFERENCES PRODUCTOS (pk_producto)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 7. VARIANTES_PRODUCTO
-- Each variant belongs to one product and has a unique SKU.
-- precio_variante can override the product's base price.
-- =====================================================

CREATE TABLE IF NOT EXISTS VARIANTES_PRODUCTO (
    pk_variante INT NOT NULL AUTO_INCREMENT,
    sku VARCHAR(50) NOT NULL,
    color VARCHAR(50),
    talla VARCHAR(20),
    precio_variante DECIMAL(10,2),
    estado_variante VARCHAR(20) NOT NULL,
    fk_producto INT NOT NULL,

    CONSTRAINT pk_variantes_producto
        PRIMARY KEY (pk_variante),

    CONSTRAINT uq_variantes_sku
        UNIQUE (sku),

    CONSTRAINT fk_variantes_productos
        FOREIGN KEY (fk_producto)
        REFERENCES PRODUCTOS (pk_producto)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 8. PUBLICOS_OBJETIVO
-- Reference table for the intended audience of products.
-- Examples: Hombre, Mujer, Unisex and Infantil.
-- =====================================================

CREATE TABLE IF NOT EXISTS PUBLICOS_OBJETIVO (
    pk_publico INT NOT NULL AUTO_INCREMENT,
    nombre_publico VARCHAR(30) NOT NULL,

    CONSTRAINT pk_publicos_objetivo
        PRIMARY KEY (pk_publico),

    CONSTRAINT uq_publicos_nombre
        UNIQUE (nombre_publico)
) ENGINE = InnoDB;


-- =====================================================
-- 9. PRODUCTO_PUBLICO
-- Bridge table implementing the many-to-many relationship
-- between products and target audiences.
-- =====================================================

CREATE TABLE IF NOT EXISTS PRODUCTO_PUBLICO (
    fk_producto INT NOT NULL,
    fk_publico INT NOT NULL,

    CONSTRAINT pk_producto_publico
        PRIMARY KEY (fk_producto, fk_publico),

    CONSTRAINT fk_producto_publico_productos
        FOREIGN KEY (fk_producto)
        REFERENCES PRODUCTOS (pk_producto)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_producto_publico_publicos
        FOREIGN KEY (fk_publico)
        REFERENCES PUBLICOS_OBJETIVO (pk_publico)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 10. SUCURSALES
-- Stores the physical stores in the retail network.
-- =====================================================

CREATE TABLE IF NOT EXISTS SUCURSALES (
    pk_sucursal INT NOT NULL AUTO_INCREMENT,
    nombre_sucursal VARCHAR(100) NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    ciudad VARCHAR(80) NOT NULL,
    telefono VARCHAR(20),

    CONSTRAINT pk_sucursales
        PRIMARY KEY (pk_sucursal)
) ENGINE = InnoDB;


-- =====================================================
-- 11. INVENTARIO
-- Stores stock levels for each product variant and store.
-- A variant can have one inventory record per store.
-- =====================================================

CREATE TABLE IF NOT EXISTS INVENTARIO (
    pk_inventario INT NOT NULL AUTO_INCREMENT,
    fk_variante INT NOT NULL,
    fk_sucursal INT NOT NULL,
    cantidad_disponible INT NOT NULL,
    stock_minimo INT NOT NULL,

    CONSTRAINT pk_inventario
        PRIMARY KEY (pk_inventario),

    CONSTRAINT uq_inventario_variante_sucursal
        UNIQUE (fk_variante, fk_sucursal),

    CONSTRAINT fk_inventario_variantes
        FOREIGN KEY (fk_variante)
        REFERENCES VARIANTES_PRODUCTO (pk_variante)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_inventario_sucursales
        FOREIGN KEY (fk_sucursal)
        REFERENCES SUCURSALES (pk_sucursal)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 12. CLIENTES
-- Stores customer information.
-- A customer email is optional but must be unique when supplied.
-- =====================================================

CREATE TABLE IF NOT EXISTS CLIENTES (
    pk_cliente INT NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(80) NOT NULL,
    apellidos VARCHAR(120) NOT NULL,
    correo_electronico VARCHAR(150),
    telefono VARCHAR(20),
    fecha_registro DATE NOT NULL,

    CONSTRAINT pk_clientes
        PRIMARY KEY (pk_cliente),

    CONSTRAINT uq_clientes_correo
        UNIQUE (correo_electronico)
) ENGINE = InnoDB;


-- =====================================================
-- 13. VENTAS
-- Each sale belongs to one physical store.
-- fk_cliente is nullable to allow anonymous in-store sales.
-- =====================================================

CREATE TABLE IF NOT EXISTS VENTAS (
    pk_venta INT NOT NULL AUTO_INCREMENT,
    fecha_venta DATETIME NOT NULL,
    canal_venta VARCHAR(20) NOT NULL,
    estado_venta VARCHAR(30) NOT NULL,
    fk_cliente INT,
    fk_sucursal INT NOT NULL,

    CONSTRAINT pk_ventas
        PRIMARY KEY (pk_venta),

    CONSTRAINT fk_ventas_clientes
        FOREIGN KEY (fk_cliente)
        REFERENCES CLIENTES (pk_cliente)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_ventas_sucursales
        FOREIGN KEY (fk_sucursal)
        REFERENCES SUCURSALES (pk_sucursal)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 14. DETALLE_VENTA
-- Stores the product lines belonging to each sale.
-- Price and VAT are snapshots taken at the time of sale.
-- =====================================================

CREATE TABLE IF NOT EXISTS DETALLE_VENTA (
    pk_detalle INT NOT NULL AUTO_INCREMENT,
    fk_venta INT NOT NULL,
    fk_variante INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    porcentaje_iva DECIMAL(5,2) NOT NULL,

    CONSTRAINT pk_detalle_venta
        PRIMARY KEY (pk_detalle),

    CONSTRAINT fk_detalle_venta_ventas
        FOREIGN KEY (fk_venta)
        REFERENCES VENTAS (pk_venta)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_detalle_venta_variantes
        FOREIGN KEY (fk_variante)
        REFERENCES VARIANTES_PRODUCTO (pk_variante)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- 15. PAGOS
-- A sale can have at most one payment record.
-- A sale may temporarily have no payment record.
-- =====================================================

CREATE TABLE IF NOT EXISTS PAGOS (
    pk_pago INT NOT NULL AUTO_INCREMENT,
    fk_venta INT NOT NULL,
    metodo_pago VARCHAR(40) NOT NULL,
    fecha_pago DATETIME NOT NULL,
    importe DECIMAL(10,2) NOT NULL,
    estado_pago VARCHAR(30) NOT NULL,

    CONSTRAINT pk_pagos
        PRIMARY KEY (pk_pago),

    CONSTRAINT uq_pagos_venta
        UNIQUE (fk_venta),

    CONSTRAINT fk_pagos_ventas
        FOREIGN KEY (fk_venta)
        REFERENCES VENTAS (pk_venta)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE = InnoDB;


-- =====================================================
-- END OF TABLE CREATION
-- Total: 15 tables
--
-- Next script: 03-add-constraints.sql
-- It will add CHECK constraints and other business rules
-- that cannot be enforced by these table definitions alone.
-- =====================================================


-- FIN DEL SCRIPT 02: 02-create-tables.sql



-- #####################################################################
-- INICIO DEL SCRIPT 03: 03-add-constraints.sql
-- #####################################################################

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


-- FIN DEL SCRIPT 03: 03-add-constraints.sql



-- #####################################################################
-- INICIO DEL SCRIPT 04: 04-insert-reference-data.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 04-insert-reference-data.sql
-- Purpose: Insert controlled lookup/reference data.
--
-- Prerequisites:
--   01-create-database.sql
--   02-create-tables.sql
--   03-add-constraints.sql
--
-- Safe to re-run: each INSERT checks whether the natural-key
-- value already exists before inserting it.
-- =====================================================

USE tienda_moda_omnicanal;

START TRANSACTION;


-- =====================================================
-- 1. CATEGORIAS
-- Main product categories.
-- =====================================================

INSERT INTO CATEGORIAS (nombre_categoria, descripcion)
SELECT 'Ropa', 'Clothing products'
WHERE NOT EXISTS (
    SELECT 1
    FROM CATEGORIAS
    WHERE nombre_categoria = 'Ropa'
);

INSERT INTO CATEGORIAS (nombre_categoria, descripcion)
SELECT 'Calzado', 'Footwear products'
WHERE NOT EXISTS (
    SELECT 1
    FROM CATEGORIAS
    WHERE nombre_categoria = 'Calzado'
);

INSERT INTO CATEGORIAS (nombre_categoria, descripcion)
SELECT 'Complementos', 'Fashion accessories'
WHERE NOT EXISTS (
    SELECT 1
    FROM CATEGORIAS
    WHERE nombre_categoria = 'Complementos'
);


-- =====================================================
-- 2. SUBCATEGORIAS
-- Each subcategory is associated with its parent category.
-- The category ID is looked up by name, not hard-coded.
-- =====================================================

INSERT INTO SUBCATEGORIAS
    (nombre_subcategoria, descripcion, fk_categoria)
SELECT
    s.nombre_subcategoria,
    s.descripcion,
    c.pk_categoria
FROM (
    SELECT 'Camisetas' AS nombre_subcategoria,
           'T-shirts and tops' AS descripcion,
           'Ropa' AS nombre_categoria
    UNION ALL
    SELECT 'Pantalones', 'Trousers and jeans', 'Ropa'
    UNION ALL
    SELECT 'Chaquetas', 'Jackets and coats', 'Ropa'
    UNION ALL
    SELECT 'Zapatillas', 'Casual and sports shoes', 'Calzado'
    UNION ALL
    SELECT 'Botas', 'Boots', 'Calzado'
    UNION ALL
    SELECT 'Sandalias', 'Sandals', 'Calzado'
    UNION ALL
    SELECT 'Bolsos', 'Bags and handbags', 'Complementos'
    UNION ALL
    SELECT 'Cinturones', 'Belts', 'Complementos'
    UNION ALL
    SELECT 'Gorras', 'Caps and hats', 'Complementos'
) AS s
INNER JOIN CATEGORIAS AS c
    ON c.nombre_categoria = s.nombre_categoria
WHERE NOT EXISTS (
    SELECT 1
    FROM SUBCATEGORIAS AS existing
    WHERE existing.fk_categoria = c.pk_categoria
      AND existing.nombre_subcategoria = s.nombre_subcategoria
);


-- =====================================================
-- 3. PUBLICOS_OBJETIVO
-- Controlled list of product target audiences.
-- =====================================================

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Hombre'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Hombre'
);

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Mujer'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Mujer'
);

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Unisex'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Unisex'
);

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Infantil'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Infantil'
);


COMMIT;


-- =====================================================
-- VERIFICATION
-- Check the inserted reference records.
-- =====================================================

SELECT
    c.pk_categoria,
    c.nombre_categoria,
    s.pk_subcategoria,
    s.nombre_subcategoria
FROM CATEGORIAS AS c
LEFT JOIN SUBCATEGORIAS AS s
    ON s.fk_categoria = c.pk_categoria
ORDER BY c.pk_categoria, s.pk_subcategoria;

SELECT
    pk_publico,
    nombre_publico
FROM PUBLICOS_OBJETIVO
ORDER BY pk_publico;


-- =====================================================
-- END OF REFERENCE DATA
-- Expected records on an empty database:
--   CATEGORIAS:          3
--   SUBCATEGORIAS:       9
--   PUBLICOS_OBJETIVO:   4
-- Total reference records: 16
--
-- Next script: 05-insert-sample-data.sql
-- =====================================================


-- FIN DEL SCRIPT 04: 04-insert-reference-data.sql



-- #####################################################################
-- INICIO DEL SCRIPT 05: 05-insert-sample-data.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13
-- File: 05-insert-sample-data.sql
-- Purpose: Generate a realistic, relationally consistent
--          sample dataset for testing and SQL analysis.
--
-- Target volumes:
--   PRODUCTOS:             1,000
--   ROPA:                    400
--   CALZADO:                 350
--   COMPLEMENTOS:            250
--   VARIANTES_PRODUCTO:   10,000
--   PRODUCTO_PUBLICO:      2,000
--   SUCURSALES:               30
--   INVENTARIO:           10,000
--   CLIENTES:              5,000
--   VENTAS:               10,000
--   DETALLE_VENTA:        25,000
--   PAGOS:                 9,000
--
-- Reference data must already exist (Script 04).
-- Uses explicit, stable IDs and ON DUPLICATE KEY UPDATE,
-- making the sample-data inserts repeatable.
--
-- IMPORTANT:
--   Run this script after scripts 01-04.
--   The script creates and uses a temporary number table.
--   No real customer or payment information is used.
-- =====================================================

USE tienda_moda_omnicanal;

-- Raise the recursive CTE limit for generating 25,000 numbers.
SET SESSION cte_max_recursion_depth = 25000;

DROP TEMPORARY TABLE IF EXISTS tmp_numeros;

CREATE TEMPORARY TABLE tmp_numeros (
    n INT NOT NULL PRIMARY KEY
) ENGINE = MEMORY;

INSERT INTO tmp_numeros (n)
WITH RECURSIVE secuencia (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1
    FROM secuencia
    WHERE n < 25000
)
SELECT n
FROM secuencia;

START TRANSACTION;


-- =====================================================
-- 1. PRODUCTOS (1,000 records)
-- Product IDs 1-400: clothing
-- Product IDs 401-750: footwear
-- Product IDs 751-1000: accessories
-- =====================================================

INSERT INTO PRODUCTOS (
    pk_producto,
    nombre_producto,
    descripcion,
    precio_base,
    porcentaje_iva,
    estado_producto,
    fk_subcategoria
)
SELECT
    n.n,
    CONCAT(
        CASE
            WHEN n.n <= 400 THEN
                ELT(1 + MOD(n.n - 1, 3),
                    'Camiseta urbana', 'Pantalon casual', 'Chaqueta ligera')
            WHEN n.n <= 750 THEN
                ELT(1 + MOD(n.n - 401, 3),
                    'Zapatilla urbana', 'Bota clasica', 'Sandalia comfort')
            ELSE
                ELT(1 + MOD(n.n - 751, 3),
                    'Bolso diario', 'Cinturon esencial', 'Gorra deportiva')
        END,
        ' ',
        LPAD(n.n, 4, '0')
    ),
    CONCAT('Fashion retail sample product number ', n.n),
    ROUND(12.90 + MOD(n.n * 137, 18000) / 100, 2),
    21.00,
    CASE WHEN MOD(n.n, 25) = 0 THEN 'Inactivo' ELSE 'Activo' END,
    sc.pk_subcategoria
FROM tmp_numeros AS n
INNER JOIN SUBCATEGORIAS AS sc
    ON sc.nombre_subcategoria =
        CASE
            WHEN n.n <= 400 THEN
                ELT(1 + MOD(n.n - 1, 3),
                    'Camisetas', 'Pantalones', 'Chaquetas')
            WHEN n.n <= 750 THEN
                ELT(1 + MOD(n.n - 401, 3),
                    'Zapatillas', 'Botas', 'Sandalias')
            ELSE
                ELT(1 + MOD(n.n - 751, 3),
                    'Bolsos', 'Cinturones', 'Gorras')
        END
INNER JOIN CATEGORIAS AS c
    ON c.pk_categoria = sc.fk_categoria
   AND c.nombre_categoria =
        CASE
            WHEN n.n <= 400 THEN 'Ropa'
            WHEN n.n <= 750 THEN 'Calzado'
            ELSE 'Complementos'
        END
WHERE n.n <= 1000
ON DUPLICATE KEY UPDATE
    nombre_producto = VALUES(nombre_producto),
    descripcion = VALUES(descripcion),
    precio_base = VALUES(precio_base),
    porcentaje_iva = VALUES(porcentaje_iva),
    estado_producto = VALUES(estado_producto),
    fk_subcategoria = VALUES(fk_subcategoria);


-- =====================================================
-- 2. PRODUCT SPECIALISATION TABLES
-- Total: 400 clothing + 350 footwear + 250 accessories.
-- Every subtype row references an existing product.
-- =====================================================

INSERT INTO ROPA (pk_producto, material, tipo_prenda)
SELECT
    n,
    ELT(1 + MOD(n, 5), 'Algodon', 'Lino', 'Denim', 'Lana', 'Poliester'),
    ELT(1 + MOD(n, 4), 'Camiseta', 'Pantalon', 'Chaqueta', 'Sudadera')
FROM tmp_numeros
WHERE n BETWEEN 1 AND 400
ON DUPLICATE KEY UPDATE
    material = VALUES(material),
    tipo_prenda = VALUES(tipo_prenda);

INSERT INTO CALZADO (pk_producto, material, tipo_calzado)
SELECT
    n,
    ELT(1 + MOD(n, 5), 'Cuero', 'Piel sintetica', 'Lona', 'Ante', 'Textil'),
    ELT(1 + MOD(n, 4), 'Zapatilla', 'Bota', 'Sandalia', 'Zapato')
FROM tmp_numeros
WHERE n BETWEEN 401 AND 750
ON DUPLICATE KEY UPDATE
    material = VALUES(material),
    tipo_calzado = VALUES(tipo_calzado);

INSERT INTO COMPLEMENTOS (pk_producto, material, tipo_complemento)
SELECT
    n,
    ELT(1 + MOD(n, 5), 'Cuero', 'Algodon', 'Poliester', 'Metal', 'Material reciclado'),
    ELT(1 + MOD(n, 4), 'Bolso', 'Cinturon', 'Gorra', 'Cartera')
FROM tmp_numeros
WHERE n BETWEEN 751 AND 1000
ON DUPLICATE KEY UPDATE
    material = VALUES(material),
    tipo_complemento = VALUES(tipo_complemento);


-- =====================================================
-- 3. VARIANTES_PRODUCTO (10,000 records)
-- Ten variants per product. SKU is deterministic and unique.
-- =====================================================

INSERT INTO VARIANTES_PRODUCTO (
    pk_variante,
    sku,
    color,
    talla,
    precio_variante,
    estado_variante,
    fk_producto
)
SELECT
    n.n,
    CONCAT('SKU-', LPAD(n.n, 6, '0')),
    ELT(1 + MOD(n.n - 1, 8),
        'Negro', 'Blanco', 'Azul', 'Gris',
        'Rojo', 'Verde', 'Beige', 'Marron'),
    CASE
        WHEN n.n <= 4000 THEN
            ELT(1 + MOD(n.n - 1, 6), 'XS', 'S', 'M', 'L', 'XL', 'XXL')
        WHEN n.n <= 7500 THEN
            CAST(36 + MOD(n.n - 1, 10) AS CHAR)
        ELSE NULL
    END,
    CASE
        WHEN MOD(n.n, 4) = 0
            THEN ROUND(p.precio_base * (1 + MOD(n.n, 8) / 100), 2)
        ELSE NULL
    END,
    CASE WHEN MOD(n.n, 40) = 0 THEN 'Inactiva' ELSE 'Activa' END,
    p.pk_producto
FROM tmp_numeros AS n
INNER JOIN PRODUCTOS AS p
    ON p.pk_producto = CEIL(n.n / 10)
WHERE n.n <= 10000
ON DUPLICATE KEY UPDATE
    sku = VALUES(sku),
    color = VALUES(color),
    talla = VALUES(talla),
    precio_variante = VALUES(precio_variante),
    estado_variante = VALUES(estado_variante),
    fk_producto = VALUES(fk_producto);


-- =====================================================
-- 4. PRODUCTO_PUBLICO (2,000 records)
-- Two target audiences per product.
-- =====================================================

INSERT INTO PRODUCTO_PUBLICO (fk_producto, fk_publico)
SELECT
    CEIL(n.n / 2),
    po.pk_publico
FROM tmp_numeros AS n
INNER JOIN PUBLICOS_OBJETIVO AS po
    ON po.nombre_publico =
        CASE MOD(n.n - 1, 4)
            WHEN 0 THEN 'Hombre'
            WHEN 1 THEN 'Mujer'
            WHEN 2 THEN 'Unisex'
            ELSE 'Infantil'
        END
WHERE n.n <= 2000
ON DUPLICATE KEY UPDATE
    fk_publico = VALUES(fk_publico);


-- =====================================================
-- 5. SUCURSALES (30 records)
-- Stores are distributed across several Spanish cities.
-- =====================================================

INSERT INTO SUCURSALES (
    pk_sucursal,
    nombre_sucursal,
    direccion,
    ciudad,
    telefono
)
SELECT
    n,
    CONCAT('Tienda ', LPAD(n, 2, '0'), ' - ',
        ELT(1 + MOD(n - 1, 10),
            'Centro', 'Norte', 'Sur', 'Este', 'Oeste',
            'Diagonal', 'Marina', 'Gran Via', 'Estacion', 'Mercado')),
    CONCAT('Carrer ', 10 + n, ', ', 1 + MOD(n * 7, 150)),
    ELT(1 + MOD(n - 1, 10),
        'Barcelona', 'Madrid', 'Valencia', 'Sevilla', 'Zaragoza',
        'Malaga', 'Bilbao', 'Alicante', 'Girona', 'Tarragona'),
    CONCAT('+34 6', LPAD(10000000 + n * 7919, 8, '0'))
FROM tmp_numeros
WHERE n <= 30
ON DUPLICATE KEY UPDATE
    nombre_sucursal = VALUES(nombre_sucursal),
    direccion = VALUES(direccion),
    ciudad = VALUES(ciudad),
    telefono = VALUES(telefono);


-- =====================================================
-- 6. INVENTARIO (10,000 records)
-- One inventory record per variant, assigned to a branch.
-- Each variant-store combination remains unique.
-- =====================================================

INSERT INTO INVENTARIO (
    pk_inventario,
    fk_variante,
    fk_sucursal,
    cantidad_disponible,
    stock_minimo
)
SELECT
    n,
    n,
    1 + MOD(n - 1, 30),
    MOD(n * 17, 120),
    5 + MOD(n, 16)
FROM tmp_numeros
WHERE n <= 10000
ON DUPLICATE KEY UPDATE
    fk_variante = VALUES(fk_variante),
    fk_sucursal = VALUES(fk_sucursal),
    cantidad_disponible = VALUES(cantidad_disponible),
    stock_minimo = VALUES(stock_minimo);


-- =====================================================
-- 7. CLIENTES (5,000 records)
-- Synthetic names and unique example.test email addresses.
-- =====================================================

INSERT INTO CLIENTES (
    pk_cliente,
    nombre,
    apellidos,
    correo_electronico,
    telefono,
    fecha_registro
)
SELECT
    n,
    ELT(1 + MOD(n - 1, 20),
        'Lucia', 'Maria', 'Carmen', 'Paula', 'Laura',
        'Sofia', 'Marta', 'Elena', 'Daniel', 'Pablo',
        'Hugo', 'Alejandro', 'David', 'Adrian', 'Javier',
        'Marcos', 'Sara', 'Claudia', 'Alba', 'Nuria'),
    CONCAT(
        ELT(1 + MOD(n * 3, 15),
            'Garcia', 'Martinez', 'Lopez', 'Sanchez', 'Perez',
            'Gomez', 'Martin', 'Jimenez', 'Ruiz', 'Hernandez',
            'Diaz', 'Moreno', 'Alvarez', 'Romero', 'Navarro'),
        ' ',
        ELT(1 + MOD(n * 7, 12),
            'Garcia', 'Martinez', 'Lopez', 'Sanchez', 'Perez',
            'Gomez', 'Martin', 'Jimenez', 'Ruiz', 'Hernandez',
            'Diaz', 'Moreno')
    ),
    CONCAT('cliente', LPAD(n, 5, '0'), '@example.test'),
    CONCAT('+34 6', LPAD(10000000 + n * 3571, 8, '0')),
    DATE_ADD('2022-01-01', INTERVAL MOD(n * 19, 1700) DAY)
FROM tmp_numeros
WHERE n <= 5000
ON DUPLICATE KEY UPDATE
    nombre = VALUES(nombre),
    apellidos = VALUES(apellidos),
    correo_electronico = VALUES(correo_electronico),
    telefono = VALUES(telefono),
    fecha_registro = VALUES(fecha_registro);


-- =====================================================
-- 8. VENTAS (10,000 records)
-- Includes both online and in-store sales.
-- Some in-store sales are anonymous (fk_cliente = NULL).
-- =====================================================

INSERT INTO VENTAS (
    pk_venta,
    fecha_venta,
    canal_venta,
    estado_venta,
    fk_cliente,
    fk_sucursal
)
SELECT
    n,
    DATE_ADD(
        '2024-01-01 09:00:00',
        INTERVAL MOD(n * 13, 1000) DAY
    ) + INTERVAL MOD(n * 37, 600) MINUTE,
    CASE WHEN MOD(n, 5) IN (0, 1) THEN 'Online' ELSE 'Tienda' END,
    CASE
        WHEN n <= 9000 THEN 'Completada'
        WHEN MOD(n, 2) = 0 THEN 'Pendiente'
        ELSE 'Cancelada'
    END,
    CASE WHEN MOD(n, 17) = 0 THEN NULL ELSE 1 + MOD(n * 23, 5000) END,
    1 + MOD(n * 11, 30)
FROM tmp_numeros
WHERE n <= 10000
ON DUPLICATE KEY UPDATE
    fecha_venta = VALUES(fecha_venta),
    canal_venta = VALUES(canal_venta),
    estado_venta = VALUES(estado_venta),
    fk_cliente = VALUES(fk_cliente),
    fk_sucursal = VALUES(fk_sucursal);


-- =====================================================
-- 9. DETALLE_VENTA (25,000 records)
-- Every sale receives two or three product lines.
-- Prices and VAT are snapshots at the time of sale.
-- =====================================================

INSERT INTO DETALLE_VENTA (
    pk_detalle,
    fk_venta,
    fk_variante,
    cantidad,
    precio_unitario,
    porcentaje_iva
)
SELECT
    n.n,
    1 + MOD(n.n - 1, 10000),
    1 + MOD(n.n * 37 - 1, 10000),
    1 + MOD(n.n, 4),
    COALESCE(v.precio_variante, p.precio_base),
    p.porcentaje_iva
FROM tmp_numeros AS n
INNER JOIN VARIANTES_PRODUCTO AS v
    ON v.pk_variante = 1 + MOD(n.n * 37 - 1, 10000)
INNER JOIN PRODUCTOS AS p
    ON p.pk_producto = v.fk_producto
WHERE n.n <= 25000
ON DUPLICATE KEY UPDATE
    fk_venta = VALUES(fk_venta),
    fk_variante = VALUES(fk_variante),
    cantidad = VALUES(cantidad),
    precio_unitario = VALUES(precio_unitario),
    porcentaje_iva = VALUES(porcentaje_iva);


-- =====================================================
-- 10. PAGOS (9,000 records)
-- The first 9,000 sales receive one payment record.
-- The remaining 1,000 sales have no payment record.
-- Payment amounts are calculated from sale detail lines.
-- =====================================================

INSERT INTO PAGOS (
    pk_pago,
    fk_venta,
    metodo_pago,
    fecha_pago,
    importe,
    estado_pago
)
SELECT
    v.pk_venta,
    v.pk_venta,
    ELT(1 + MOD(v.pk_venta - 1, 4),
        'Tarjeta', 'PayPal', 'Bizum', 'Efectivo'),
    DATE_ADD(v.fecha_venta, INTERVAL 1 HOUR),
    ROUND(SUM(
        dv.cantidad * dv.precio_unitario *
        (1 + dv.porcentaje_iva / 100)
    ), 2),
    'Pagado'
FROM VENTAS AS v
INNER JOIN DETALLE_VENTA AS dv
    ON dv.fk_venta = v.pk_venta
WHERE v.pk_venta <= 9000
GROUP BY v.pk_venta, v.fecha_venta
ON DUPLICATE KEY UPDATE
    metodo_pago = VALUES(metodo_pago),
    fecha_pago = VALUES(fecha_pago),
    importe = VALUES(importe),
    estado_pago = VALUES(estado_pago);


COMMIT;


-- =====================================================
-- VERIFICATION
-- The results should match the target counts when this
-- script is run against a clean database after Script 04.
-- =====================================================

SELECT 'PRODUCTOS' AS tabla, COUNT(*) AS registros FROM PRODUCTOS
UNION ALL
SELECT 'ROPA', COUNT(*) FROM ROPA
UNION ALL
SELECT 'CALZADO', COUNT(*) FROM CALZADO
UNION ALL
SELECT 'COMPLEMENTOS', COUNT(*) FROM COMPLEMENTOS
UNION ALL
SELECT 'VARIANTES_PRODUCTO', COUNT(*) FROM VARIANTES_PRODUCTO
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
SELECT 'PAGOS', COUNT(*) FROM PAGOS
ORDER BY tabla;


-- Check that every product has ten variants.
SELECT
    COUNT(*) AS productos_sin_variantes
FROM PRODUCTOS AS p
LEFT JOIN VARIANTES_PRODUCTO AS vp
    ON vp.fk_producto = p.pk_producto
WHERE vp.pk_variante IS NULL;


-- Check that every sale has at least one detail line.
SELECT
    COUNT(*) AS ventas_sin_detalles
FROM VENTAS AS v
LEFT JOIN DETALLE_VENTA AS dv
    ON dv.fk_venta = v.pk_venta
WHERE dv.pk_detalle IS NULL;


-- Check the number of sales without a payment record.
SELECT
    COUNT(*) AS ventas_sin_pago
FROM VENTAS AS v
LEFT JOIN PAGOS AS p
    ON p.fk_venta = v.pk_venta
WHERE p.pk_pago IS NULL;


DROP TEMPORARY TABLE IF EXISTS tmp_numeros;

-- =====================================================
-- END OF SCRIPT 05
-- Next script: 06-queries.sql
-- =====================================================


-- FIN DEL SCRIPT 05: 05-insert-sample-data.sql



-- #####################################################################
-- INICIO DEL SCRIPT 06: 06-queries.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 06-queries.sql
-- Purpose: Demonstrate SQL querying and analytical techniques
--          required by the final project.
--
-- Includes:
--   Basic SELECT, filtering and sorting
--   INNER JOIN and LEFT JOIN
--   Aggregation with GROUP BY and HAVING
--   Subquery and CTE
--   Window functions
--   More than 10 different MySQL functions
--
-- Run the queries individually or execute the complete script.
-- =====================================================

USE tienda_moda_omnicanal;


-- =====================================================
-- QUERY 01. Basic SELECT, filtering and sorting
-- List active products with a base price above 50 euros.
-- Concepts: SELECT, WHERE, ORDER BY, LIMIT.
-- =====================================================

SELECT
    pk_producto,
    nombre_producto,
    precio_base,
    porcentaje_iva,
    estado_producto
FROM PRODUCTOS
WHERE estado_producto = 'Activo'
  AND precio_base > 50
ORDER BY precio_base DESC
LIMIT 20;


-- =====================================================
-- QUERY 02. INNER JOIN across product hierarchy
-- Show products with their subcategory and category.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    c.nombre_categoria,
    sc.nombre_subcategoria,
    p.precio_base
FROM PRODUCTOS AS p
INNER JOIN SUBCATEGORIAS AS sc
    ON p.fk_subcategoria = sc.pk_subcategoria
INNER JOIN CATEGORIAS AS c
    ON sc.fk_categoria = c.pk_categoria
ORDER BY c.nombre_categoria, sc.nombre_subcategoria, p.nombre_producto
LIMIT 50;


-- =====================================================
-- QUERY 03. LEFT JOIN and stock analysis
-- Identify variants whose stock is at or below minimum.
-- LEFT JOIN also retains variants with no inventory row.
-- =====================================================

SELECT
    vp.pk_variante,
    vp.sku,
    p.nombre_producto,
    s.nombre_sucursal,
    COALESCE(i.cantidad_disponible, 0) AS stock_actual,
    COALESCE(i.stock_minimo, 0) AS stock_minimo,
    CASE
        WHEN i.pk_inventario IS NULL THEN 'Sin registro de inventario'
        WHEN i.cantidad_disponible <= i.stock_minimo THEN 'Reponer'
        ELSE 'Stock suficiente'
    END AS situacion_stock
FROM VARIANTES_PRODUCTO AS vp
INNER JOIN PRODUCTOS AS p
    ON vp.fk_producto = p.pk_producto
LEFT JOIN INVENTARIO AS i
    ON vp.pk_variante = i.fk_variante
LEFT JOIN SUCURSALES AS s
    ON i.fk_sucursal = s.pk_sucursal
WHERE i.pk_inventario IS NULL
   OR i.cantidad_disponible <= i.stock_minimo
ORDER BY stock_actual ASC, p.nombre_producto
LIMIT 100;


-- =====================================================
-- QUERY 04. Product audience (many-to-many relationship)
-- Show each product and its target audience.
-- CONCAT and GROUP_CONCAT format multiple audience values.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    GROUP_CONCAT(
        po.nombre_publico
        ORDER BY po.nombre_publico
        SEPARATOR ', '
    ) AS publicos_objetivo
FROM PRODUCTOS AS p
LEFT JOIN PRODUCTO_PUBLICO AS pp
    ON p.pk_producto = pp.fk_producto
LEFT JOIN PUBLICOS_OBJETIVO AS po
    ON pp.fk_publico = po.pk_publico
GROUP BY p.pk_producto, p.nombre_producto
ORDER BY p.pk_producto
LIMIT 50;


-- =====================================================
-- QUERY 05. Sales details with customer and store
-- LEFT JOIN to CLIENTES preserves anonymous in-store sales.
-- =====================================================

SELECT
    v.pk_venta,
    v.fecha_venta,
    v.canal_venta,
    v.estado_venta,
    COALESCE(
        CONCAT(c.nombre, ' ', c.apellidos),
        'Cliente no identificado'
    ) AS cliente,
    s.nombre_sucursal,
    s.ciudad
FROM VENTAS AS v
LEFT JOIN CLIENTES AS c
    ON v.fk_cliente = c.pk_cliente
INNER JOIN SUCURSALES AS s
    ON v.fk_sucursal = s.pk_sucursal
ORDER BY v.fecha_venta DESC
LIMIT 50;


-- =====================================================
-- QUERY 06. Sales performance by store
-- Aggregate completed sales and calculate average sale value.
-- SUM, COUNT, AVG and ROUND are aggregate/numeric functions.
-- =====================================================

SELECT
    s.pk_sucursal,
    s.nombre_sucursal,
    s.ciudad,
    COUNT(DISTINCT v.pk_venta) AS numero_ventas,
    ROUND(SUM(p.importe), 2) AS ingresos_totales,
    ROUND(AVG(p.importe), 2) AS importe_medio_venta
FROM SUCURSALES AS s
LEFT JOIN VENTAS AS v
    ON s.pk_sucursal = v.fk_sucursal
   AND v.estado_venta = 'Completada'
LEFT JOIN PAGOS AS p
    ON v.pk_venta = p.fk_venta
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY ingresos_totales DESC;


-- =====================================================
-- QUERY 07. Monthly sales analysis
-- Group completed payments by year and month.
-- YEAR, MONTH and DATE_FORMAT are date functions.
-- =====================================================

SELECT
    YEAR(fecha_pago) AS anio,
    MONTH(fecha_pago) AS numero_mes,
    DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo,
    COUNT(*) AS pagos_realizados,
    ROUND(SUM(importe), 2) AS ingresos_mensuales
FROM PAGOS
WHERE estado_pago = 'Pagado'
GROUP BY YEAR(fecha_pago), MONTH(fecha_pago), DATE_FORMAT(fecha_pago, '%Y-%m')
ORDER BY anio, numero_mes;


-- =====================================================
-- QUERY 08. Products priced above the overall average
-- Non-correlated scalar subquery.
-- =====================================================

SELECT
    pk_producto,
    nombre_producto,
    precio_base
FROM PRODUCTOS
WHERE precio_base > (
    SELECT AVG(precio_base)
    FROM PRODUCTOS
)
ORDER BY precio_base DESC;


-- =====================================================
-- QUERY 09. Customers with above-average spending
-- CTE calculates spending per customer; outer query compares
-- it with the average spending across customers with purchases.
-- =====================================================

WITH gasto_clientes AS (
    SELECT
        c.pk_cliente,
        c.nombre,
        c.apellidos,
        SUM(pg.importe) AS gasto_total
    FROM CLIENTES AS c
    INNER JOIN VENTAS AS v
        ON c.pk_cliente = v.fk_cliente
    INNER JOIN PAGOS AS pg
        ON v.pk_venta = pg.fk_venta
    WHERE pg.estado_pago = 'Pagado'
    GROUP BY c.pk_cliente, c.nombre, c.apellidos
)
SELECT
    pk_cliente,
    CONCAT(nombre, ' ', apellidos) AS cliente,
    ROUND(gasto_total, 2) AS gasto_total
FROM gasto_clientes
WHERE gasto_total > (
    SELECT AVG(gasto_total)
    FROM gasto_clientes
)
ORDER BY gasto_total DESC
LIMIT 50;


-- =====================================================
-- QUERY 10. Best-selling products
-- Calculate units sold and revenue by product.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    SUM(dv.cantidad) AS unidades_vendidas,
    ROUND(
        SUM(dv.cantidad * dv.precio_unitario *
            (1 + dv.porcentaje_iva / 100)),
        2
    ) AS ingresos_generados
FROM PRODUCTOS AS p
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON p.pk_producto = vp.fk_producto
INNER JOIN DETALLE_VENTA AS dv
    ON vp.pk_variante = dv.fk_variante
INNER JOIN VENTAS AS v
    ON dv.fk_venta = v.pk_venta
WHERE v.estado_venta = 'Completada'
GROUP BY p.pk_producto, p.nombre_producto
ORDER BY unidades_vendidas DESC, ingresos_generados DESC
LIMIT 20;


-- =====================================================
-- QUERY 11. Rank stores by revenue (Window Function)
-- RANK assigns a position without collapsing store rows.
-- =====================================================

WITH ingresos_sucursal AS (
    SELECT
        s.pk_sucursal,
        s.nombre_sucursal,
        s.ciudad,
        COALESCE(SUM(pg.importe), 0) AS ingresos
    FROM SUCURSALES AS s
    LEFT JOIN VENTAS AS v
        ON s.pk_sucursal = v.fk_sucursal
       AND v.estado_venta = 'Completada'
    LEFT JOIN PAGOS AS pg
        ON v.pk_venta = pg.fk_venta
    GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
)
SELECT
    pk_sucursal,
    nombre_sucursal,
    ciudad,
    ROUND(ingresos, 2) AS ingresos,
    RANK() OVER (ORDER BY ingresos DESC) AS ranking_ingresos
FROM ingresos_sucursal
ORDER BY ranking_ingresos, nombre_sucursal;


-- =====================================================
-- QUERY 12. Running total of monthly revenue (Window Function)
-- First aggregate by month, then calculate cumulative revenue.
-- =====================================================

WITH ingresos_mensuales AS (
    SELECT
        DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo,
        SUM(importe) AS ingresos
    FROM PAGOS
    WHERE estado_pago = 'Pagado'
    GROUP BY DATE_FORMAT(fecha_pago, '%Y-%m')
)
SELECT
    periodo,
    ROUND(ingresos, 2) AS ingresos_mensuales,
    ROUND(
        SUM(ingresos) OVER (
            ORDER BY periodo
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS ingresos_acumulados
FROM ingresos_mensuales
ORDER BY periodo;


-- =====================================================
-- QUERY 13. Latest sale for each customer (Window Function)
-- ROW_NUMBER selects the most recent sale per customer.
-- =====================================================

WITH ventas_ordenadas AS (
    SELECT
        v.pk_venta,
        v.fk_cliente,
        v.fecha_venta,
        v.canal_venta,
        v.estado_venta,
        ROW_NUMBER() OVER (
            PARTITION BY v.fk_cliente
            ORDER BY v.fecha_venta DESC, v.pk_venta DESC
        ) AS numero_fila
    FROM VENTAS AS v
    WHERE v.fk_cliente IS NOT NULL
)
SELECT
    c.pk_cliente,
    CONCAT(c.nombre, ' ', c.apellidos) AS cliente,
    vo.pk_venta,
    vo.fecha_venta,
    vo.canal_venta,
    vo.estado_venta
FROM ventas_ordenadas AS vo
INNER JOIN CLIENTES AS c
    ON vo.fk_cliente = c.pk_cliente
WHERE vo.numero_fila = 1
ORDER BY vo.fecha_venta DESC
LIMIT 50;


-- =====================================================
-- QUERY 14. Payment status and elapsed days
-- DATEDIFF calculates days between sale and payment.
-- =====================================================

SELECT
    v.pk_venta,
    v.fecha_venta,
    pg.fecha_pago,
    pg.metodo_pago,
    pg.estado_pago,
    DATEDIFF(pg.fecha_pago, v.fecha_venta) AS dias_hasta_pago,
    ROUND(pg.importe, 2) AS importe_pagado
FROM VENTAS AS v
INNER JOIN PAGOS AS pg
    ON v.pk_venta = pg.fk_venta
ORDER BY dias_hasta_pago DESC, v.pk_venta
LIMIT 50;


-- =====================================================
-- QUERY 15. Product variant price display
-- COALESCE selects the variant price when present;
-- otherwise it uses the product base price.
-- UPPER formats the SKU for display.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    UPPER(vp.sku) AS sku,
    vp.color,
    vp.talla,
    vp.precio_variante,
    p.precio_base,
    COALESCE(vp.precio_variante, p.precio_base) AS precio_final
FROM PRODUCTOS AS p
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON p.pk_producto = vp.fk_producto
ORDER BY p.pk_producto, vp.pk_variante
LIMIT 50;


-- =====================================================
-- QUERY 16. Inventory value by store
-- Estimate stock value using available quantity and
-- the effective product-variant price.
-- =====================================================

SELECT
    s.pk_sucursal,
    s.nombre_sucursal,
    s.ciudad,
    COUNT(i.pk_inventario) AS referencias_en_inventario,
    SUM(i.cantidad_disponible) AS unidades_disponibles,
    ROUND(
        SUM(
            i.cantidad_disponible *
            COALESCE(vp.precio_variante, p.precio_base)
        ),
        2
    ) AS valor_estimado_inventario
FROM SUCURSALES AS s
INNER JOIN INVENTARIO AS i
    ON s.pk_sucursal = i.fk_sucursal
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON i.fk_variante = vp.pk_variante
INNER JOIN PRODUCTOS AS p
    ON vp.fk_producto = p.pk_producto
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY valor_estimado_inventario DESC;



-- =====================================================
-- QUERY 17. Stores with a high number of completed sales
-- GROUP BY aggregates sales per store; HAVING filters
-- groups after aggregation.
-- =====================================================

SELECT
    s.pk_sucursal,
    s.nombre_sucursal,
    s.ciudad,
    COUNT(v.pk_venta) AS ventas_completadas
FROM SUCURSALES AS s
INNER JOIN VENTAS AS v
    ON s.pk_sucursal = v.fk_sucursal
WHERE v.estado_venta = 'Completada'
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
HAVING COUNT(v.pk_venta) > 100
ORDER BY ventas_completadas DESC;


-- =====================================================
-- FUNCTION COVERAGE
-- This script demonstrates more than 10 different functions:
-- AVG, COUNT, SUM, ROUND, COALESCE, CONCAT, GROUP_CONCAT,
-- YEAR, MONTH, DATE_FORMAT, RANK, ROW_NUMBER, DATEDIFF,
-- UPPER, MOD is used in the sample-data script (Script 05).
-- =====================================================

-- =====================================================
-- Total: 17 analytical queries.
-- END OF SCRIPT 06
-- Next script: 07-views.sql
-- =====================================================


-- FIN DEL SCRIPT 06: 06-queries.sql



-- #####################################################################
-- INICIO DEL SCRIPT 07: 07-views.sql
-- #####################################################################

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


-- FIN DEL SCRIPT 07: 07-views.sql



-- #####################################################################
-- INICIO DEL SCRIPT 08: 08-functions.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 08-functions.sql
-- Purpose: Create and test user-defined stored functions.
--
-- Functions:
--   1. fn_calcular_precio_con_iva
--   2. fn_clasificar_stock
--
-- A stored function returns one value and can be used
-- inside SELECT statements and other SQL expressions.
-- =====================================================

USE tienda_moda_omnicanal;


-- FUNCTION 1. Calculate a product price including VAT.
-- Example: 100.00 with 21% VAT returns 121.00.

DROP FUNCTION IF EXISTS fn_calcular_precio_con_iva;

DELIMITER $$

CREATE FUNCTION fn_calcular_precio_con_iva(
    p_precio DECIMAL(10,2),
    p_iva DECIMAL(5,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
    IF p_precio IS NULL OR p_iva IS NULL
       OR p_precio < 0 OR p_iva < 0 OR p_iva > 100 THEN
        RETURN NULL;
    END IF;

    RETURN ROUND(p_precio * (1 + p_iva / 100), 2);
END$$

DELIMITER ;


-- FUNCTION 2. Classify inventory according to available
-- quantity and minimum stock threshold.

DROP FUNCTION IF EXISTS fn_clasificar_stock;

DELIMITER $$

CREATE FUNCTION fn_clasificar_stock(
    p_cantidad INT,
    p_stock_minimo INT
)
RETURNS VARCHAR(30)
DETERMINISTIC
NO SQL
BEGIN
    IF p_cantidad IS NULL OR p_stock_minimo IS NULL
       OR p_cantidad < 0 OR p_stock_minimo < 0 THEN
        RETURN 'SIN DATOS';
    ELSEIF p_cantidad = 0 THEN
        RETURN 'AGOTADO';
    ELSEIF p_cantidad <= p_stock_minimo THEN
        RETURN 'REPOSICION NECESARIA';
    ELSE
        RETURN 'STOCK SUFICIENTE';
    END IF;
END$$

DELIMITER ;


-- TEST 1. Expected result: 121.00

SELECT
    fn_calcular_precio_con_iva(100.00, 21.00) AS precio_con_iva;


-- TEST 2. Expected:
-- 0 units, minimum 5  -> AGOTADO
-- 3 units, minimum 5  -> REPOSICION NECESARIA
-- 12 units, minimum 5 -> STOCK SUFICIENTE

SELECT
    fn_clasificar_stock(0, 5) AS stock_agotado,
    fn_clasificar_stock(3, 5) AS stock_bajo,
    fn_clasificar_stock(12, 5) AS stock_suficiente;


-- TEST 3. Use both functions with project data.

SELECT
    vp.sku,
    p.nombre_producto,
    s.nombre_sucursal,
    i.cantidad_disponible,
    i.stock_minimo,
    fn_calcular_precio_con_iva(
        COALESCE(vp.precio_variante, p.precio_base),
        p.porcentaje_iva
    ) AS precio_final_con_iva,
    fn_clasificar_stock(
        i.cantidad_disponible,
        i.stock_minimo
    ) AS estado_stock
FROM INVENTARIO AS i
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON i.fk_variante = vp.pk_variante
INNER JOIN PRODUCTOS AS p
    ON vp.fk_producto = p.pk_producto
INNER JOIN SUCURSALES AS s
    ON i.fk_sucursal = s.pk_sucursal
ORDER BY s.pk_sucursal, vp.pk_variante
LIMIT 50;


-- END OF SCRIPT 08
-- Next script: 09-triggers.sql


-- FIN DEL SCRIPT 08: 08-functions.sql



-- #####################################################################
-- INICIO DEL SCRIPT 09: 09-triggers.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 09-triggers.sql
-- Purpose: Enforce selected business rules automatically.
--
-- Triggers:
--   1. trg_validar_detalle_venta_insert
--   2. trg_validar_detalle_venta_update
--   3. trg_validar_detalle_venta_delete
--   4. trg_validar_pago_insert
--   5. trg_validar_pago_update
--
-- Rule A: Sale details cannot be added, modified, or deleted
--         for cancelled or completed sales.
--         New/modified details cannot use inactive products/variants.
-- Rule B: A payment can only be registered for a completed
--         sale, and its amount must match the sale total.
--
-- Note: These triggers validate new INSERT/UPDATE operations.
-- They do not retroactively validate existing sample records.
-- =====================================================

USE tienda_moda_omnicanal;


-- =====================================================
-- TRIGGERS 1 AND 2. Validate sale detail lines.
-- =====================================================

DROP TRIGGER IF EXISTS trg_validar_detalle_venta_insert;
DROP TRIGGER IF EXISTS trg_validar_detalle_venta_update;
DROP TRIGGER IF EXISTS trg_validar_detalle_venta_delete;

DELIMITER $$

CREATE TRIGGER trg_validar_detalle_venta_insert
BEFORE INSERT ON DETALLE_VENTA
FOR EACH ROW
BEGIN
    DECLARE v_estado_venta VARCHAR(30);
    DECLARE v_estado_variante VARCHAR(20);
    DECLARE v_estado_producto VARCHAR(20);

    SELECT
        v.estado_venta,
        vp.estado_variante,
        p.estado_producto
    INTO
        v_estado_venta,
        v_estado_variante,
        v_estado_producto
    FROM VENTAS AS v
    INNER JOIN VARIANTES_PRODUCTO AS vp
        ON vp.pk_variante = NEW.fk_variante
    INNER JOIN PRODUCTOS AS p
        ON p.pk_producto = vp.fk_producto
    WHERE v.pk_venta = NEW.fk_venta;

    IF v_estado_venta IN ('Cancelada', 'Completada') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Cannot add a detail to a cancelled or completed sale';
    END IF;

    IF v_estado_variante <> 'Activa'
       OR v_estado_producto <> 'Activo' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot sell an inactive product or variant';
    END IF;
END$$


CREATE TRIGGER trg_validar_detalle_venta_update
BEFORE UPDATE ON DETALLE_VENTA
FOR EACH ROW
BEGIN
    DECLARE v_estado_venta VARCHAR(30);
    DECLARE v_estado_variante VARCHAR(20);
    DECLARE v_estado_producto VARCHAR(20);

    SELECT
        v.estado_venta,
        vp.estado_variante,
        p.estado_producto
    INTO
        v_estado_venta,
        v_estado_variante,
        v_estado_producto
    FROM VENTAS AS v
    INNER JOIN VARIANTES_PRODUCTO AS vp
        ON vp.pk_variante = NEW.fk_variante
    INNER JOIN PRODUCTOS AS p
        ON p.pk_producto = vp.fk_producto
    WHERE v.pk_venta = NEW.fk_venta;

    IF v_estado_venta IN ('Cancelada', 'Completada') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Cannot modify details of a cancelled or completed sale';
    END IF;

    IF v_estado_variante <> 'Activa'
       OR v_estado_producto <> 'Activo' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot use an inactive product or variant';
    END IF;
END$$


CREATE TRIGGER trg_validar_detalle_venta_delete
BEFORE DELETE ON DETALLE_VENTA
FOR EACH ROW
BEGIN
    DECLARE v_estado_venta VARCHAR(30);

    SELECT estado_venta
    INTO v_estado_venta
    FROM VENTAS
    WHERE pk_venta = OLD.fk_venta;

    IF v_estado_venta IN ('Cancelada', 'Completada') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Cannot delete details of a cancelled or completed sale';
    END IF;
END$$

DELIMITER ;


-- =====================================================
-- TRIGGERS 4 AND 5. Validate payments.
-- A payment must belong to a completed sale and match
-- the total of its detail lines, including VAT.
-- A tolerance of one cent is allowed for rounding.
-- =====================================================

DROP TRIGGER IF EXISTS trg_validar_pago_insert;
DROP TRIGGER IF EXISTS trg_validar_pago_update;

DELIMITER $$

CREATE TRIGGER trg_validar_pago_insert
BEFORE INSERT ON PAGOS
FOR EACH ROW
BEGIN
    DECLARE v_estado_venta VARCHAR(30);
    DECLARE v_total_venta DECIMAL(12,2);

    SELECT estado_venta
    INTO v_estado_venta
    FROM VENTAS
    WHERE pk_venta = NEW.fk_venta;

    IF v_estado_venta <> 'Completada' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment is only allowed for a completed sale';
    END IF;

    SELECT ROUND(
        COALESCE(SUM(
            cantidad * precio_unitario * (1 + porcentaje_iva / 100)
        ), 0),
        2
    )
    INTO v_total_venta
    FROM DETALLE_VENTA
    WHERE fk_venta = NEW.fk_venta;

    IF v_total_venta = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot pay a sale without detail lines';
    END IF;

    IF ABS(NEW.importe - v_total_venta) > 0.01 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount does not match the sale total';
    END IF;
END$$


CREATE TRIGGER trg_validar_pago_update
BEFORE UPDATE ON PAGOS
FOR EACH ROW
BEGIN
    DECLARE v_estado_venta VARCHAR(30);
    DECLARE v_total_venta DECIMAL(12,2);

    SELECT estado_venta
    INTO v_estado_venta
    FROM VENTAS
    WHERE pk_venta = NEW.fk_venta;

    IF v_estado_venta <> 'Completada' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment is only allowed for a completed sale';
    END IF;

    SELECT ROUND(
        COALESCE(SUM(
            cantidad * precio_unitario * (1 + porcentaje_iva / 100)
        ), 0),
        2
    )
    INTO v_total_venta
    FROM DETALLE_VENTA
    WHERE fk_venta = NEW.fk_venta;

    IF v_total_venta = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot pay a sale without detail lines';
    END IF;

    IF ABS(NEW.importe - v_total_venta) > 0.01 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount does not match the sale total';
    END IF;
END$$

DELIMITER ;


-- =====================================================
-- VERIFICATION. List the triggers created in this schema.
-- =====================================================

SELECT
    TRIGGER_NAME AS nombre_trigger,
    EVENT_MANIPULATION AS evento,
    EVENT_OBJECT_TABLE AS tabla,
    ACTION_TIMING AS momento
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = DATABASE()
ORDER BY EVENT_OBJECT_TABLE, TRIGGER_NAME;


-- =====================================================
-- END OF SCRIPT 09
-- Next script: 10-procedures.sql
-- =====================================================


-- FIN DEL SCRIPT 09: 09-triggers.sql



-- #####################################################################
-- INICIO DEL SCRIPT 10: 10-procedures.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 10-procedures.sql
-- Purpose: Create a transactional database-maintenance procedure.
--
-- Procedure:
--   sp_mantenimiento_ventas_pendientes
--
-- Maintenance rule:
--   Mark unpaid sales as 'Cancelada' when they have remained
--   'Pendiente' for more than the number of days supplied.
--   Sales with a payment record are never changed.
--
-- The procedure preserves historical sales: it updates their
-- status instead of deleting records.
-- =====================================================

USE tienda_moda_omnicanal;

DROP PROCEDURE IF EXISTS sp_mantenimiento_ventas_pendientes;

DELIMITER $$

CREATE PROCEDURE sp_mantenimiento_ventas_pendientes(
    IN p_dias_antiguedad INT,
    OUT p_ventas_canceladas INT
)
MODIFIES SQL DATA
BEGIN
    DECLARE v_fecha_limite DATETIME;

    -- Validate the input before starting the transaction.
    IF p_dias_antiguedad IS NULL OR p_dias_antiguedad <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'The number of days must be greater than zero.';
    END IF;

    SET v_fecha_limite = DATE_SUB(NOW(), INTERVAL p_dias_antiguedad DAY);

    -- A local handler guarantees rollback if the update fails.
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK;
            RESIGNAL;
        END;

        START TRANSACTION;

        UPDATE VENTAS AS v
        SET estado_venta = 'Cancelada'
        WHERE v.estado_venta = 'Pendiente'
          AND v.fecha_venta < v_fecha_limite
          AND NOT EXISTS (
              SELECT 1
              FROM PAGOS AS p
              WHERE p.fk_venta = v.pk_venta
          );

        SET p_ventas_canceladas = ROW_COUNT();

        COMMIT;
    END;
END$$

DELIMITER ;

-- =====================================================
-- VERIFICATION
-- =====================================================

-- Confirm that the stored procedure exists.
SELECT
    ROUTINE_NAME,
    ROUTINE_TYPE,
    DATA_TYPE
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
  AND ROUTINE_NAME = 'sp_mantenimiento_ventas_pendientes';

-- Preview the records that would be affected by a 90-day cleanup.
-- This query does not modify any data.
SELECT
    COUNT(*) AS ventas_pendientes_sin_pago_a_cancelar
FROM VENTAS AS v
WHERE v.estado_venta = 'Pendiente'
  AND v.fecha_venta < DATE_SUB(NOW(), INTERVAL 90 DAY)
  AND NOT EXISTS (
      SELECT 1
      FROM PAGOS AS p
      WHERE p.fk_venta = v.pk_venta
  );

-- Optional execution test:
-- Run these two statements only after reviewing the preview above.
-- The procedure changes old unpaid pending sales to 'Cancelada'.
--
-- CALL sp_mantenimiento_ventas_pendientes(90, @ventas_canceladas);
-- SELECT @ventas_canceladas AS ventas_canceladas;


-- FIN DEL SCRIPT 10: 10-procedures.sql



-- #####################################################################
-- INICIO DEL SCRIPT 11: 11-events.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 11-events.sql
-- Purpose: Schedule recurring database maintenance.
--
-- Event:
--   ev_mantenimiento_ventas_diario
--
-- Frequency: Every 1 day.
-- Justification:
--   A daily check keeps old unpaid pending sales from remaining
--   indefinitely in that status. The procedure only changes sales
--   older than 90 days and without a payment record. Once changed
--   to 'Cancelada', a sale is not selected again.
-- =====================================================

USE tienda_moda_omnicanal;

-- Recreate the event so this script can be executed repeatedly.
DROP EVENT IF EXISTS ev_mantenimiento_ventas_diario;

DELIMITER $$

CREATE EVENT ev_mantenimiento_ventas_diario
    ON SCHEDULE EVERY 1 DAY
    STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
    ON COMPLETION PRESERVE
    ENABLE
    COMMENT 'Daily maintenance of unpaid pending sales older than 90 days.'
DO
BEGIN
    DECLARE v_ventas_canceladas INT DEFAULT 0;

    CALL sp_mantenimiento_ventas_pendientes(
        90,
        v_ventas_canceladas
    );
END$$

DELIMITER ;

-- =====================================================
-- VERIFICATION
-- =====================================================

-- Check whether the MySQL Event Scheduler is enabled.
SHOW VARIABLES LIKE 'event_scheduler';

-- Confirm that the event has been created and is enabled.
SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    INTERVAL_VALUE,
    INTERVAL_FIELD,
    STARTS,
    LAST_EXECUTED,
    EVENT_COMMENT
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = DATABASE()
  AND EVENT_NAME = 'ev_mantenimiento_ventas_diario';

-- If event_scheduler is OFF, an administrator can enable it
-- for the current server session using:
-- SET GLOBAL event_scheduler = ON;
--
-- Enabling the scheduler is a server-level operation and may
-- require administrative privileges. The event will not run
-- automatically until the scheduler is enabled.


-- FIN DEL SCRIPT 11: 11-events.sql



-- #####################################################################
-- INICIO DEL SCRIPT 12: 12-users-and-roles.sql
-- #####################################################################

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


-- FIN DEL SCRIPT 12: 12-users-and-roles.sql



-- #####################################################################
-- INICIO DEL SCRIPT 13: 13-advanced-queries.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4
-- File: 13-advanced-queries.sql
-- Purpose: Extend the analytical query portfolio with
--          additional techniques covered in IFCD47.
--
-- Read-only against permanent project tables. It changes
-- only session variables and one temporary table.
-- Run after scripts 01-05.
-- =====================================================

USE tienda_moda_omnicanal;

-- QUERY 18. Correlated subquery: products above their category average.
SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria, p.precio_base
FROM PRODUCTOS AS p
INNER JOIN SUBCATEGORIAS AS sc ON p.fk_subcategoria = sc.pk_subcategoria
INNER JOIN CATEGORIAS AS c ON sc.fk_categoria = c.pk_categoria
WHERE p.precio_base > (
    SELECT AVG(p2.precio_base)
    FROM PRODUCTOS AS p2
    INNER JOIN SUBCATEGORIAS AS sc2 ON p2.fk_subcategoria = sc2.pk_subcategoria
    WHERE sc2.fk_categoria = sc.fk_categoria
)
ORDER BY c.nombre_categoria, p.precio_base DESC;


-- QUERY 19. EXISTS: products with at least one variant in positive stock.
SELECT p.pk_producto, p.nombre_producto
FROM PRODUCTOS AS p
WHERE EXISTS (
    SELECT 1
    FROM VARIANTES_PRODUCTO AS vp
    INNER JOIN INVENTARIO AS i ON i.fk_variante = vp.pk_variante
    WHERE vp.fk_producto = p.pk_producto
      AND i.cantidad_disponible > 0
)
ORDER BY p.pk_producto
LIMIT 100;


-- QUERY 20. NOT EXISTS: products never included in a sale detail.
SELECT p.pk_producto, p.nombre_producto
FROM PRODUCTOS AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM VARIANTES_PRODUCTO AS vp
    INNER JOIN DETALLE_VENTA AS dv ON dv.fk_variante = vp.pk_variante
    WHERE vp.fk_producto = p.pk_producto
)
ORDER BY p.pk_producto;


-- QUERY 21. IN: products belonging to selected categories.
SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria
FROM PRODUCTOS AS p
INNER JOIN SUBCATEGORIAS AS sc ON p.fk_subcategoria = sc.pk_subcategoria
INNER JOIN CATEGORIAS AS c ON sc.fk_categoria = c.pk_categoria
WHERE c.nombre_categoria IN ('Ropa', 'Calzado')
ORDER BY c.nombre_categoria, p.nombre_producto
LIMIT 100;


-- QUERY 22. INTERSECT: customers with completed sales through both channels.
-- INTERSECT is supported by MySQL 8.4 (from MySQL 8.0.31).
SELECT fk_cliente AS pk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
  AND estado_venta = 'Completada'
  AND canal_venta = 'Online'
INTERSECT
SELECT fk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
  AND estado_venta = 'Completada'
  AND canal_venta = 'Tienda';


-- QUERY 23. EXCEPT: customers with sales but without completed sales.
SELECT fk_cliente AS pk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
EXCEPT
SELECT fk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
  AND estado_venta = 'Completada';


-- QUERY 24. ANY and ALL: compare prices with category averages.
SELECT p.pk_producto, p.nombre_producto, p.precio_base
FROM PRODUCTOS AS p
WHERE p.precio_base > ANY (
    SELECT AVG(p2.precio_base)
    FROM PRODUCTOS AS p2
    INNER JOIN SUBCATEGORIAS AS sc2 ON p2.fk_subcategoria = sc2.pk_subcategoria
    GROUP BY sc2.fk_categoria
)
ORDER BY p.precio_base DESC
LIMIT 50;

SELECT p.pk_producto, p.nombre_producto, p.precio_base
FROM PRODUCTOS AS p
WHERE p.precio_base > ALL (
    SELECT AVG(p2.precio_base)
    FROM PRODUCTOS AS p2
    INNER JOIN SUBCATEGORIAS AS sc2 ON p2.fk_subcategoria = sc2.pk_subcategoria
    GROUP BY sc2.fk_categoria
)
ORDER BY p.precio_base DESC;


-- QUERY 25. DENSE_RANK: rank products by price within each category.
WITH productos_clasificados AS (
    SELECT
        p.pk_producto,
        p.nombre_producto,
        c.nombre_categoria,
        p.precio_base,
        DENSE_RANK() OVER (
            PARTITION BY c.pk_categoria
            ORDER BY p.precio_base DESC
        ) AS posicion_precio
    FROM PRODUCTOS AS p
    INNER JOIN SUBCATEGORIAS AS sc ON p.fk_subcategoria = sc.pk_subcategoria
    INNER JOIN CATEGORIAS AS c ON sc.fk_categoria = c.pk_categoria
)
SELECT *
FROM productos_clasificados
WHERE posicion_precio <= 10
ORDER BY nombre_categoria, posicion_precio, nombre_producto;


-- QUERY 26. LAG and LEAD: compare monthly revenue with adjacent months.
WITH ingresos_mensuales AS (
    SELECT DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo, SUM(importe) AS ingresos
    FROM PAGOS
    WHERE estado_pago = 'Pagado'
    GROUP BY DATE_FORMAT(fecha_pago, '%Y-%m')
),
comparativa AS (
    SELECT
        periodo,
        ingresos,
        LAG(ingresos) OVER (ORDER BY periodo) AS ingresos_mes_anterior,
        LEAD(ingresos) OVER (ORDER BY periodo) AS ingresos_mes_siguiente
    FROM ingresos_mensuales
)
SELECT
    periodo,
    ROUND(ingresos, 2) AS ingresos,
    ROUND(ingresos_mes_anterior, 2) AS ingresos_mes_anterior,
    ROUND(ingresos - ingresos_mes_anterior, 2) AS variacion_vs_mes_anterior,
    ROUND(ingresos_mes_siguiente, 2) AS ingresos_mes_siguiente
FROM comparativa
ORDER BY periodo;


-- QUERY 27. ROWS versus RANGE: physical rows versus peer dates.
SELECT
    pk_pago,
    DATE(fecha_pago) AS fecha,
    importe,
    ROUND(SUM(importe) OVER (
        ORDER BY fecha_pago, pk_pago
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS acumulado_filas_rows,
    ROUND(SUM(importe) OVER (
        ORDER BY DATE(fecha_pago)
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS acumulado_fecha_range
FROM PAGOS
WHERE estado_pago = 'Pagado'
ORDER BY fecha_pago, pk_pago
LIMIT 100;


-- QUERY 28. Session variables: change @ciudad and rerun the SELECT.
SET @ciudad = 'Barcelona';

SELECT
    s.nombre_sucursal,
    s.ciudad,
    COUNT(v.pk_venta) AS ventas_registradas
FROM SUCURSALES AS s
LEFT JOIN VENTAS AS v ON v.fk_sucursal = s.pk_sucursal
WHERE s.ciudad = @ciudad
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY ventas_registradas DESC, s.nombre_sucursal;


-- QUERY 29. CREATE TABLE AS SELECT with a temporary table.
DROP TEMPORARY TABLE IF EXISTS tmp_resumen_ventas_mensuales;

CREATE TEMPORARY TABLE tmp_resumen_ventas_mensuales AS
SELECT
    DATE_FORMAT(v.fecha_venta, '%Y-%m') AS periodo,
    v.canal_venta,
    COUNT(DISTINCT v.pk_venta) AS numero_ventas,
    COUNT(dv.pk_detalle) AS lineas_venta
FROM VENTAS AS v
LEFT JOIN DETALLE_VENTA AS dv ON dv.fk_venta = v.pk_venta
GROUP BY DATE_FORMAT(v.fecha_venta, '%Y-%m'), v.canal_venta;

SELECT *
FROM tmp_resumen_ventas_mensuales
ORDER BY periodo, canal_venta;

DROP TEMPORARY TABLE IF EXISTS tmp_resumen_ventas_mensuales;

-- END OF SCRIPT 13


-- FIN DEL SCRIPT 13: 13-advanced-queries.sql



-- #####################################################################
-- INICIO DEL SCRIPT 14: 14-diagnostics-and-validation.sql
-- #####################################################################

-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4
-- File: 14-diagnostics-and-validation.sql
-- Purpose: Read-only structural and data-quality checks.
--
-- Run after scripts 01-12. This script does not change
-- permanent project data or create permanent objects.
-- Investigate non-zero incident counts; this script does
-- not repair data.
-- =====================================================

USE tienda_moda_omnicanal;

-- 1. Structural inventory: expected 15 base tables.
SELECT
    COUNT(*) AS tablas_base_encontradas,
    CASE WHEN COUNT(*) = 15 THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_TYPE = 'BASE TABLE';

-- 2. Current row counts for all 15 tables.
SELECT nombre_tabla, total_registros
FROM registros_tablas
ORDER BY nombre_tabla;

-- 3. Fifteen-row minimum for every non-reference table.
SELECT
    nombre_tabla,
    total_registros,
    CASE WHEN total_registros >= 15 THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM registros_tablas
WHERE nombre_tabla NOT IN ('CATEGORIAS', 'SUBCATEGORIAS', 'PUBLICOS_OBJETIVO')
ORDER BY total_registros, nombre_tabla;

-- 4. Total and disjoint product specialisation (ISA). Expected incidents: 0.
SELECT COUNT(*) AS productos_con_especializacion_incorrecta
FROM PRODUCTOS AS p
LEFT JOIN ROPA AS r ON r.pk_producto = p.pk_producto
LEFT JOIN CALZADO AS z ON z.pk_producto = p.pk_producto
LEFT JOIN COMPLEMENTOS AS c ON c.pk_producto = p.pk_producto
WHERE
    (CASE WHEN r.pk_producto IS NULL THEN 0 ELSE 1 END) +
    (CASE WHEN z.pk_producto IS NULL THEN 0 ELSE 1 END) +
    (CASE WHEN c.pk_producto IS NULL THEN 0 ELSE 1 END) <> 1;

-- 5. Products without variants. Expected incidents: 0 for sample data.
SELECT COUNT(*) AS productos_sin_variantes
FROM PRODUCTOS AS p
WHERE NOT EXISTS (
    SELECT 1 FROM VARIANTES_PRODUCTO AS vp
    WHERE vp.fk_producto = p.pk_producto
);

-- 6. Sales without detail lines. Expected incidents: 0 for sample data.
SELECT COUNT(*) AS ventas_sin_detalles
FROM VENTAS AS v
WHERE NOT EXISTS (
    SELECT 1 FROM DETALLE_VENTA AS dv
    WHERE dv.fk_venta = v.pk_venta
);

-- 7. Payments linked to sales that are not completed.
SELECT COUNT(*) AS pagos_de_ventas_no_completadas
FROM PAGOS AS pg
INNER JOIN VENTAS AS v ON v.pk_venta = pg.fk_venta
WHERE v.estado_venta <> 'Completada';

-- 8. Payments whose amount differs from sale total including VAT.
SELECT COUNT(*) AS pagos_con_importe_no_coincidente
FROM PAGOS AS pg
INNER JOIN (
    SELECT
        fk_venta,
        ROUND(SUM(cantidad * precio_unitario *
            (1 + porcentaje_iva / 100)), 2) AS total_venta
    FROM DETALLE_VENTA
    GROUP BY fk_venta
) AS totales ON totales.fk_venta = pg.fk_venta
WHERE ABS(pg.importe - totales.total_venta) > 0.01;

-- 9. Required metadata labels in INFO_TABLAS. Expected count: 6.
SELECT COUNT(DISTINCT COLUMN_NAME) AS campos_requeridos_en_info_tablas
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'info_tablas'
  AND COLUMN_NAME IN (
      'Tabla', 'Campo', 'Tipo', 'Tamano', 'Claves', 'Comentarios del campo'
  );

-- 10. Inventory of programmable objects.
SELECT 'TRIGGERS' AS tipo_objeto, COUNT(*) AS total
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = DATABASE()
UNION ALL
SELECT ROUTINE_TYPE, COUNT(*)
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
GROUP BY ROUTINE_TYPE
UNION ALL
SELECT 'EVENTS', COUNT(*)
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = DATABASE()
ORDER BY tipo_objeto;

-- 11. Expected project object counts.
SELECT
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.VIEWS
     WHERE TABLE_SCHEMA = DATABASE()) AS vistas,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.TRIGGERS
     WHERE TRIGGER_SCHEMA = DATABASE()) AS triggers,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES
     WHERE ROUTINE_SCHEMA = DATABASE() AND ROUTINE_TYPE = 'FUNCTION') AS funciones,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES
     WHERE ROUTINE_SCHEMA = DATABASE() AND ROUTINE_TYPE = 'PROCEDURE') AS procedimientos,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.EVENTS
     WHERE EVENT_SCHEMA = DATABASE()) AS eventos;

-- 12. Event Scheduler state and event status.
SHOW VARIABLES LIKE 'event_scheduler';

SELECT
    EVENT_NAME, STATUS, EVENT_TYPE, INTERVAL_VALUE, INTERVAL_FIELD,
    STARTS, LAST_EXECUTED
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = DATABASE();

-- 13. CHECK constraints registered in the schema.
SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    cc.CHECK_CLAUSE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS AS tc
INNER JOIN INFORMATION_SCHEMA.CHECK_CONSTRAINTS AS cc
    ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
   AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = DATABASE()
  AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_NAME;

-- 14. Foreign-key inventory.
SELECT
    TABLE_NAME AS tabla,
    CONSTRAINT_NAME AS clave_foranea,
    REFERENCED_TABLE_NAME AS tabla_referenciada,
    UPDATE_RULE,
    DELETE_RULE
FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

-- END OF SCRIPT 14


-- FIN DEL SCRIPT 14: 14-diagnostics-and-validation.sql
