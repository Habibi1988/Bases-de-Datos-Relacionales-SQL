-- =====================================================
-- DEMO: BUSINESS QUESTIONS / PREGUNTAS DE NEGOCIO
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4
--
-- Purpose:
-- Demonstrate how the database answers practical business
-- questions using analytical SQL queries.
--
-- This is an optional presentation/demo script. It does not
-- change the official count of 29 project queries.
-- Run after scripts 01-05.
-- =====================================================

USE tienda_moda_omnicanal;


-- 1. Which products sell the most by units?
-- Related to Query 10 in 06-queries.sql.

SELECT
    p.pk_producto,
    p.nombre_producto,
    SUM(dv.cantidad) AS unidades_vendidas,
    ROUND(
        SUM(
            dv.cantidad * dv.precio_unitario *
            (1 + dv.porcentaje_iva / 100)
        ),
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
LIMIT 10;


-- 2. Which products generate the highest revenue?
-- Revenue ranking is different from ranking by units sold.

SELECT
    p.pk_producto,
    p.nombre_producto,
    SUM(dv.cantidad) AS unidades_vendidas,
    ROUND(
        SUM(
            dv.cantidad * dv.precio_unitario *
            (1 + dv.porcentaje_iva / 100)
        ),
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
ORDER BY ingresos_generados DESC, unidades_vendidas DESC
LIMIT 10;


-- 3. Which product variants need stock replenishment?
-- Includes variants with no inventory record.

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
LIMIT 20;


-- 4. Which customers make the highest number of purchases?
-- Counts completed sales, not the number of items in sale details.

SELECT
    c.pk_cliente,
    CONCAT(c.nombre, ' ', c.apellidos) AS cliente,
    COUNT(DISTINCT v.pk_venta) AS numero_compras
FROM CLIENTES AS c
INNER JOIN VENTAS AS v
    ON c.pk_cliente = v.fk_cliente
WHERE v.estado_venta = 'Completada'
GROUP BY c.pk_cliente, c.nombre, c.apellidos
ORDER BY numero_compras DESC, cliente
LIMIT 10;


-- 5. What is the store's revenue in each month?
-- Uses paid payments as the revenue measure.

SELECT
    DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo,
    COUNT(*) AS pagos_realizados,
    ROUND(SUM(importe), 2) AS ingresos_mensuales
FROM PAGOS
WHERE estado_pago = 'Pagado'
GROUP BY DATE_FORMAT(fecha_pago, '%Y-%m')
ORDER BY periodo;


-- END OF BUSINESS QUESTIONS DEMO
