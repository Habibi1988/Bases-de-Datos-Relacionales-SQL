-- Ejercicio 13. Subconsultas

-- Usando la Base de Datos jardineria:
-- Subconsultas con operadores básicos de comparación

-- 1. Devuelve el nombre del cliente con mayor límite de crédito.

USE jardineria;
select 
    MAX(limite_credito)
FROM cliente;

SELECT
    nombre_cliente
FROM cliente
WHERE limite_credito = (
    select 
    MAX(limite_credito)
    FROM cliente
);

-- 2. Devuelve el nombre del producto que tenga el precio de venta más caro.

SELECT 
    MAX(precio_venta)
FROM producto;

SELECT 
    nombre
FROM producto
WHERE precio_venta = (
    SELECT 
    MAX(precio_venta)
FROM producto
);

-- 3. Devuelve el nombre del producto del que se han vendido más unidades. (Tenga en
-- cuenta que tendrá que calcular cuál es el número total de unidades que se han
-- vendido de cada producto a partir de los datos de la tabla detalle_pedido)

SELECT
    fk_producto,
    SUM(cantidad) AS total_ventido
FROM detalle_pedido
GROUP BY fk_producto;


SELECT 
    MAX(total_vendido)
FROM (
    SELECT
        fk_producto,
        SUM(cantidad) AS total_vendido
    FROM detalle_pedido
    GROUP BY fk_producto
) AS ventas;


SELECT 
    fk_producto
FROM detalle_pedido
GROUP BY fk_producto
HAVING SUM(cantidad) = (
    SELECT 
        MAX(total_vendido)
    FROM (
        SELECT
            fk_producto,
            SUM(cantidad) AS total_vendido
        FROM detalle_pedido
        GROUP BY fk_producto
    ) AS ventas
);

SELECT 
    nombre
FROM producto
WHERE pk_producto IN (
    SELECT 
        fk_producto
    FROM detalle_pedido
    GROUP BY fk_producto
    HAVING SUM(cantidad) = (
        SELECT 
            MAX(total_vendido)
        FROM (
            SELECT
                fk_producto,
                SUM(cantidad) AS total_vendido
            FROM detalle_pedido
            GROUP BY fk_producto
        ) AS ventas
    )
);

-- 4. Los clientes cuyo límite de crédito sea mayor que los pagos que haya realizado.
-- (Sin utilizar INNER JOIN).

SELECT 
    MAX(limite_credito)
FROM cliente AS c
WHERE c.limite_credito;

SELECT 
    fk_cliente,
    SUM(total) AS total_pagado
FROM pago
GROUP BY fk_cliente;

SELECT 
    c.nombre_cliente
FROM cliente AS c
WHERE c.limite_credito > (
    SELECT
        SUM(p.total) AS total_pagado
    FROM pago AS p
    WHERE p.fk_cliente = c.pk_cliente
);

-- 5. Devuelve el producto que más unidades tiene en stock.

SELECT
    MAX(cantidad_en_stock)
FROM producto;

SELECT
    nombre,
    pk_producto
FROM producto
WHERE cantidad_en_stock = (
    SELECT
    MAX(cantidad_en_stock)
FROM producto

);

-- 6. Devuelve el producto que menos unidades tiene en stock.

SELECT 
    MIN(cantidad_en_stock)
FROM producto;

SELECT 
    nombre,
    pk_producto
FROM producto
WHERE cantidad_en_stock = (
    SELECT 
    MIN(cantidad_en_stock)
FROM producto
);
 -- 7. Devuelve el nombre, los apellidos y el email de los empleados que están a cargo
-- de Alberto Soria.

SELECT 
    pk_empleado
FROM empleado
WHERE nombre = 'Alberto' 
AND apellido1 = 'Soria';

SELECT 
    nombre,
    apellido1,
    apellido2,
    email
FROM empleado
WHERE fk_jefe = (
    SELECT 
        pk_empleado
    FROM empleado
    WHERE nombre = 'Alberto' 
        AND apellido1 = 'Soria'
 );

-- Subconsultas con ALL y ANY
-- 8. Devuelve el nombre del cliente con mayor límite de crédito.

SELECT
    nombre_cliente
FROM cliente
WHERE limite_credito >= ALL (
    SELECT
        limite_credito
    FROM cliente
);

-- 9. Devuelve el nombre del producto que tenga el precio de venta más caro.

SELECT 
    nombre
FROM producto
WHERE precio_venta >= ALL (
    SELECT 
        precio_venta
    FROM producto
);

-- 10.Devuelve el producto que menos unidades tiene en stock.

SELECT 
    nombre
FROM producto
WHERE cantidad_en_stock <= ALL (
    SELECT
        cantidad_en_stock
    FROM producto
);

-- Subconsultas con IN y NOT IN
-- 11. Devuelve el nombre, apellido1 y cargo de los empleados que no representen a ningún cliente.

SELECT 
    nombre,
    apellido1,
    puesto
FROM empleado
WHERE pk_empleado NOT IN (
    SELECT fk_representante_ventas
    FROM cliente
);

-- 12. Devuelve un listado que muestre solamente los clientes que no han realizado ningún pago.

SELECT 
    nombre_cliente
FROM cliente
WHERE pk_cliente NOT IN (
    SELECT fk_cliente
    FROM pago
);


-- 13. Devuelve un listado que muestre solamente los clientes que sí han realizado algún pago.

SELECT nombre_cliente
FROM cliente
WHERE pk_cliente IN (
    SELECT fk_cliente
    FROM pago
);


-- 14.Devuelve un listado de los productos que nunca han aparecido en un pedido.

SELECT 
    nombre
FROM producto
WHERE pk_producto NOT IN (
    SELECT fk_producto
    FROM detalle_pedido
);

-- 15.Devuelve el nombre, apellidos, puesto y teléfono de la oficina de aquellos
-- empleados que no sean representante de ventas de ningún cliente.

SELECT 
    e.nombre,
    e.apellido1,
    e.apellido2,
    e.puesto,
    o.telefono
FROM empleado AS e
INNER JOIN oficina AS o
    ON o.pk_oficina = e.fk_oficina
WHERE e.pk_empleado NOT IN (
    SELECT fk_representante_ventas 
    FROM cliente
);

-- 16. Devuelve las oficinas donde no trabajan ninguno de los empleados que hayan
-- sido los representantes de ventas de algún cliente que haya realizado la compra
-- de algún producto de la gama Frutales.


SELECT
    pk_oficina
FROM oficina
WHERE pk_oficina NOT IN (
    SELECT fk_oficina
    FROM empleado
    WHERE pk_empleado IN (
        SELECT fk_representante_ventas
        FROM cliente
        WHERE pk_cliente IN (
            SELECT fk_cliente
            FROM pedido
            WHERE pk_pedido IN (
                SELECT fk_pedido
                FROM detalle_pedido
                WHERE fk_producto IN (
                    SELECT pk_producto
                    FROM producto
                    WHERE fk_gama = (
                        SELECT pk_gama
                        FROM gama_producto
                        WHERE gama = 'Frutales'
                    )
                )
            )
        )
    )
);


-- 17. Devuelve un listado con los clientes que han realizado algún pedido pero no han 
-- realizado ningún pago.

SELECT 
    pk_cliente,
    nombre_cliente
FROM cliente
WHERE pk_cliente IN(
    SELECT fk_cliente
    FROM pedido
    
)
AND pk_cliente NOT IN (
    SELECT fk_cliente
FROM pago
);

-- Subconsultas con EXISTS y NOT EXISTS
-- 18.Devuelve un listado que muestre solamente los clientes que no han realizado
-- ningún pago.

SELECT 
    c.pk_cliente,
    c.nombre_cliente
FROM cliente AS c
WHERE NOT EXISTS (
    SELECT 1 
    FROM pago AS p
    WHERE p.fk_cliente = c.pk_cliente
);

-- 19. Devuelve un listado que muestre solamente los clientes que sí han realizado algún pago.
SELECT 
    c.pk_cliente,
    c.nombre_cliente
FROM cliente AS c
WHERE EXISTS (
    SELECT 1 
    FROM pago AS p
    WHERE p.fk_cliente = c.pk_cliente
);

-- 20.Devuelve un listado de los productos que nunca han aparecido en un pedido.

SELECT 
    p.pk_producto,
    p.nombre
FROM producto AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM detalle_pedido AS d
    WHERE p.pk_producto = d.fk_producto

);

-- 21. Devuelve un listado de los productos que han aparecido en un pedido alguna vez.
SELECT 
    p.pk_producto,
    p.nombre
FROM producto AS p
WHERE EXISTS (
    SELECT 1 
    FROM detalle_pedido AS d
    WHERE p.pk_producto = d.fk_producto
);

-- Common Table Expressions (WITH)
-- 22.Elige dos subconsultas que se encuentren en la cláusula FROM y reescribelas
-- utilizando la sintaxis moderna (con una CTE).

WITH ventas AS (
    SELECT
        fk_producto,
        SUM(cantidad) AS total_vendido
    FROM detalle_pedido
    GROUP BY fk_producto
)
SELECT
    MAX(total_vendido) AS max_unidades_vendidas
FROM ventas;



WITH ventas AS (
    SELECT
        fk_producto,
        SUM(cantidad) AS total_vendido
    FROM detalle_pedido
    GROUP BY fk_producto
)
SELECT
    p.pk_producto,
    p.nombre,
    v.total_vendido
FROM producto AS p
INNER JOIN ventas AS v
    ON p.pk_producto = v.fk_producto;
