-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4
-- File: 13-advanced-queries.sql
-- Purpose: Extend the analytical query portfolio with
--          additional techniques covered in IFCD47.
--
-- Read-only against permanent project tables. It changes
-- only session variables and one temporary table.
-- Run after scripts 01-05.
-- =====================================================

USE tienda_moda_omnicanal;

-- QUERY 18. Correlated subquery: products above their category average.
SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria, p.precio_base
FROM PRODUCTOS AS p
INNER JOIN SUBCATEGORIAS AS sc ON p.fk_subcategoria = sc.pk_subcategoria
INNER JOIN CATEGORIAS AS c ON sc.fk_categoria = c.pk_categoria
WHERE p.precio_base > (
    SELECT AVG(p2.precio_base)
    FROM PRODUCTOS AS p2
    INNER JOIN SUBCATEGORIAS AS sc2 ON p2.fk_subcategoria = sc2.pk_subcategoria
    WHERE sc2.fk_categoria = sc.fk_categoria
)
ORDER BY c.nombre_categoria, p.precio_base DESC;


-- QUERY 19. EXISTS: products with at least one variant in positive stock.
SELECT p.pk_producto, p.nombre_producto
FROM PRODUCTOS AS p
WHERE EXISTS (
    SELECT 1
    FROM VARIANTES_PRODUCTO AS vp
    INNER JOIN INVENTARIO AS i ON i.fk_variante = vp.pk_variante
    WHERE vp.fk_producto = p.pk_producto
      AND i.cantidad_disponible > 0
)
ORDER BY p.pk_producto
LIMIT 100;


-- QUERY 20. NOT EXISTS: products never included in a sale detail.
SELECT p.pk_producto, p.nombre_producto
FROM PRODUCTOS AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM VARIANTES_PRODUCTO AS vp
    INNER JOIN DETALLE_VENTA AS dv ON dv.fk_variante = vp.pk_variante
    WHERE vp.fk_producto = p.pk_producto
)
ORDER BY p.pk_producto;


-- QUERY 21. IN: products belonging to selected categories.
SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria
FROM PRODUCTOS AS p
INNER JOIN SUBCATEGORIAS AS sc ON p.fk_subcategoria = sc.pk_subcategoria
INNER JOIN CATEGORIAS AS c ON sc.fk_categoria = c.pk_categoria
WHERE c.nombre_categoria IN ('Ropa', 'Calzado')
ORDER BY c.nombre_categoria, p.nombre_producto
LIMIT 100;


-- QUERY 22. INTERSECT: customers with completed sales through both channels.
-- INTERSECT is supported by MySQL 8.4 (from MySQL 8.0.31).
SELECT fk_cliente AS pk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
  AND estado_venta = 'Completada'
  AND canal_venta = 'Online'
INTERSECT
SELECT fk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
  AND estado_venta = 'Completada'
  AND canal_venta = 'Tienda';


-- QUERY 23. EXCEPT: customers with sales but without completed sales.
SELECT fk_cliente AS pk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
EXCEPT
SELECT fk_cliente
FROM VENTAS
WHERE fk_cliente IS NOT NULL
  AND estado_venta = 'Completada';


-- QUERY 24. ANY and ALL: compare prices with category averages.
SELECT p.pk_producto, p.nombre_producto, p.precio_base
FROM PRODUCTOS AS p
WHERE p.precio_base > ANY (
    SELECT AVG(p2.precio_base)
    FROM PRODUCTOS AS p2
    INNER JOIN SUBCATEGORIAS AS sc2 ON p2.fk_subcategoria = sc2.pk_subcategoria
    GROUP BY sc2.fk_categoria
)
ORDER BY p.precio_base DESC
LIMIT 50;

SELECT p.pk_producto, p.nombre_producto, p.precio_base
FROM PRODUCTOS AS p
WHERE p.precio_base > ALL (
    SELECT AVG(p2.precio_base)
    FROM PRODUCTOS AS p2
    INNER JOIN SUBCATEGORIAS AS sc2 ON p2.fk_subcategoria = sc2.pk_subcategoria
    GROUP BY sc2.fk_categoria
)
ORDER BY p.precio_base DESC;


-- QUERY 25. DENSE_RANK: rank products by price within each category.
WITH productos_clasificados AS (
    SELECT
        p.pk_producto,
        p.nombre_producto,
        c.nombre_categoria,
        p.precio_base,
        DENSE_RANK() OVER (
            PARTITION BY c.pk_categoria
            ORDER BY p.precio_base DESC
        ) AS posicion_precio
    FROM PRODUCTOS AS p
    INNER JOIN SUBCATEGORIAS AS sc ON p.fk_subcategoria = sc.pk_subcategoria
    INNER JOIN CATEGORIAS AS c ON sc.fk_categoria = c.pk_categoria
)
SELECT *
FROM productos_clasificados
WHERE posicion_precio <= 10
ORDER BY nombre_categoria, posicion_precio, nombre_producto;


-- QUERY 26. LAG and LEAD: compare monthly revenue with adjacent months.
WITH ingresos_mensuales AS (
    SELECT DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo, SUM(importe) AS ingresos
    FROM PAGOS
    WHERE estado_pago = 'Pagado'
    GROUP BY DATE_FORMAT(fecha_pago, '%Y-%m')
),
comparativa AS (
    SELECT
        periodo,
        ingresos,
        LAG(ingresos) OVER (ORDER BY periodo) AS ingresos_mes_anterior,
        LEAD(ingresos) OVER (ORDER BY periodo) AS ingresos_mes_siguiente
    FROM ingresos_mensuales
)
SELECT
    periodo,
    ROUND(ingresos, 2) AS ingresos,
    ROUND(ingresos_mes_anterior, 2) AS ingresos_mes_anterior,
    ROUND(ingresos - ingresos_mes_anterior, 2) AS variacion_vs_mes_anterior,
    ROUND(ingresos_mes_siguiente, 2) AS ingresos_mes_siguiente
FROM comparativa
ORDER BY periodo;


-- QUERY 27. ROWS versus RANGE: physical rows versus peer dates.
SELECT
    pk_pago,
    DATE(fecha_pago) AS fecha,
    importe,
    ROUND(SUM(importe) OVER (
        ORDER BY fecha_pago, pk_pago
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS acumulado_filas_rows,
    ROUND(SUM(importe) OVER (
        ORDER BY DATE(fecha_pago)
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2) AS acumulado_fecha_range
FROM PAGOS
WHERE estado_pago = 'Pagado'
ORDER BY fecha_pago, pk_pago
LIMIT 100;


-- QUERY 28. Session variables: change @ciudad and rerun the SELECT.
SET @ciudad = 'Barcelona';

SELECT
    s.nombre_sucursal,
    s.ciudad,
    COUNT(v.pk_venta) AS ventas_registradas
FROM SUCURSALES AS s
LEFT JOIN VENTAS AS v ON v.fk_sucursal = s.pk_sucursal
WHERE s.ciudad = @ciudad
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY ventas_registradas DESC, s.nombre_sucursal;


-- QUERY 29. CREATE TABLE AS SELECT with a temporary table.
DROP TEMPORARY TABLE IF EXISTS tmp_resumen_ventas_mensuales;

CREATE TEMPORARY TABLE tmp_resumen_ventas_mensuales AS
SELECT
    DATE_FORMAT(v.fecha_venta, '%Y-%m') AS periodo,
    v.canal_venta,
    COUNT(DISTINCT v.pk_venta) AS numero_ventas,
    COUNT(dv.pk_detalle) AS lineas_venta
FROM VENTAS AS v
LEFT JOIN DETALLE_VENTA AS dv ON dv.fk_venta = v.pk_venta
GROUP BY DATE_FORMAT(v.fecha_venta, '%Y-%m'), v.canal_venta;

SELECT *
FROM tmp_resumen_ventas_mensuales
ORDER BY periodo, canal_venta;

DROP TEMPORARY TABLE IF EXISTS tmp_resumen_ventas_mensuales;

-- END OF SCRIPT 13
