-- Exercise 17: Tiered employee bonus calculation
-- Database: jardineria
-- Topics: Stored Procedures, CURSOR, NOT FOUND Handler, LOOP, IF

USE jardineria;

DROP PROCEDURE IF EXISTS sp_calcular_bonificaciones_empleados;

DELIMITER $$

CREATE PROCEDURE sp_calcular_bonificaciones_empleados()
BEGIN
    DECLARE v_fin INT DEFAULT 0;
    DECLARE v_codigo INT;
    DECLARE v_nombre VARCHAR(160);
    DECLARE v_total DECIMAL(15,2);
    DECLARE v_porcentaje DECIMAL(5,2);
    DECLARE v_importe DECIMAL(15,2);

    DECLARE cur_empleados CURSOR FOR
        SELECT
            e.pk_empleado,
            CONCAT(
                e.nombre, ' ',
                e.apellido1, ' ',
                COALESCE(e.apellido2, '')
            ),
            COALESCE(SUM(p.total), 0)
        FROM empleado AS e
        INNER JOIN cliente AS c
            ON e.pk_empleado = c.fk_representante_ventas
        INNER JOIN pago AS p
            ON c.pk_cliente = p.fk_cliente
        GROUP BY
            e.pk_empleado,
            e.nombre,
            e.apellido1,
            e.apellido2;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_fin = 1;

    CREATE TABLE IF NOT EXISTS bonificacion_empleados (
        codigo_empleado INT PRIMARY KEY,
        nombre_completo VARCHAR(160),
        total_cobrado DECIMAL(15,2),
        porcentaje_bono DECIMAL(5,2),
        importe_bono DECIMAL(15,2)
    );

    TRUNCATE TABLE bonificacion_empleados;

    OPEN cur_empleados;

    bucle: LOOP
        FETCH cur_empleados
        INTO v_codigo, v_nombre, v_total;

        IF v_fin = 1 THEN
            LEAVE bucle;
        END IF;

        IF v_total > 50000 THEN
            SET v_porcentaje = 5.00;
        ELSEIF v_total >= 20000 THEN
            SET v_porcentaje = 3.00;
        ELSE
            SET v_porcentaje = 1.00;
        END IF;

        SET v_importe = ROUND(
            v_total * (v_porcentaje / 100),
            2
        );

        INSERT INTO bonificacion_empleados (
            codigo_empleado,
            nombre_completo,
            total_cobrado,
            porcentaje_bono,
            importe_bono
        )
        VALUES (
            v_codigo,
            v_nombre,
            v_total,
            v_porcentaje,
            v_importe
        );
    END LOOP bucle;

    CLOSE cur_empleados;
END $$

DELIMITER ;

-- Run the procedure and display its results
CALL sp_calcular_bonificaciones_empleados();

SELECT
    codigo_empleado,
    nombre_completo,
    total_cobrado,
    porcentaje_bono,
    importe_bono
FROM bonificacion_empleados
ORDER BY codigo_empleado;
