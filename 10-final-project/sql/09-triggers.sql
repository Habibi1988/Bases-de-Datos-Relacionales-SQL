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
