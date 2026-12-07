-- Exercise 06: Create tables, triggers and insert records
-- Source: Ejercicio6(1).pdf
-- MySQL 8.4

-- =========================================================
-- PART 1. Create the TIENDA database and its tables
-- =========================================================

CREATE DATABASE IF NOT EXISTS tienda;
USE tienda;

CREATE TABLE IF NOT EXISTS fabricante (
    id_fabricante INT PRIMARY KEY,
    nombre_fabricante VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS producto (
    id_producto INT PRIMARY KEY,
    nombre_producto VARCHAR(150) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    id_fabricante INT NOT NULL,
    CONSTRAINT chk_producto_precio CHECK (precio >= 0),
    CONSTRAINT fk_producto_fabricante
        FOREIGN KEY (id_fabricante)
        REFERENCES fabricante(id_fabricante)
);

-- =========================================================
-- PART 2. BEFORE INSERT trigger: uppercase manufacturer name
-- =========================================================

DROP TRIGGER IF EXISTS trg_fabricante_before_insert;

DELIMITER $$

CREATE TRIGGER trg_fabricante_before_insert
BEFORE INSERT ON fabricante
FOR EACH ROW
BEGIN
    SET NEW.nombre_fabricante = UPPER(NEW.nombre_fabricante);
END $$

DELIMITER ;

-- =========================================================
-- PART 3. Insert the manufacturers and products
-- Run this section only once on a fresh exercise database.
-- =========================================================

INSERT INTO fabricante (id_fabricante, nombre_fabricante) VALUES
(1, 'Asus'),
(2, 'Lenovo'),
(3, 'Hewlett-Packard'),
(4, 'Samsung'),
(5, 'Seagate'),
(6, 'Crucial'),
(7, 'Gigabyte'),
(8, 'Huawei'),
(9, 'Xiaomi');

INSERT INTO producto
    (id_producto, nombre_producto, precio, id_fabricante)
VALUES
(1, 'Disco duro SATA3 1TB', 86.99, 5),
(2, 'Memoria RAM DDR4 8GB', 120.00, 6),
(3, 'Disco SSD 1 TB', 150.99, 4),
(4, 'GeForce GTX 1050Ti', 185.00, 7),
(5, 'GeForce GTX 1080 Xtreme', 755.00, 6),
(6, 'Monitor 24 LED Full HD', 202.00, 1),
(7, 'Monitor 27 LED Full HD', 245.91, 1),
(8, 'Portátil Yoga 520', 559.00, 2),
(9, 'Portátil Ideapd 320', 444.00, 2),
(10, 'Impresora HP Deskjet 3720', 59.99, 3),
(11, 'Impresora HP Laserjet Pro M26nw', 180.00, 3);

-- =========================================================
-- PART 4. Increase product prices
-- ASUS, LENOVO and SAMSUNG: 15%
-- All other manufacturers: 20%
-- Run these UPDATE statements only once.
-- =========================================================

UPDATE producto AS p
INNER JOIN fabricante AS f
    ON p.id_fabricante = f.id_fabricante
SET p.precio = ROUND(p.precio * 1.15, 2)
WHERE f.nombre_fabricante IN ('ASUS', 'LENOVO', 'SAMSUNG');

UPDATE producto AS p
INNER JOIN fabricante AS f
    ON p.id_fabricante = f.id_fabricante
SET p.precio = ROUND(p.precio * 1.20, 2)
WHERE f.nombre_fabricante NOT IN ('ASUS', 'LENOVO', 'SAMSUNG');

-- Verification queries for TIENDA
SELECT * FROM fabricante ORDER BY id_fabricante;
SELECT * FROM producto ORDER BY id_producto;

-- =========================================================
-- PART 5. Two example triggers for NOMINA
-- Assumes the NOMINA database and its empleado table already exist.
-- The employee table used in this course has a 'salario' column.
-- =========================================================

USE nomina;

DROP TRIGGER IF EXISTS trg_empleado_before_insert_salario;
DROP TRIGGER IF EXISTS trg_empleado_before_update_salario;

DELIMITER $$

-- Reject an employee record with a negative or zero salary.
CREATE TRIGGER trg_empleado_before_insert_salario
BEFORE INSERT ON empleado
FOR EACH ROW
BEGIN
    IF NEW.salario <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El salario debe ser mayor que cero';
    END IF;
END $$

-- Reject updates that would set an employee salary to zero or less.
CREATE TRIGGER trg_empleado_before_update_salario
BEFORE UPDATE ON empleado
FOR EACH ROW
BEGIN
    IF NEW.salario <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El salario debe ser mayor que cero';
    END IF;
END $$

DELIMITER ;

-- Verify the NOMINA triggers
SHOW TRIGGERS FROM nomina;

-- =========================================================
-- PART 6. UF2 Exercise 5 database
-- Pending: the UF2 Exercise 5 specification was not included
-- with the uploaded Exercise 6 PDF, so its schema and trigger
-- cannot be implemented accurately without that source.
-- =========================================================
