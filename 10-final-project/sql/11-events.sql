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
