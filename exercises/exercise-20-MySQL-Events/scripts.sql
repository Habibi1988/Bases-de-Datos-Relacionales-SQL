/*
Exercise 20 - MySQL Events
Database: tienda_eventos
MySQL Server: 8.4+

IMPORTANT:
The setup section drops and recreates the database. Run it only when you
intend to reset this exercise database and its sample data.
*/

-- 0. SETUP
DROP DATABASE IF EXISTS tienda_eventos;
CREATE DATABASE tienda_eventos;
USE tienda_eventos;

CREATE TABLE productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    en_oferta BOOLEAN DEFAULT FALSE
);

CREATE TABLE registros_auditoria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    accion VARCHAR(150) NOT NULL,
    fecha_registro DATETIME NOT NULL
);

CREATE TABLE carritos_abandonados (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    fecha_creacion DATETIME NOT NULL
);

INSERT INTO productos (nombre, precio, en_oferta) VALUES
('Teclado Mecánico', 85.00, FALSE),
('Ratón Inalámbrico', 45.00, FALSE),
('Monitor 27"', 260.00, FALSE);

INSERT INTO registros_auditoria (accion, fecha_registro) VALUES
('Inicio de sesión admin', NOW() - INTERVAL 45 DAY),
('Cambio de tarifa', NOW() - INTERVAL 15 DAY),
('Exportación de catálogo', NOW() - INTERVAL 2 DAY);

INSERT INTO carritos_abandonados (usuario_id, fecha_creacion) VALUES
(101, NOW() - INTERVAL 10 DAY),
(102, NOW() - INTERVAL 5 DAY),
(103, NOW() - INTERVAL 1 DAY);

-- 1. Check Event Scheduler
SHOW GLOBAL VARIABLES LIKE 'event_scheduler';
-- If OFF, enable with sufficient privileges:
-- SET GLOBAL event_scheduler = ON;

-- 2. One-time event: activate flash sale
CREATE EVENT activar_oferta_flash
ON SCHEDULE AT NOW() + INTERVAL 2 MINUTE
ON COMPLETION PRESERVE
DO
    UPDATE productos
    SET en_oferta = TRUE
    WHERE precio > 50.00;

-- Verify after the scheduled execution time:
SELECT id, nombre, precio, en_oferta
FROM productos;

-- 3. Daily event: delete audit records older than 30 days
CREATE EVENT limpiar_auditoria_antigua
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(
    DATE_ADD(CURDATE(), INTERVAL 1 DAY),
    '02:00:00'
)
DO
    DELETE FROM registros_auditoria
    WHERE fecha_registro < NOW() - INTERVAL 30 DAY;

-- 4. Recurring event: clean abandoned carts.
-- Starts in 1 hour and ends exactly 7 days after its start.
CREATE EVENT depurar_carritos_campana
ON SCHEDULE EVERY 6 HOUR
STARTS CURRENT_TIMESTAMP + INTERVAL 1 HOUR
ENDS CURRENT_TIMESTAMP + INTERVAL 8 DAY
DO
    DELETE FROM carritos_abandonados
    WHERE fecha_creacion < NOW() - INTERVAL 7 DAY;

-- 5. Inspect scheduled events
SHOW EVENTS FROM tienda_eventos;

SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    EVENT_DEFINITION,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos';

-- 6. Disable one event and drop another
ALTER EVENT limpiar_auditoria_antigua DISABLE;
DROP EVENT IF EXISTS depurar_carritos_campana;

-- Final verification:
SHOW EVENTS FROM tienda_eventos;
-- Expected:
-- activar_oferta_flash       DISABLED (one-time event has executed)
-- limpiar_auditoria_antigua  DISABLED
-- depurar_carritos_campana   absent (dropped)
