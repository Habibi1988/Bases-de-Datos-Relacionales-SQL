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
        SET v.estado_venta = 'Cancelada'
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
