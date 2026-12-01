-- Ejercicio 12. Operaciones de Conjunto 

-- 1. Crea la siguiente consulta de UNION con la tabla de cliente, empleado y oficina. 
-- La consulta deberá tener los siguientes campos: inicial, id, contacto, tipo, teléfono. 

--  El campo inicial será la inicial del apellido 
--  El campo id será el pk del cliente/empleado. Usa la función LPAD() para rellenar con ceros a la izquierda 
--  El campo contacto será la concatenación del nombre + el (los) apellidos 
--  El campo tipo será un valor literal que indique el tipo de contacto  “cliente” o “empleado”. 
--  El campo teléfono viene de la tabla cliente u oficina según el origen de datos. 

USE jardineria;

CREATE OR REPLACE VIEW vista_contactos AS

SELECT
    inicial,
    id,
    contacto,
    tipo,
    telefono
FROM (
    -- Customers
    SELECT
        LEFT(apellido_contacto, 1) AS inicial,
        LPAD(pk_cliente, 3, '0') AS id,
        CONCAT(nombre_contacto, ' ', apellido_contacto) AS contacto,
        'cliente' AS tipo,
        telefono,
        apellido_contacto AS apellido_orden
    FROM cliente

    UNION

    -- Employees
    SELECT
        LEFT(e.apellido1, 1) AS inicial,
        LPAD(e.pk_empleado, 3, '0') AS id,
        CONCAT(e.nombre, ' ', e.apellido1, ' ', e.apellido2) AS contacto,
        'empleado' AS tipo,
        o.telefono,
        CONCAT(e.apellido1, ' ', e.apellido2) AS apellido_orden
    FROM empleado AS e
    INNER JOIN oficina AS o
        ON e.fk_oficina = o.pk_oficina

) AS contactos

ORDER BY apellido_orden;


SELECT *
FROM vista_contactos;

-- 2. Usando el campo fk_cliente y una de las consultas de operaciones de conjunto (UNION,
-- INTERCEPT, EXCEPT), genera una lista de códigos de clientes que hayan hecho pedidos que
-- estén entregados y no tengan pagos. Guarda esta consulta como una vista con el
-- nombre clientes_morosos.

CREATE OR REPLACE VIEW clientes_morosos AS

SELECT 
    fk_cliente
FROM pedido
WHERE estado = 'Entregado'

EXCEPT

SELECT 
    fk_cliente
FROM pago; 


SELECT *
FROM clientes_morosos;

-- 3. Usa la vista clientes_morosos junto con un INNER JOIN para mostrar los datos de los
-- clientes sin pagos.

SELECT 
    c.*
FROM cliente AS c
INNER JOIN clientes_morosos AS cm
    ON c.pk_cliente = cm.fk_cliente;

-- 4. Repite los puntos 2 y 3 para tener la lista de clientes con pagos. Al generar la lista de
-- clientes que hayan pagado (equivalente al punto 3) indica la fecha del pago y el importe.

CREATE OR REPLACE VIEW clientes_con_pagos AS

SELECT 
    fk_cliente
FROM pedido
WHERE estado = 'Entregado'

INTERSECT

SELECT 
    fk_cliente
FROM pago; 

SELECT *
FROM clientes_con_pagos;

SELECT 
    c.*,
    p.fecha_pago,
    p.total
FROM cliente AS c
INNER JOIN clientes_con_pagos AS cp
    ON cp.fk_cliente = c.pk_cliente
INNER JOIN pago AS p
    ON cp.fk_cliente = p.fk_cliente;
