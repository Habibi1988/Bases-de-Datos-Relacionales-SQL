-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 06-queries.sql
-- Purpose: Demonstrate SQL querying and analytical techniques
--          required by the final project.
--
-- Includes:
--   Basic SELECT, filtering and sorting
--   INNER JOIN and LEFT JOIN
--   Aggregation with GROUP BY and HAVING
--   Subquery and CTE
--   Window functions
--   More than 10 different MySQL functions
--
-- Run the queries individually or execute the complete script.
-- =====================================================

USE tienda_moda_omnicanal;


-- =====================================================
-- QUERY 01. Basic SELECT, filtering and sorting
-- List active products with a base price above 50 euros.
-- Concepts: SELECT, WHERE, ORDER BY, LIMIT.
-- =====================================================

SELECT
    pk_producto,
    nombre_producto,
    precio_base,
    porcentaje_iva,
    estado_producto
FROM PRODUCTOS
WHERE estado_producto = 'Activo'
  AND precio_base > 50
ORDER BY precio_base DESC
LIMIT 20;


-- =====================================================
-- QUERY 02. INNER JOIN across product hierarchy
-- Show products with their subcategory and category.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    c.nombre_categoria,
    sc.nombre_subcategoria,
    p.precio_base
FROM PRODUCTOS AS p
INNER JOIN SUBCATEGORIAS AS sc
    ON p.fk_subcategoria = sc.pk_subcategoria
INNER JOIN CATEGORIAS AS c
    ON sc.fk_categoria = c.pk_categoria
ORDER BY c.nombre_categoria, sc.nombre_subcategoria, p.nombre_producto
LIMIT 50;


-- =====================================================
-- QUERY 03. LEFT JOIN and stock analysis
-- Identify variants whose stock is at or below minimum.
-- LEFT JOIN also retains variants with no inventory row.
-- =====================================================

SELECT
    vp.pk_variante,
    vp.sku,
    p.nombre_producto,
    s.nombre_sucursal,
    COALESCE(i.cantidad_disponible, 0) AS stock_actual,
    COALESCE(i.stock_minimo, 0) AS stock_minimo,
    CASE
        WHEN i.pk_inventario IS NULL THEN 'Sin registro de inventario'
        WHEN i.cantidad_disponible <= i.stock_minimo THEN 'Reponer'
        ELSE 'Stock suficiente'
    END AS situacion_stock
FROM VARIANTES_PRODUCTO AS vp
INNER JOIN PRODUCTOS AS p
    ON vp.fk_producto = p.pk_producto
LEFT JOIN INVENTARIO AS i
    ON vp.pk_variante = i.fk_variante
LEFT JOIN SUCURSALES AS s
    ON i.fk_sucursal = s.pk_sucursal
WHERE i.pk_inventario IS NULL
   OR i.cantidad_disponible <= i.stock_minimo
ORDER BY stock_actual ASC, p.nombre_producto
LIMIT 100;


-- =====================================================
-- QUERY 04. Product audience (many-to-many relationship)
-- Show each product and its target audience.
-- CONCAT and GROUP_CONCAT format multiple audience values.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    GROUP_CONCAT(
        po.nombre_publico
        ORDER BY po.nombre_publico
        SEPARATOR ', '
    ) AS publicos_objetivo
FROM PRODUCTOS AS p
LEFT JOIN PRODUCTO_PUBLICO AS pp
    ON p.pk_producto = pp.fk_producto
LEFT JOIN PUBLICOS_OBJETIVO AS po
    ON pp.fk_publico = po.pk_publico
GROUP BY p.pk_producto, p.nombre_producto
ORDER BY p.pk_producto
LIMIT 50;


-- =====================================================
-- QUERY 05. Sales details with customer and store
-- LEFT JOIN to CLIENTES preserves anonymous in-store sales.
-- =====================================================

SELECT
    v.pk_venta,
    v.fecha_venta,
    v.canal_venta,
    v.estado_venta,
    COALESCE(
        CONCAT(c.nombre, ' ', c.apellidos),
        'Cliente no identificado'
    ) AS cliente,
    s.nombre_sucursal,
    s.ciudad
FROM VENTAS AS v
LEFT JOIN CLIENTES AS c
    ON v.fk_cliente = c.pk_cliente
INNER JOIN SUCURSALES AS s
    ON v.fk_sucursal = s.pk_sucursal
ORDER BY v.fecha_venta DESC
LIMIT 50;


-- =====================================================
-- QUERY 06. Sales performance by store
-- Aggregate completed sales and calculate average sale value.
-- SUM, COUNT, AVG and ROUND are aggregate/numeric functions.
-- =====================================================

SELECT
    s.pk_sucursal,
    s.nombre_sucursal,
    s.ciudad,
    COUNT(DISTINCT v.pk_venta) AS numero_ventas,
    ROUND(SUM(p.importe), 2) AS ingresos_totales,
    ROUND(AVG(p.importe), 2) AS importe_medio_venta
FROM SUCURSALES AS s
LEFT JOIN VENTAS AS v
    ON s.pk_sucursal = v.fk_sucursal
   AND v.estado_venta = 'Completada'
LEFT JOIN PAGOS AS p
    ON v.pk_venta = p.fk_venta
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY ingresos_totales DESC;


-- =====================================================
-- QUERY 07. Monthly sales analysis
-- Group completed payments by year and month.
-- YEAR, MONTH and DATE_FORMAT are date functions.
-- =====================================================

SELECT
    YEAR(fecha_pago) AS anio,
    MONTH(fecha_pago) AS numero_mes,
    DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo,
    COUNT(*) AS pagos_realizados,
    ROUND(SUM(importe), 2) AS ingresos_mensuales
FROM PAGOS
WHERE estado_pago = 'Pagado'
GROUP BY YEAR(fecha_pago), MONTH(fecha_pago), DATE_FORMAT(fecha_pago, '%Y-%m')
ORDER BY anio, numero_mes;


-- =====================================================
-- QUERY 08. Products priced above the overall average
-- Non-correlated scalar subquery.
-- =====================================================

SELECT
    pk_producto,
    nombre_producto,
    precio_base
FROM PRODUCTOS
WHERE precio_base > (
    SELECT AVG(precio_base)
    FROM PRODUCTOS
)
ORDER BY precio_base DESC;


-- =====================================================
-- QUERY 09. Customers with above-average spending
-- CTE calculates spending per customer; outer query compares
-- it with the average spending across customers with purchases.
-- =====================================================

WITH gasto_clientes AS (
    SELECT
        c.pk_cliente,
        c.nombre,
        c.apellidos,
        SUM(pg.importe) AS gasto_total
    FROM CLIENTES AS c
    INNER JOIN VENTAS AS v
        ON c.pk_cliente = v.fk_cliente
    INNER JOIN PAGOS AS pg
        ON v.pk_venta = pg.fk_venta
    WHERE pg.estado_pago = 'Pagado'
    GROUP BY c.pk_cliente, c.nombre, c.apellidos
)
SELECT
    pk_cliente,
    CONCAT(nombre, ' ', apellidos) AS cliente,
    ROUND(gasto_total, 2) AS gasto_total
FROM gasto_clientes
WHERE gasto_total > (
    SELECT AVG(gasto_total)
    FROM gasto_clientes
)
ORDER BY gasto_total DESC
LIMIT 50;


-- =====================================================
-- QUERY 10. Best-selling products
-- Calculate units sold and revenue by product.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    SUM(dv.cantidad) AS unidades_vendidas,
    ROUND(
        SUM(dv.cantidad * dv.precio_unitario *
            (1 + dv.porcentaje_iva / 100)),
        2
    ) AS ingresos_generados
FROM PRODUCTOS AS p
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON p.pk_producto = vp.fk_producto
INNER JOIN DETALLE_VENTA AS dv
    ON vp.pk_variante = dv.fk_variante
INNER JOIN VENTAS AS v
    ON dv.fk_venta = v.pk_venta
WHERE v.estado_venta = 'Completada'
GROUP BY p.pk_producto, p.nombre_producto
ORDER BY unidades_vendidas DESC, ingresos_generados DESC
LIMIT 20;


-- =====================================================
-- QUERY 11. Rank stores by revenue (Window Function)
-- RANK assigns a position without collapsing store rows.
-- =====================================================

WITH ingresos_sucursal AS (
    SELECT
        s.pk_sucursal,
        s.nombre_sucursal,
        s.ciudad,
        COALESCE(SUM(pg.importe), 0) AS ingresos
    FROM SUCURSALES AS s
    LEFT JOIN VENTAS AS v
        ON s.pk_sucursal = v.fk_sucursal
       AND v.estado_venta = 'Completada'
    LEFT JOIN PAGOS AS pg
        ON v.pk_venta = pg.fk_venta
    GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
)
SELECT
    pk_sucursal,
    nombre_sucursal,
    ciudad,
    ROUND(ingresos, 2) AS ingresos,
    RANK() OVER (ORDER BY ingresos DESC) AS ranking_ingresos
FROM ingresos_sucursal
ORDER BY ranking_ingresos, nombre_sucursal;


-- =====================================================
-- QUERY 12. Running total of monthly revenue (Window Function)
-- First aggregate by month, then calculate cumulative revenue.
-- =====================================================

WITH ingresos_mensuales AS (
    SELECT
        DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo,
        SUM(importe) AS ingresos
    FROM PAGOS
    WHERE estado_pago = 'Pagado'
    GROUP BY DATE_FORMAT(fecha_pago, '%Y-%m')
)
SELECT
    periodo,
    ROUND(ingresos, 2) AS ingresos_mensuales,
    ROUND(
        SUM(ingresos) OVER (
            ORDER BY periodo
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS ingresos_acumulados
FROM ingresos_mensuales
ORDER BY periodo;


-- =====================================================
-- QUERY 13. Latest sale for each customer (Window Function)
-- ROW_NUMBER selects the most recent sale per customer.
-- =====================================================

WITH ventas_ordenadas AS (
    SELECT
        v.pk_venta,
        v.fk_cliente,
        v.fecha_venta,
        v.canal_venta,
        v.estado_venta,
        ROW_NUMBER() OVER (
            PARTITION BY v.fk_cliente
            ORDER BY v.fecha_venta DESC, v.pk_venta DESC
        ) AS numero_fila
    FROM VENTAS AS v
    WHERE v.fk_cliente IS NOT NULL
)
SELECT
    c.pk_cliente,
    CONCAT(c.nombre, ' ', c.apellidos) AS cliente,
    vo.pk_venta,
    vo.fecha_venta,
    vo.canal_venta,
    vo.estado_venta
FROM ventas_ordenadas AS vo
INNER JOIN CLIENTES AS c
    ON vo.fk_cliente = c.pk_cliente
WHERE vo.numero_fila = 1
ORDER BY vo.fecha_venta DESC
LIMIT 50;


-- =====================================================
-- QUERY 14. Payment status and elapsed days
-- DATEDIFF calculates days between sale and payment.
-- =====================================================

SELECT
    v.pk_venta,
    v.fecha_venta,
    pg.fecha_pago,
    pg.metodo_pago,
    pg.estado_pago,
    DATEDIFF(pg.fecha_pago, v.fecha_venta) AS dias_hasta_pago,
    ROUND(pg.importe, 2) AS importe_pagado
FROM VENTAS AS v
INNER JOIN PAGOS AS pg
    ON v.pk_venta = pg.fk_venta
ORDER BY dias_hasta_pago DESC, v.pk_venta
LIMIT 50;


-- =====================================================
-- QUERY 15. Product variant price display
-- COALESCE selects the variant price when present;
-- otherwise it uses the product base price.
-- UPPER formats the SKU for display.
-- =====================================================

SELECT
    p.pk_producto,
    p.nombre_producto,
    UPPER(vp.sku) AS sku,
    vp.color,
    vp.talla,
    vp.precio_variante,
    p.precio_base,
    COALESCE(vp.precio_variante, p.precio_base) AS precio_final
FROM PRODUCTOS AS p
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON p.pk_producto = vp.fk_producto
ORDER BY p.pk_producto, vp.pk_variante
LIMIT 50;


-- =====================================================
-- QUERY 16. Inventory value by store
-- Estimate stock value using available quantity and
-- the effective product-variant price.
-- =====================================================

SELECT
    s.pk_sucursal,
    s.nombre_sucursal,
    s.ciudad,
    COUNT(i.pk_inventario) AS referencias_en_inventario,
    SUM(i.cantidad_disponible) AS unidades_disponibles,
    ROUND(
        SUM(
            i.cantidad_disponible *
            COALESCE(vp.precio_variante, p.precio_base)
        ),
        2
    ) AS valor_estimado_inventario
FROM SUCURSALES AS s
INNER JOIN INVENTARIO AS i
    ON s.pk_sucursal = i.fk_sucursal
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON i.fk_variante = vp.pk_variante
INNER JOIN PRODUCTOS AS p
    ON vp.fk_producto = p.pk_producto
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY valor_estimado_inventario DESC;



-- =====================================================
-- QUERY 17. Stores with a high number of completed sales
-- GROUP BY aggregates sales per store; HAVING filters
-- groups after aggregation.
-- =====================================================

SELECT
    s.pk_sucursal,
    s.nombre_sucursal,
    s.ciudad,
    COUNT(v.pk_venta) AS ventas_completadas
FROM SUCURSALES AS s
INNER JOIN VENTAS AS v
    ON s.pk_sucursal = v.fk_sucursal
WHERE v.estado_venta = 'Completada'
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
HAVING COUNT(v.pk_venta) > 100
ORDER BY ventas_completadas DESC;


-- =====================================================
-- FUNCTION COVERAGE
-- This script demonstrates more than 10 different functions:
-- AVG, COUNT, SUM, ROUND, COALESCE, CONCAT, GROUP_CONCAT,
-- YEAR, MONTH, DATE_FORMAT, RANK, ROW_NUMBER, DATEDIFF,
-- UPPER, MOD is used in the sample-data script (Script 05).
-- =====================================================

-- =====================================================
-- Total: 17 analytical queries.
-- END OF SCRIPT 06
-- Next script: 07-views.sql
-- =====================================================
