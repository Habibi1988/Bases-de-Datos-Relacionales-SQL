-- Ejercicio 11. Consultas de Datos Agrupados 

-- Referencias: 
-- SQL COUNT(), AVG() y SUM() 
-- SQL MIN() y MAX() 
-- SQL GROUP BY o SQL ORDER BY  
-- SQL HAVING  

-- 1. Calcula el número total de empleados que hay en la tabla empleado. 

USE nomina;

SELECT COUNT(*) AS total_empleados
FROM empleado;

-- 2. Calcula el número total de departamentos que hay en la tabla departamento. 

SELECT COUNT(*)
FROM departamento;

-- 3. Calcula la media de sueldo de todos los empleados. 

SELECT AVG(sueldo) AS media_sueldo
FROM empleado;

-- 4. Indica quién es el empleado más joven. 

SELECT 
    nombre,
    apellido,
    fecha_nacimiento
FROM empleado
WHERE fecha_nacimiento = (
    SELECT MAX(fecha_nacimiento)
    FROM empleado
);

-- 5. Indica quién es el empleado menos joven. 

SELECT 
    nombre,
    apellido,
    fecha_nacimiento
FROM empleado
WHERE fecha_nacimiento = (
    SELECT MIN(fecha_nacimiento)
    FROM empleado
);


-- 6. Calcula el número total de empleados por estado civil. 

SELECT
    estado_civil,
    COUNT(*) AS total_empleados
FROM empleado
GROUP BY estado_civil;

-- 7. Muestra el número de empleados que han ingresado cada año a la empresa 

SELECT 
    YEAR(fecha_contrato) AS ano_ingreso,
    COUNT(*) As total_empleado
FROM empleado
GROUP BY fecha_contrato
ORDER BY ano_ingreso;

-- 8. Lista el nombre y el precio del producto más caro. 

USE jardineria;

SELECT
    nombre,
    precio_venta
FROM producto
WHERE precio_venta = (
    SELECT MAX(precio_venta)
    FROM producto
);

USE nomina;

-- 9. Calcula la suma de los salarios de los empleados por departamento. 

SELECT 
    fk_departamento,
    SUM(sueldo) AS suma_salarios
FROM empleado
GROUP BY fk_departamento;

-- 10. Calcula la suma de los salarios de los empleados por sexo. 

SELECT
    sexo,
    SUM(sueldo) AS suma_sexo
FROM empleado
GROUP BY sexo;


-- 11. Calcula el número de empleados que son Asistentes. 
SELECT
    COUNT(*) AS total_asistentes
FROM empleado AS e
INNER JOIN cargo AS c
    ON c.pk_cargo = e.fk_cargo
WHERE c.cargo = 'Asistente';


-- 12. Calcula la media de hijos de los empleados por sexo y estado civil 

SELECT 
    sexo,
    estado_civil,
    AVG(hijos) AS media_hijos
FROM empleado
GROUP BY estado_civil, sexo;

-- 13. Calcula el sueldo más bajo de los Analistas. 

SELECT 
    MIN(sueldo) AS sueldo_mas_bajo_analistas
FROM empleado AS e
INNER JOIN cargo AS c
    ON c.pk_cargo = e.fk_cargo
WHERE c.cargo = 'Analista';

-- 14. Calcula el sueldo más alto de los Analistas. 
SELECT 
    MAX(sueldo) AS sueldo_mas_alto_analistas
FROM empleado AS e
INNER JOIN cargo AS c
    ON e.fk_cargo = c.pk_cargo
WHERE c.cargo = 'Analista';

-- 15. Muestra el sueldo máximo, sueldo mínimo, sueldo promedio y el número total de empleados por cargo.

SELECT 
    MAX(e.sueldo) AS max_promedio,
    MIN(e.sueldo) AS min_promedio,
    AVG(e.sueldo) AS sueldo_promedio,
    COUNT(*) AS total_empleado,
    c.cargo
FROM empleado AS e
INNER JOIN cargo AS c
    ON e.fk_cargo = c.pk_cargo
GROUP BY c.cargo;


-- 16. Muestra el sueldo máximo, sueldo mínimo, sueldo promedio y el número total de empleados por departamento,
-- ordenando de forma descendente por el sueldo promedio. 
SELECT
    max(e.sueldo) AS max_sueldo,
    MIN(e.sueldo) AS min_sueldo,
    AVG(e.sueldo) AS media_sueldo,
    COUNT(*) AS numero_total_empleado,
    d.departamento
FROM empleado AS e
INNER JOIN departamento AS d
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento
ORDER BY media_sueldo DESC;


-- 17. Muestra la edad máxima, edad mínima, edad promedio y 
-- el número total de empleados de los departamentos que tienen una edad promedio superior a los 45 años. 
SELECT 
    MAX( TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())),
    MIN( TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())),
    AVG( TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())),
    COUNT(*) AS numero_total_empleados,
    d.departamento
FROM empleado AS e
INNER JOIN departamento AS d
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento
HAVING AVG( TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())) > 45;


-- 18. Calcula el número de empleados que tienen un sueldo mayor o igual a 1800€. 

SELECT 
    COUNT(*) AS numero_empleado
FROM empleado
WHERE sueldo >= 1800;

-- 19. Calcula el número de empleados que tienen una edad menor o igual a 28 años. 
SELECT 
    COUNT(*) AS numero_empleado
FROM empleado
WHERE (TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())) <= 28;

-- 20. Lista los nombres de los departamentos cuyos empleados tienen una edad promedio mayor o igual a 35 años. 

SELECT 
    d.departamento
FROM departamento AS d
INNER JOIN empleado AS e
    ON e.fk_departamento = d.pk_departamento
GROUP BY departamento
HAVING AVG(TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())) >= 35;

-- 21. Devuelve un listado con los nombres de los cargos que tienen 5 o más empleados. 

SELECT 
    c.cargo
FROM cargo AS c
INNER JOIN empleado AS e
    ON c.pk_cargo = e.fk_cargo
GROUP BY c.cargo
HAVING COUNT(*) >= 5;

-- 22. Devuelve un listado con los nombres de los departamentos donde el promedio de edad sea superior 40 años. 

SELECT 
    d.departamento
FROM departamento AS d
INNER JOIN empleado AS e
    ON d.pk_departamento = e.fk_departamento
GROUP BY departamento
HAVING AVG(TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())) > 40;

-- 23. Muestra el número total de empleados que tiene cada departamento. 
-- El listado también debe incluir los departamentos que no tienen ningún empleado. 
-- El resultado mostrará dos columnas, una con el nombre del departamento y otra con el número de empleados que tiene. 
-- Ordena el resultado descendentemente por el número de empleados. 

SELECT 
    d.departamento,
    COUNT(e.pk_empleado) AS numero_total_empleados
FROM departamento AS d
LEFT JOIN empleado AS e
    ON e.fk_departamento = d.pk_departamento
GROUP BY d.pk_departamento, d.departamento
ORDER BY numero_total_empleados DESC;

-- 24. Explica las diferencias entre las cláusulas WHERE y HAVING, y cuándo utilizar cada una de ellas. 

-- La cláusula WHERE filtra filas individuales antes de agrupar los datos, mientras que HAVING filtra los grupos después de aplicar GROUP BY.




































































