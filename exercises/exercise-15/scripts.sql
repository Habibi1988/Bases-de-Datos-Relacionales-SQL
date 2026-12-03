USE nomina;

DELIMITER //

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


SELECT 
    MONTH(fecha_nacimiento)
    FROM empleado;










