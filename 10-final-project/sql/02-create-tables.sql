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
