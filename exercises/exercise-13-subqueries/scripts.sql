-- Ejercicio 13. Subconsultas

-- Usando la Base de Datos jardineria:
-- Subconsultas con operadores básicos de comparación

-- 1. Devuelve el nombre del cliente con mayor límite de crédito.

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




















