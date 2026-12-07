USE nomina;

DELIMITER //

DROP FUNCTION IF EXISTS nombre_resumido//

CREATE FUNCTION nombre_resumido(
    p_nombre VARCHAR(50),
    p_apellido VARCHAR(100)
)
RETURNS VARCHAR(152)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE resultado VARCHAR(152);

    SET resultado = UPPER(
        CONCAT(
            LEFT(p_nombre, 1),
            '. ',
            p_apellido
        )
    );

    RETURN resultado;
END //

DELIMITER ;

SHOW FUNCTION STATUS
WHERE Db = 'nomina'
AND Name = 'nombre_resumido';

SELECT nombre_resumido('Mustafa', 'Habibi');


SELECT
    pk_empleado,
    nombre_resumido(nombre, apellido) AS nombre_resumido,
    nombre,
    apellido
FROM empleado
ORDER BY apellido;

-- Ejercicio 2. Función: fx_bonos_mes
-- 1. Crea una función llamado fx_bonos_mes que reciba como parámetros:
-- un mes (entre 1 y 12), la fecha de nacimiento, la fecha de contratación y el
-- sueldo de un empleado.
-- o Si el empleado cumple años ese mes, entonces tendrá un bono de 500€
-- o Si el empleado cumple años en la empresa ese mes, entonces tendrá un bono
-- del 10% de su sueldo.
-- 2. Probar la función creando una consulta basada en la tabla empleado.
-- La consulta deberá mostrar el código del empleado, su nombre y apellidos
-- concatenados, el mes actual, el sueldo, la fecha de contratación y la de nacimiento
-- además del bono a cobrar y estar ordenada por el Bono de forma descendente.
-- 3. Guarda la consulta como una vista llamada vista_bonos_del_mes.



USE nomina;

-- =========================================
-- QUESTION 2: FUNCTION AND STORED PROCEDURE
-- fx_bonos_mes
-- =========================================

-- 1. Add the bono column to empleado

ALTER TABLE empleado
ADD COLUMN IF NOT EXISTS bono DECIMAL(10,2) DEFAULT 0;


-- 2. Create the Function: fx_bonos_mes

DELIMITER $$

DROP FUNCTION IF EXISTS fx_bonos_mes$$

CREATE FUNCTION fx_bonos_mes(
    p_mes INT,
    p_fecha_nacimiento DATE,
    p_fecha_contrato DATE,
    p_sueldo DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_bono DECIMAL(10,2) DEFAULT 0;

    -- Birthday bonus: 500 euros
    IF MONTH(p_fecha_nacimiento) = p_mes THEN
        SET v_bono = v_bono + 500;
    END IF;

    -- Work anniversary bonus: 10% of salary
    IF MONTH(p_fecha_contrato) = p_mes THEN
        SET v_bono = v_bono + (p_sueldo * 0.10);
    END IF;

    RETURN v_bono;
END$$

DELIMITER ;


-- 3. Test the Function

SELECT fx_bonos_mes(
    3,
    '1990-03-15',
    '2020-03-10',
    3000
) AS bono;


-- 4. Create the Stored Procedure:
-- sp_actualizar_bonos_mes

DROP PROCEDURE IF EXISTS sp_actualizar_bonos_mes;

CREATE PROCEDURE sp_actualizar_bonos_mes(IN p_mes INT)
MODIFIES SQL DATA
UPDATE empleado
SET bono = fx_bonos_mes(
    p_mes,
    fecha_nacimiento,
    fecha_contrato,
    sueldo
);


-- 5. Execute the Stored Procedure
-- Calculate bonuses for the current month

CALL sp_actualizar_bonos_mes(MONTH(CURDATE()));


-- 6. Verify the Results

SELECT
    pk_empleado,
    nombre,
    apellido,
    sueldo,
    fecha_nacimiento,
    fecha_contrato,
    bono
FROM empleado
ORDER BY bono DESC;


-- 7. Create the View:
-- vista_bonos_del_mes

CREATE OR REPLACE VIEW vista_bonos_del_mes AS
SELECT
    pk_empleado AS codigo_empleado,
    CONCAT(nombre, ' ', apellido) AS nombre_apellidos,
    MONTH(CURDATE()) AS mes_actual,
    sueldo,
    fecha_contrato,
    fecha_nacimiento,
    bono
FROM empleado;


-- 8. Test the View

SELECT *
FROM vista_bonos_del_mes
ORDER BY bono DESC;



-- 3. Guarda la consulta como una vista llamada vista_bonos_del_mes.
-- Utilizando la Base de Datos jardinería:
-- Ejercicio 3: Stored Procedure sp_mayor_limite_credito(IN lc)
-- Crea un Stored Procedure que devuelva el nombre de los clientes con un límite de Crédito
-- superior al argumento lc del Stored Procedure.


USE jardineria;

-- =========================================
-- QUESTION 3: STORED PROCEDURE
-- sp_mayor_limite_credito
-- =========================================

-- 1. Create the Stored Procedure

DROP PROCEDURE IF EXISTS sp_mayor_limite_credito;

CREATE PROCEDURE sp_mayor_limite_credito(
    IN lc DECIMAL(15,2)
)
SELECT nombre_cliente
FROM cliente
WHERE limite_credito > lc;

-- 2. Execute the Stored Procedure

CALL sp_mayor_limite_credito(30000);

-- 3. Verify the results

SELECT
    pk_cliente,
    nombre_cliente,
    limite_credito
FROM cliente
WHERE limite_credito > 30000
ORDER BY limite_credito DESC;
