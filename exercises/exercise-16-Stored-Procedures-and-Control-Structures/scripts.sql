
-- ============================================================
-- EXERCISE 16 - STORED PROCEDURES AND CONTROL STRUCTURES
-- Database: nomina / jardineria
-- ============================================================


-- ============================================================
-- QUESTION 1: EMPLOYEES BY DEPARTMENT
-- Stored Procedure: sp_empleados_departamento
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

Si el departamento no existe, devolver:
    'El departamento no existe'

Si no hay empleados en el departamento, devolver:
    'El departamento no tiene empleados'
*/

USE nomina;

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


-- TESTS: QUESTION 1

-- Test 1: Existing department with employees
CALL sp_empleados_departamento(1);

-- Test 2: Existing department without employees
CALL sp_empleados_departamento(8);

-- Test 3: Non-existent department
CALL sp_empleados_departamento(9999);


-- END OF QUESTION 1
-- ============================================================



-- ============================================================
-- QUESTION 2: STOCK CLASSIFICATION
-- Stored Procedure: sp_clasificar_stock_producto
-- Database: jardineria
-- Control Structure: IF / ELSEIF / ELSE
-- ============================================================

/*
ENUNCIADO:

Crear un Stored Procedure llamado
sp_clasificar_stock_producto.

Parámetros:
    - codigo_producto (IN)
    - estado_stock (OUT)

Clasificar el stock según las siguientes condiciones:

    cantidad_en_stock <= 0:
        'Sin stock'

    cantidad_en_stock entre 1 y 15:
        'Stock bajo'

    cantidad_en_stock > 15:
        'Stock disponible'

Si el producto no existe:
    'Producto no encontrado'
*/

USE jardineria;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_clasificar_stock_producto$$

CREATE PROCEDURE sp_clasificar_stock_producto(
    IN p_codigo_producto VARCHAR(15),
    OUT p_estado_stock VARCHAR(30)
)
READS SQL DATA
BEGIN

    DECLARE v_stock SMALLINT DEFAULT NULL;

    -- Retrieve the product stock

    SET v_stock = (
        SELECT cantidad_en_stock
        FROM producto
        WHERE pk_producto = p_codigo_producto
    );

    -- Classify the stock

    IF v_stock IS NULL THEN

        SET p_estado_stock = 'Producto no encontrado';

    ELSEIF v_stock <= 0 THEN

        SET p_estado_stock = 'Sin stock';

    ELSEIF v_stock <= 15 THEN

        SET p_estado_stock = 'Stock bajo';

    ELSE

        SET p_estado_stock = 'Stock disponible';

    END IF;

END$$

DELIMITER ;


-- TESTS: QUESTION 2

-- Test 1: Low stock
CALL sp_clasificar_stock_producto('11679', @estado);
SELECT @estado AS estado_stock;

-- Test 2: Available stock
CALL sp_clasificar_stock_producto('AR-001', @estado);
SELECT @estado AS estado_stock;

-- Test 3: Product not found
CALL sp_clasificar_stock_producto('NO_EXISTE', @estado);
SELECT @estado AS estado_stock;


-- END OF QUESTION 2
-- ============================================================



-- ============================================================
-- QUESTION 3: CUSTOMER PAYMENT VOLUME CATEGORIZATION
-- Stored Procedure: sp_evaluar_cliente_pagos
-- Database: jardineria
-- Control Structure: CASE
-- ============================================================

/*
ENUNCIADO:

Crear un Stored Procedure llamado sp_evaluar_cliente_pagos
que reciba el parámetro codigo_cliente y muestre un mensaje
(SELECT) con:

    - El nombre del cliente.
    - El total acumulado pagado en la tabla pago.
      Si no tiene pagos registrados, debe mostrar 0.
    - Su categoría según el importe total acumulado:

        Menor de 1000:
            'Cliente inicial'

        De 1000 a 10000 (inclusive):
            'Cliente habitual'

        Mayor de 10000:
            'Cliente VIP'

Utilizar una estructura CASE.

NOTAS:
    - Utilizar COALESCE con SUM para devolver 0 cuando no
      existan pagos registrados.
    - Utilizar IS NULL para comprobar si el cliente existe.
*/

USE jardineria;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_evaluar_cliente_pagos$$

CREATE PROCEDURE sp_evaluar_cliente_pagos(
    IN p_codigo_cliente INT
)
READS SQL DATA
BEGIN

    -- Declare local variables

    DECLARE v_cliente_encontrado INT DEFAULT NULL;
    DECLARE v_total_pagado DECIMAL(15,2) DEFAULT 0.00;

    -- Check whether the customer exists

    SET v_cliente_encontrado = (
        SELECT pk_cliente
        FROM cliente
        WHERE pk_cliente = p_codigo_cliente
    );

    IF v_cliente_encontrado IS NULL THEN

        SELECT 'El cliente no existe' AS mensaje;

    ELSE

        -- Calculate the total amount paid by the customer
        -- COALESCE returns 0.00 when SUM returns NULL

        SELECT COALESCE(SUM(total), 0.00)
        INTO v_total_pagado
        FROM pago
        WHERE fk_cliente = p_codigo_cliente;

        -- Display customer name, total payments and category

        SELECT
            c.nombre_cliente,
            v_total_pagado AS total_pagado,

            CASE
                WHEN v_total_pagado < 1000
                    THEN 'Cliente inicial'

                WHEN v_total_pagado <= 10000
                    THEN 'Cliente habitual'

                ELSE 'Cliente VIP'
            END AS categoria

        FROM cliente AS c
        WHERE c.pk_cliente = p_codigo_cliente;

    END IF;

END$$

DELIMITER ;


-- TESTS: QUESTION 3

-- Test 1: Customer without registered payments
CALL sp_evaluar_cliente_pagos(20);

-- Test 2: Customer with payments below 1000
CALL sp_evaluar_cliente_pagos(9);

-- Test 3: Customer with payments between 1000 and 10000
CALL sp_evaluar_cliente_pagos(13);

-- Test 4: Customer with payments above 10000
CALL sp_evaluar_cliente_pagos(3);

-- Test 5: Customer that does not exist
CALL sp_evaluar_cliente_pagos(9999);


-- END OF QUESTION 3
-- ============================================================



-- ============================================================
-- QUESTION 4: CALENDAR GENERATION USING REPEAT
-- Stored Procedure: sp_generar_fechas_sin_pedidos
-- Database: jardineria
-- Control Structure: REPEAT
-- ============================================================

/*
ENUNCIADO:

Crear un Stored Procedure llamado sp_generar_fechas_sin_pedidos
que reciba como parámetro de entrada anio y realice las
siguientes acciones:

1. Crear una tabla permanente de calendario llamada
   calendario_fechas con una columna fecha de tipo DATE
   como clave primaria.

2. Comprobar si existen registros en la tabla pedido
   correspondientes al año recibido.

3. Si hay pedidos en ese año, insertar todas las fechas
   desde el 1 de enero hasta el 31 de diciembre utilizando
   un bucle REPEAT ... UNTIL ... END REPEAT.

   Evitar duplicados mediante INSERT IGNORE.

4. Crear una tabla temporal fechas_sin_pedidos con:
   - fecha: las fechas de ese año sin pedidos.
   - dia_semana: nombre del día en español y minúsculas.

5. Si no hay pedidos en el año recibido, mostrar un mensaje.
*/

USE jardineria;

DELIMITER //

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos//

CREATE PROCEDURE sp_generar_fechas_sin_pedidos(
    IN p_anio INT
)
MODIFIES SQL DATA
BEGIN

    -- Declare local variables

    DECLARE v_hay_pedidos BOOLEAN DEFAULT FALSE;
    DECLARE v_fecha DATE;
    DECLARE v_fecha_fin DATE;

    -- 1. Create permanent calendar table

    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE PRIMARY KEY
    );

    -- 2. Check whether orders exist for the given year

    SELECT EXISTS (
        SELECT 1
        FROM pedido
        WHERE YEAR(fecha_pedido) = p_anio
    )
    INTO v_hay_pedidos;

    IF v_hay_pedidos THEN

        -- 3. Set the first and last dates of the year

        SET v_fecha = STR_TO_DATE(
            CONCAT(p_anio, '-01-01'), '%Y-%m-%d'
        );

        SET v_fecha_fin = STR_TO_DATE(
            CONCAT(p_anio, '-12-31'), '%Y-%m-%d'
        );

        -- 4. Generate calendar dates using REPEAT

        REPEAT

            -- INSERT IGNORE prevents duplicate dates

            INSERT IGNORE INTO calendario_fechas (fecha)
            VALUES (v_fecha);

            -- Move to the next day

            SET v_fecha = DATE_ADD(
                v_fecha, INTERVAL 1 DAY
            );

        UNTIL v_fecha > v_fecha_fin
        END REPEAT;

        -- 5. Replace the previous temporary table

        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        -- 6. Create temporary table with dates without orders

        CREATE TEMPORARY TABLE fechas_sin_pedidos AS

        SELECT
            c.fecha,

            -- Convert weekday number into Spanish weekday name

            ELT(
                WEEKDAY(c.fecha) + 1,
                'lunes',
                'martes',
                'miércoles',
                'jueves',
                'viernes',
                'sábado',
                'domingo'
            ) AS dia_semana

        FROM calendario_fechas AS c

        LEFT JOIN pedido AS p
            ON c.fecha = DATE(p.fecha_pedido)

        WHERE YEAR(c.fecha) = p_anio
          AND p.fecha_pedido IS NULL

        ORDER BY c.fecha;

        -- 7. Display dates without orders

        SELECT *
        FROM fechas_sin_pedidos
        ORDER BY fecha;

    ELSE

        -- 8. Display a message if no orders exist

        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        SELECT CONCAT(
            'No hay pedidos para el año ',
            p_anio
        ) AS mensaje;

    END IF;

END//

DELIMITER ;


-- TESTS: QUESTION 4

-- Test 1: Generate calendar and find dates without orders
-- Year 2009 has orders

CALL sp_generar_fechas_sin_pedidos(2009);

-- Test 2: Check calendar dates for 2009
-- Expected: 365 dates

SELECT
    COUNT(*) AS total_fechas,
    MIN(fecha) AS primera_fecha,
    MAX(fecha) AS ultima_fecha
FROM calendario_fechas
WHERE YEAR(fecha) = 2009;

-- Test 3: Count dates without orders
-- Expected: 324 dates

SELECT COUNT(*) AS dias_sin_pedidos
FROM fechas_sin_pedidos;

-- Test 4: Display all dates without orders

SELECT *
FROM fechas_sin_pedidos
ORDER BY fecha;

-- Test 5: Check a year without orders
-- Expected: No hay pedidos para el año 2010

CALL sp_generar_fechas_sin_pedidos(2010);


-- END OF QUESTION 4
-- ============================================================



-- ============================================================
-- QUESTION 5: CALENDAR GENERATION USING WHILE
-- Stored Procedure: sp_generar_fechas_sin_pedidos_while
-- Database: jardineria
-- Control Structure: WHILE
-- ============================================================

/*
ENUNCIADO:

Rehacer el procedimiento del ejercicio anterior usando un
bucle WHILE ... DO ... END WHILE en lugar de REPEAT,
manteniendo exactamente el resto de la lógica:

- Comprobar si existen pedidos para el año recibido.
- Crear la tabla permanente calendario_fechas.
- Evitar fechas duplicadas.
- Crear la tabla temporal fechas_sin_pedidos.
- Mostrar las fechas sin pedidos y el día de la semana
  en español y en minúsculas.
- Mostrar un mensaje si no hay pedidos.

Nombre del procedimiento:
sp_generar_fechas_sin_pedidos_while
*/

USE jardineria;

DELIMITER //

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos_while//

CREATE PROCEDURE sp_generar_fechas_sin_pedidos_while(
    IN p_anio INT
)
MODIFIES SQL DATA
BEGIN

    -- Declare local variables

    DECLARE v_hay_pedidos BOOLEAN DEFAULT FALSE;
    DECLARE v_fecha DATE;
    DECLARE v_fecha_fin DATE;

    -- 1. Create permanent calendar table

    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE PRIMARY KEY
    );

    -- 2. Check whether orders exist for the given year

    SELECT EXISTS (
        SELECT 1
        FROM pedido
        WHERE YEAR(fecha_pedido) = p_anio
    )
    INTO v_hay_pedidos;

    IF v_hay_pedidos THEN

        -- 3. Set the first and last dates of the year

        SET v_fecha = STR_TO_DATE(
            CONCAT(p_anio, '-01-01'), '%Y-%m-%d'
        );

        SET v_fecha_fin = STR_TO_DATE(
            CONCAT(p_anio, '-12-31'), '%Y-%m-%d'
        );

        -- 4. Generate calendar dates using WHILE

        WHILE v_fecha <= v_fecha_fin DO

            -- Insert date without creating duplicates

            INSERT IGNORE INTO calendario_fechas (fecha)
            VALUES (v_fecha);

            -- Move to the next day

            SET v_fecha = DATE_ADD(
                v_fecha, INTERVAL 1 DAY
            );

        END WHILE;

        -- 5. Replace the previous temporary table

        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        -- 6. Create temporary table with dates without orders

        CREATE TEMPORARY TABLE fechas_sin_pedidos AS

        SELECT
            c.fecha,

            -- Convert weekday number into Spanish weekday name

            ELT(
                WEEKDAY(c.fecha) + 1,
                'lunes',
                'martes',
                'miércoles',
                'jueves',
                'viernes',
                'sábado',
                'domingo'
            ) AS dia_semana

        FROM calendario_fechas AS c

        LEFT JOIN pedido AS p
            ON c.fecha = DATE(p.fecha_pedido)

        WHERE YEAR(c.fecha) = p_anio
          AND p.fecha_pedido IS NULL

        ORDER BY c.fecha;

        -- 7. Display dates without orders

        SELECT *
        FROM fechas_sin_pedidos
        ORDER BY fecha;

    ELSE

        -- 8. Display a message if no orders exist

        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        SELECT CONCAT(
            'No hay pedidos para el año ',
            p_anio
        ) AS mensaje;

    END IF;

END//

DELIMITER ;


-- TESTS: QUESTION 5

-- Test 1: Generate calendar and find dates without orders

CALL sp_generar_fechas_sin_pedidos_while(2009);

-- Test 2: Check calendar dates for 2009
-- Expected: 365 dates

SELECT
    COUNT(*) AS total_fechas,
    MIN(fecha) AS primera_fecha,
    MAX(fecha) AS ultima_fecha
FROM calendario_fechas
WHERE YEAR(fecha) = 2009;

-- Test 3: Count dates without orders
-- Expected: 324 dates

SELECT COUNT(*) AS dias_sin_pedidos
FROM fechas_sin_pedidos;

-- Test 4: Display dates without orders

SELECT *
FROM fechas_sin_pedidos
ORDER BY fecha;

-- Test 5: Check a year without orders
-- Expected: No hay pedidos para el año 2010

CALL sp_generar_fechas_sin_pedidos_while(2010);


-- END OF QUESTION 5
-- ============================================================



-- ============================================================
-- QUESTION 6: CALENDAR GENERATION USING LOOP
-- Stored Procedure: sp_generar_fechas_sin_pedidos_loop
-- Database: jardineria
-- Control Structure: LOOP
-- ============================================================

/*
ENUNCIADO:

Rehacer el procedimiento del ejercicio anterior utilizando
un bucle LOOP, con una etiqueta y la sentencia LEAVE para
salir al superar el 31 de diciembre.

Mantener el resto de la lógica y la salida esperada.

Nombre del procedimiento:
sp_generar_fechas_sin_pedidos_loop
*/

USE jardineria;

DELIMITER //

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos_loop//

CREATE PROCEDURE sp_generar_fechas_sin_pedidos_loop(
    IN p_anio INT
)
MODIFIES SQL DATA
BEGIN

    -- Declare local variables

    DECLARE v_hay_pedidos BOOLEAN DEFAULT FALSE;
    DECLARE v_fecha DATE;
    DECLARE v_fecha_fin DATE;

    -- 1. Create permanent calendar table

    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE PRIMARY KEY
    );

    -- 2. Check whether orders exist for the given year

    SELECT EXISTS (
        SELECT 1
        FROM pedido
        WHERE YEAR(fecha_pedido) = p_anio
    )
    INTO v_hay_pedidos;

    IF v_hay_pedidos THEN

        -- 3. Set the first and last dates of the year

        SET v_fecha = STR_TO_DATE(
            CONCAT(p_anio, '-01-01'), '%Y-%m-%d'
        );

        SET v_fecha_fin = STR_TO_DATE(
            CONCAT(p_anio, '-12-31'), '%Y-%m-%d'
        );

        -- 4. Generate calendar dates using LOOP
        -- LEAVE exits when the date passes December 31

        bucle_fechas: LOOP

            IF v_fecha > v_fecha_fin THEN
                LEAVE bucle_fechas;
            END IF;

            -- Insert date without creating duplicates

            INSERT IGNORE INTO calendario_fechas (fecha)
            VALUES (v_fecha);

            -- Move to the next day

            SET v_fecha = DATE_ADD(
                v_fecha, INTERVAL 1 DAY
            );

        END LOOP bucle_fechas;

        -- 5. Replace the previous temporary table

        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        -- 6. Create temporary table with dates without orders

        CREATE TEMPORARY TABLE fechas_sin_pedidos AS

        SELECT
            c.fecha,

            -- Convert weekday number into Spanish weekday name

            ELT(
                WEEKDAY(c.fecha) + 1,
                'lunes',
                'martes',
                'miércoles',
                'jueves',
                'viernes',
                'sábado',
                'domingo'
            ) AS dia_semana

        FROM calendario_fechas AS c

        LEFT JOIN pedido AS p
            ON c.fecha = DATE(p.fecha_pedido)

        WHERE YEAR(c.fecha) = p_anio
          AND p.fecha_pedido IS NULL

        ORDER BY c.fecha;

        -- 7. Display dates without orders

        SELECT *
        FROM fechas_sin_pedidos
        ORDER BY fecha;

    ELSE

        -- 8. Display a message if no orders exist

        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        SELECT CONCAT(
            'No hay pedidos para el año ',
            p_anio
        ) AS mensaje;

    END IF;

END//

DELIMITER ;


-- TESTS: QUESTION 6

-- Test 1: Generate calendar and find dates without orders

CALL sp_generar_fechas_sin_pedidos_loop(2009);

-- Test 2: Check calendar dates for 2009
-- Expected: 365 dates

SELECT
    COUNT(*) AS total_fechas,
    MIN(fecha) AS primera_fecha,
    MAX(fecha) AS ultima_fecha
FROM calendario_fechas
WHERE YEAR(fecha) = 2009;

-- Test 3: Count dates without orders
-- Expected: 324 dates

SELECT COUNT(*) AS dias_sin_pedidos
FROM fechas_sin_pedidos;

-- Test 4: Display dates without orders

SELECT *
FROM fechas_sin_pedidos
ORDER BY fecha;

-- Test 5: Check a year without orders
-- Expected: No hay pedidos para el año 2010

CALL sp_generar_fechas_sin_pedidos_loop(2010);


-- END OF QUESTION 6
-- ============================================================


-- ============================================================
-- END OF EXERCISE 16
-- ============================================================
