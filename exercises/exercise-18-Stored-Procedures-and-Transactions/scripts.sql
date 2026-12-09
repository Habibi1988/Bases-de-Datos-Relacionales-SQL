-- Exercise 18: Simple payment insertion with transaction handling
-- Database: jardineria
-- Topics: Stored Procedures, IN parameters, IF, SQLEXCEPTION Handler,
--         START TRANSACTION, COMMIT and ROLLBACK

USE jardineria;

DROP PROCEDURE IF EXISTS sp_insertar_pago_simple;

DELIMITER //

CREATE PROCEDURE sp_insertar_pago_simple(
    IN p_codigo_cliente INT,
    IN p_forma_pago VARCHAR(40),
    IN p_id_transaccion VARCHAR(50),
    IN p_fecha_pago DATE,
    IN p_total DECIMAL(15,2)
)
BEGIN
    -- Roll back the transaction if any SQL exception occurs.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Error al insertar el pago. Se ha hecho ROLLBACK.' AS Mensaje;
    END;

    -- Reject amounts that are zero or negative.
    IF p_total <= 0 THEN
        SELECT 'El importe debe ser mayor que 0.' AS Mensaje;
    ELSE
        START TRANSACTION;

        INSERT INTO pago (
            fk_cliente,
            forma_pago,
            id_transaccion,
            fecha_pago,
            total
        )
        VALUES (
            p_codigo_cliente,
            p_forma_pago,
            p_id_transaccion,
            p_fecha_pago,
            p_total
        );

        COMMIT;

        SELECT 'Pago insertado correctamente.' AS Mensaje;
    END IF;
END //

DELIMITER ;

-- ------------------------------------------------------------
-- TEST CASES
-- Run these CALL statements individually.
-- Use a new id_transaccion for every successful insertion.
-- ------------------------------------------------------------

-- 1. Invalid amount: expected "El importe debe ser mayor que 0."
-- CALL sp_insertar_pago_simple(1, 'PayPal', 'TEST-1', '2026-12-01', -10);

-- 2. Invalid customer (foreign-key error): expected ROLLBACK message.
-- CALL sp_insertar_pago_simple(999999, 'PayPal', 'TEST-2', '2026-12-01', 150.00);

-- 3. Valid customer and positive amount: expected success message.
-- Customer 1: GoldFish Garden.
-- CALL sp_insertar_pago_simple(1, 'PayPal', 'TEST-4', '2026-12-01', 150.00);

-- Verify a successful test (replace TEST-4 if you used another transaction ID):
-- SELECT *
-- FROM pago
-- WHERE id_transaccion = 'TEST-4';
