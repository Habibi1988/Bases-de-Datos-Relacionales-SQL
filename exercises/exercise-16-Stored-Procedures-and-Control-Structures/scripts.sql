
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

-- END OF QUESTION 1




USE jardineria;

-- ============================================
Question 2
-- Stored Procedure: sp_clasificar_stock_producto
-- ============================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_clasificar_stock_producto$$

CREATE PROCEDURE sp_clasificar_stock_producto(
    IN p_codigo_producto VARCHAR(15),
    OUT p_estado_stock VARCHAR(30)
)
READS SQL DATA
BEGIN
    DECLARE v_stock SMALLINT DEFAULT NULL;

    SET v_stock = (
        SELECT cantidad_en_stock
        FROM producto
        WHERE pk_producto = p_codigo_producto
    );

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

-- ============================================
-- TEST 1: Stock bajo
-- ============================================

CALL sp_clasificar_stock_producto('11679', @estado);
SELECT @estado AS estado_stock;

-- ============================================
-- TEST 2: Stock disponible
-- ============================================

CALL sp_clasificar_stock_producto('AR-001', @estado);
SELECT @estado AS estado_stock;

-- ============================================
-- TEST 3: Producto no encontrado
-- ============================================

CALL sp_clasificar_stock_producto('NO_EXISTE', @estado);
SELECT @estado AS estado_stock;

-- END OF QUESTION 2


-- ============================================================
-- QUESTION 3: CUSTOMER PAYMENT VOLUME CATEGORIZATION (CASE)
-- Database: jardineria
-- ============================================================

/*
ENUNCIADO:

Crea un Stored Procedure llamado sp_evaluar_cliente_pagos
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

Utiliza una estructura CASE para asignar la categoría.

NOTAS:
- Utilizar COALESCE con SUM para devolver 0 cuando no
  existan pagos registrados.
- Utilizar IS NULL para comprobar si el cliente existe.
*/


-- ============================================================
-- 1. SELECT DATABASE
-- ============================================================

USE jardineria;


-- ============================================================
-- 2. CREATE STORED PROCEDURE
-- ============================================================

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


-- ============================================================
-- 3. TEST STORED PROCEDURE
-- ============================================================

-- Test 1: Customer without registered payments
-- Expected category: Cliente inicial
CALL sp_evaluar_cliente_pagos(20);


-- Test 2: Customer with payments below 1000
-- Expected category: Cliente inicial
CALL sp_evaluar_cliente_pagos(9);


-- Test 3: Customer with payments between 1000 and 10000
-- Expected category: Cliente habitual
CALL sp_evaluar_cliente_pagos(13);


-- Test 4: Customer with payments above 10000
-- Expected category: Cliente VIP
CALL sp_evaluar_cliente_pagos(3);


-- Test 5: Customer that does not exist
-- Expected message: El cliente no existe
CALL sp_evaluar_cliente_pagos(9999);

-- END OF QUESTION 3


