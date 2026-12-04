
-- ============================================================
-- EXERCISE 16 - STORED PROCEDURES
-- QUESTION 1: sp_empleados_departamento
-- Database: nomina
-- ============================================================

/*
ENUNCIADO:

Utilizando la Base de Datos nomina:

Crear un Stored Procedure al cual se le envíe como parámetro
de entrada el pk_departamento y que devuelva los empleados
que trabajan en el mismo.

Campos a devolver:
    - pk_empleado
    - nombre_completo
    - fk_departamento
    - nombre_departamento

Si el departamento no existe, devolver el mensaje:
    'El departamento no existe'

Si no hay empleados en el departamento, devolver el mensaje:
    'El departamento no tiene empleados'


SOLUCIÓN:

1. Comprobar si el departamento existe en la tabla departamento.
2. Comprobar si existen empleados asociados a ese departamento.
3. Si se cumplen ambas condiciones, devolver los datos de
   los empleados mediante INNER JOIN.
*/

USE nomina;

-- ============================================================
-- 1. CREATE STORED PROCEDURE
-- ============================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_empleados_departamento$$

CREATE PROCEDURE sp_empleados_departamento(
    IN p_pk_departamento INT
)
READS SQL DATA
BEGIN

    -- Check whether the department exists

    IF NOT EXISTS (
        SELECT 1
        FROM departamento
        WHERE pk_departamento = p_pk_departamento
    ) THEN

        SELECT 'El departamento no existe' AS mensaje;

    -- Check whether the department has employees

    ELSEIF NOT EXISTS (
        SELECT 1
        FROM empleado
        WHERE fk_departamento = p_pk_departamento
    ) THEN

        SELECT 'El departamento no tiene empleados' AS mensaje;

    -- Return employees and department information

    ELSE

        SELECT
            e.pk_empleado,
            CONCAT(e.nombre, ' ', e.apellido) AS nombre_completo,
            e.fk_departamento,
            d.departamento AS nombre_departamento
        FROM empleado AS e
        INNER JOIN departamento AS d
            ON e.fk_departamento = d.pk_departamento
        WHERE e.fk_departamento = p_pk_departamento;

    END IF;

END$$

DELIMITER ;

-- ============================================================
-- 2. TEST THE STORED PROCEDURE
-- ============================================================

-- Test 1: Existing department with employees
-- Expected: List of employees belonging to department 1
CALL sp_empleados_departamento(1);

-- Test 2: Existing department without employees
-- Expected: 'El departamento no tiene empleados'
CALL sp_empleados_departamento(8);

-- Test 3: Non-existent department
-- Expected: 'El departamento no existe'
CALL sp_empleados_departamento(9999);

-- ============================================================
-- END OF QUESTION 1
-- ============================================================
