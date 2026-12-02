-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13
-- File: 05-insert-sample-data.sql
-- Purpose: Generate a realistic, relationally consistent
--          sample dataset for testing and SQL analysis.
--
-- Target volumes:
--   PRODUCTOS:             1,000
--   ROPA:                    400
--   CALZADO:                 350
--   COMPLEMENTOS:            250
--   VARIANTES_PRODUCTO:   10,000
--   PRODUCTO_PUBLICO:      2,000
--   SUCURSALES:               30
--   INVENTARIO:           10,000
--   CLIENTES:              5,000
--   VENTAS:               10,000
--   DETALLE_VENTA:        25,000
--   PAGOS:                 9,000
--
-- Reference data must already exist (Script 04).
-- Uses explicit, stable IDs and ON DUPLICATE KEY UPDATE,
-- making the sample-data inserts repeatable.
--
-- IMPORTANT:
--   Run this script after scripts 01-04.
--   The script creates and uses a temporary number table.
--   No real customer or payment information is used.
-- =====================================================

USE tienda_moda_omnicanal;

-- Raise the recursive CTE limit for generating 25,000 numbers.
SET SESSION cte_max_recursion_depth = 25000;

DROP TEMPORARY TABLE IF EXISTS tmp_numeros;

CREATE TEMPORARY TABLE tmp_numeros (
    n INT NOT NULL PRIMARY KEY
) ENGINE = MEMORY;

INSERT INTO tmp_numeros (n)
WITH RECURSIVE secuencia (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1
    FROM secuencia
    WHERE n < 25000
)
SELECT n
FROM secuencia;

START TRANSACTION;


-- =====================================================
-- 1. PRODUCTOS (1,000 records)
-- Product IDs 1-400: clothing
-- Product IDs 401-750: footwear
-- Product IDs 751-1000: accessories
-- =====================================================

INSERT INTO PRODUCTOS (
    pk_producto,
    nombre_producto,
    descripcion,
    precio_base,
    porcentaje_iva,
    estado_producto,
    fk_subcategoria
)
SELECT
    n.n,
    CONCAT(
        CASE
            WHEN n.n <= 400 THEN
                ELT(1 + MOD(n.n - 1, 3),
                    'Camiseta urbana', 'Pantalon casual', 'Chaqueta ligera')
            WHEN n.n <= 750 THEN
                ELT(1 + MOD(n.n - 401, 3),
                    'Zapatilla urbana', 'Bota clasica', 'Sandalia comfort')
            ELSE
                ELT(1 + MOD(n.n - 751, 3),
                    'Bolso diario', 'Cinturon esencial', 'Gorra deportiva')
        END,
        ' ',
        LPAD(n.n, 4, '0')
    ),
    CONCAT('Fashion retail sample product number ', n.n),
    ROUND(12.90 + MOD(n.n * 137, 18000) / 100, 2),
    21.00,
    CASE WHEN MOD(n.n, 25) = 0 THEN 'Inactivo' ELSE 'Activo' END,
    sc.pk_subcategoria
FROM tmp_numeros AS n
INNER JOIN SUBCATEGORIAS AS sc
    ON sc.nombre_subcategoria =
        CASE
            WHEN n.n <= 400 THEN
                ELT(1 + MOD(n.n - 1, 3),
                    'Camisetas', 'Pantalones', 'Chaquetas')
            WHEN n.n <= 750 THEN
                ELT(1 + MOD(n.n - 401, 3),
                    'Zapatillas', 'Botas', 'Sandalias')
            ELSE
                ELT(1 + MOD(n.n - 751, 3),
                    'Bolsos', 'Cinturones', 'Gorras')
        END
INNER JOIN CATEGORIAS AS c
    ON c.pk_categoria = sc.fk_categoria
   AND c.nombre_categoria =
        CASE
            WHEN n.n <= 400 THEN 'Ropa'
            WHEN n.n <= 750 THEN 'Calzado'
            ELSE 'Complementos'
        END
WHERE n.n <= 1000
ON DUPLICATE KEY UPDATE
    nombre_producto = VALUES(nombre_producto),
    descripcion = VALUES(descripcion),
    precio_base = VALUES(precio_base),
    porcentaje_iva = VALUES(porcentaje_iva),
    estado_producto = VALUES(estado_producto),
    fk_subcategoria = VALUES(fk_subcategoria);


-- =====================================================
-- 2. PRODUCT SPECIALISATION TABLES
-- Total: 400 clothing + 350 footwear + 250 accessories.
-- Every subtype row references an existing product.
-- =====================================================

INSERT INTO ROPA (pk_producto, material, tipo_prenda)
SELECT
    n,
    ELT(1 + MOD(n, 5), 'Algodon', 'Lino', 'Denim', 'Lana', 'Poliester'),
    ELT(1 + MOD(n, 4), 'Camiseta', 'Pantalon', 'Chaqueta', 'Sudadera')
FROM tmp_numeros
WHERE n BETWEEN 1 AND 400
ON DUPLICATE KEY UPDATE
    material = VALUES(material),
    tipo_prenda = VALUES(tipo_prenda);

INSERT INTO CALZADO (pk_producto, material, tipo_calzado)
SELECT
    n,
    ELT(1 + MOD(n, 5), 'Cuero', 'Piel sintetica', 'Lona', 'Ante', 'Textil'),
    ELT(1 + MOD(n, 4), 'Zapatilla', 'Bota', 'Sandalia', 'Zapato')
FROM tmp_numeros
WHERE n BETWEEN 401 AND 750
ON DUPLICATE KEY UPDATE
    material = VALUES(material),
    tipo_calzado = VALUES(tipo_calzado);

INSERT INTO COMPLEMENTOS (pk_producto, material, tipo_complemento)
SELECT
    n,
    ELT(1 + MOD(n, 5), 'Cuero', 'Algodon', 'Poliester', 'Metal', 'Material reciclado'),
    ELT(1 + MOD(n, 4), 'Bolso', 'Cinturon', 'Gorra', 'Cartera')
FROM tmp_numeros
WHERE n BETWEEN 751 AND 1000
ON DUPLICATE KEY UPDATE
    material = VALUES(material),
    tipo_complemento = VALUES(tipo_complemento);


-- =====================================================
-- 3. VARIANTES_PRODUCTO (10,000 records)
-- Ten variants per product. SKU is deterministic and unique.
-- =====================================================

INSERT INTO VARIANTES_PRODUCTO (
    pk_variante,
    sku,
    color,
    talla,
    precio_variante,
    estado_variante,
    fk_producto
)
SELECT
    n.n,
    CONCAT('SKU-', LPAD(n.n, 6, '0')),
    ELT(1 + MOD(n.n - 1, 8),
        'Negro', 'Blanco', 'Azul', 'Gris',
        'Rojo', 'Verde', 'Beige', 'Marron'),
    CASE
        WHEN n.n <= 4000 THEN
            ELT(1 + MOD(n.n - 1, 6), 'XS', 'S', 'M', 'L', 'XL', 'XXL')
        WHEN n.n <= 7500 THEN
            CAST(36 + MOD(n.n - 1, 10) AS CHAR)
        ELSE NULL
    END,
    CASE
        WHEN MOD(n.n, 4) = 0
            THEN ROUND(p.precio_base * (1 + MOD(n.n, 8) / 100), 2)
        ELSE NULL
    END,
    CASE WHEN MOD(n.n, 40) = 0 THEN 'Inactiva' ELSE 'Activa' END,
    p.pk_producto
FROM tmp_numeros AS n
INNER JOIN PRODUCTOS AS p
    ON p.pk_producto = CEIL(n.n / 10)
WHERE n.n <= 10000
ON DUPLICATE KEY UPDATE
    sku = VALUES(sku),
    color = VALUES(color),
    talla = VALUES(talla),
    precio_variante = VALUES(precio_variante),
    estado_variante = VALUES(estado_variante),
    fk_producto = VALUES(fk_producto);


-- =====================================================
-- 4. PRODUCTO_PUBLICO (2,000 records)
-- Two target audiences per product.
-- =====================================================

INSERT INTO PRODUCTO_PUBLICO (fk_producto, fk_publico)
SELECT
    CEIL(n.n / 2),
    po.pk_publico
FROM tmp_numeros AS n
INNER JOIN PUBLICOS_OBJETIVO AS po
    ON po.nombre_publico =
        CASE MOD(n.n - 1, 4)
            WHEN 0 THEN 'Hombre'
            WHEN 1 THEN 'Mujer'
            WHEN 2 THEN 'Unisex'
            ELSE 'Infantil'
        END
WHERE n.n <= 2000
ON DUPLICATE KEY UPDATE
    fk_publico = VALUES(fk_publico);


-- =====================================================
-- 5. SUCURSALES (30 records)
-- Stores are distributed across several Spanish cities.
-- =====================================================

INSERT INTO SUCURSALES (
    pk_sucursal,
    nombre_sucursal,
    direccion,
    ciudad,
    telefono
)
SELECT
    n,
    CONCAT('Tienda ', LPAD(n, 2, '0'), ' - ',
        ELT(1 + MOD(n - 1, 10),
            'Centro', 'Norte', 'Sur', 'Este', 'Oeste',
            'Diagonal', 'Marina', 'Gran Via', 'Estacion', 'Mercado')),
    CONCAT('Carrer ', 10 + n, ', ', 1 + MOD(n * 7, 150)),
    ELT(1 + MOD(n - 1, 10),
        'Barcelona', 'Madrid', 'Valencia', 'Sevilla', 'Zaragoza',
        'Malaga', 'Bilbao', 'Alicante', 'Girona', 'Tarragona'),
    CONCAT('+34 6', LPAD(10000000 + n * 7919, 8, '0'))
FROM tmp_numeros
WHERE n <= 30
ON DUPLICATE KEY UPDATE
    nombre_sucursal = VALUES(nombre_sucursal),
    direccion = VALUES(direccion),
    ciudad = VALUES(ciudad),
    telefono = VALUES(telefono);


-- =====================================================
-- 6. INVENTARIO (10,000 records)
-- One inventory record per variant, assigned to a branch.
-- Each variant-store combination remains unique.
-- =====================================================

INSERT INTO INVENTARIO (
    pk_inventario,
    fk_variante,
    fk_sucursal,
    cantidad_disponible,
    stock_minimo
)
SELECT
    n,
    n,
    1 + MOD(n - 1, 30),
    MOD(n * 17, 120),
    5 + MOD(n, 16)
FROM tmp_numeros
WHERE n <= 10000
ON DUPLICATE KEY UPDATE
    fk_variante = VALUES(fk_variante),
    fk_sucursal = VALUES(fk_sucursal),
    cantidad_disponible = VALUES(cantidad_disponible),
    stock_minimo = VALUES(stock_minimo);


-- =====================================================
-- 7. CLIENTES (5,000 records)
-- Synthetic names and unique example.test email addresses.
-- =====================================================

INSERT INTO CLIENTES (
    pk_cliente,
    nombre,
    apellidos,
    correo_electronico,
    telefono,
    fecha_registro
)
SELECT
    n,
    ELT(1 + MOD(n - 1, 20),
        'Lucia', 'Maria', 'Carmen', 'Paula', 'Laura',
        'Sofia', 'Marta', 'Elena', 'Daniel', 'Pablo',
        'Hugo', 'Alejandro', 'David', 'Adrian', 'Javier',
        'Marcos', 'Sara', 'Claudia', 'Alba', 'Nuria'),
    CONCAT(
        ELT(1 + MOD(n * 3, 15),
            'Garcia', 'Martinez', 'Lopez', 'Sanchez', 'Perez',
            'Gomez', 'Martin', 'Jimenez', 'Ruiz', 'Hernandez',
            'Diaz', 'Moreno', 'Alvarez', 'Romero', 'Navarro'),
        ' ',
        ELT(1 + MOD(n * 7, 12),
            'Garcia', 'Martinez', 'Lopez', 'Sanchez', 'Perez',
            'Gomez', 'Martin', 'Jimenez', 'Ruiz', 'Hernandez',
            'Diaz', 'Moreno')
    ),
    CONCAT('cliente', LPAD(n, 5, '0'), '@example.test'),
    CONCAT('+34 6', LPAD(10000000 + n * 3571, 8, '0')),
    DATE_ADD('2022-01-01', INTERVAL MOD(n * 19, 1700) DAY)
FROM tmp_numeros
WHERE n <= 5000
ON DUPLICATE KEY UPDATE
    nombre = VALUES(nombre),
    apellidos = VALUES(apellidos),
    correo_electronico = VALUES(correo_electronico),
    telefono = VALUES(telefono),
    fecha_registro = VALUES(fecha_registro);


-- =====================================================
-- 8. VENTAS (10,000 records)
-- Includes both online and in-store sales.
-- Some in-store sales are anonymous (fk_cliente = NULL).
-- =====================================================

INSERT INTO VENTAS (
    pk_venta,
    fecha_venta,
    canal_venta,
    estado_venta,
    fk_cliente,
    fk_sucursal
)
SELECT
    n,
    DATE_ADD(
        '2024-01-01 09:00:00',
        INTERVAL MOD(n * 13, 1000) DAY
    ) + INTERVAL MOD(n * 37, 600) MINUTE,
    CASE WHEN MOD(n, 5) IN (0, 1) THEN 'Online' ELSE 'Tienda' END,
    CASE
        WHEN MOD(n, 29) = 0 THEN 'Cancelada'
        WHEN MOD(n, 13) = 0 THEN 'Pendiente'
        ELSE 'Completada'
    END,
    CASE WHEN MOD(n, 17) = 0 THEN NULL ELSE 1 + MOD(n * 23, 5000) END,
    1 + MOD(n * 11, 30)
FROM tmp_numeros
WHERE n <= 10000
ON DUPLICATE KEY UPDATE
    fecha_venta = VALUES(fecha_venta),
    canal_venta = VALUES(canal_venta),
    estado_venta = VALUES(estado_venta),
    fk_cliente = VALUES(fk_cliente),
    fk_sucursal = VALUES(fk_sucursal);


-- =====================================================
-- 9. DETALLE_VENTA (25,000 records)
-- Every sale receives two or three product lines.
-- Prices and VAT are snapshots at the time of sale.
-- =====================================================

INSERT INTO DETALLE_VENTA (
    pk_detalle,
    fk_venta,
    fk_variante,
    cantidad,
    precio_unitario,
    porcentaje_iva
)
SELECT
    n.n,
    1 + MOD(n.n - 1, 10000),
    1 + MOD(n.n * 37 - 1, 10000),
    1 + MOD(n.n, 4),
    COALESCE(v.precio_variante, p.precio_base),
    p.porcentaje_iva
FROM tmp_numeros AS n
INNER JOIN VARIANTES_PRODUCTO AS v
    ON v.pk_variante = 1 + MOD(n.n * 37 - 1, 10000)
INNER JOIN PRODUCTOS AS p
    ON p.pk_producto = v.fk_producto
WHERE n.n <= 25000
ON DUPLICATE KEY UPDATE
    fk_venta = VALUES(fk_venta),
    fk_variante = VALUES(fk_variante),
    cantidad = VALUES(cantidad),
    precio_unitario = VALUES(precio_unitario),
    porcentaje_iva = VALUES(porcentaje_iva);


-- =====================================================
-- 10. PAGOS (9,000 records)
-- The first 9,000 sales receive one payment record.
-- The remaining 1,000 sales have no payment record.
-- Payment amounts are calculated from sale detail lines.
-- =====================================================

INSERT INTO PAGOS (
    pk_pago,
    fk_venta,
    metodo_pago,
    fecha_pago,
    importe,
    estado_pago
)
SELECT
    v.pk_venta,
    v.pk_venta,
    ELT(1 + MOD(v.pk_venta - 1, 4),
        'Tarjeta', 'PayPal', 'Bizum', 'Efectivo'),
    DATE_ADD(v.fecha_venta, INTERVAL 1 HOUR),
    ROUND(SUM(
        dv.cantidad * dv.precio_unitario *
        (1 + dv.porcentaje_iva / 100)
    ), 2),
    'Pagado'
FROM VENTAS AS v
INNER JOIN DETALLE_VENTA AS dv
    ON dv.fk_venta = v.pk_venta
WHERE v.pk_venta <= 9000
GROUP BY v.pk_venta, v.fecha_venta
ON DUPLICATE KEY UPDATE
    metodo_pago = VALUES(metodo_pago),
    fecha_pago = VALUES(fecha_pago),
    importe = VALUES(importe),
    estado_pago = VALUES(estado_pago);


COMMIT;


-- =====================================================
-- VERIFICATION
-- The results should match the target counts when this
-- script is run against a clean database after Script 04.
-- =====================================================

SELECT 'PRODUCTOS' AS tabla, COUNT(*) AS registros FROM PRODUCTOS
UNION ALL
SELECT 'ROPA', COUNT(*) FROM ROPA
UNION ALL
SELECT 'CALZADO', COUNT(*) FROM CALZADO
UNION ALL
SELECT 'COMPLEMENTOS', COUNT(*) FROM COMPLEMENTOS
UNION ALL
SELECT 'VARIANTES_PRODUCTO', COUNT(*) FROM VARIANTES_PRODUCTO
UNION ALL
SELECT 'PRODUCTO_PUBLICO', COUNT(*) FROM PRODUCTO_PUBLICO
UNION ALL
SELECT 'SUCURSALES', COUNT(*) FROM SUCURSALES
UNION ALL
SELECT 'INVENTARIO', COUNT(*) FROM INVENTARIO
UNION ALL
SELECT 'CLIENTES', COUNT(*) FROM CLIENTES
UNION ALL
SELECT 'VENTAS', COUNT(*) FROM VENTAS
UNION ALL
SELECT 'DETALLE_VENTA', COUNT(*) FROM DETALLE_VENTA
UNION ALL
SELECT 'PAGOS', COUNT(*) FROM PAGOS
ORDER BY tabla;


-- Check that every product has ten variants.
SELECT
    COUNT(*) AS productos_sin_variantes
FROM PRODUCTOS AS p
LEFT JOIN VARIANTES_PRODUCTO AS vp
    ON vp.fk_producto = p.pk_producto
WHERE vp.pk_variante IS NULL;


-- Check that every sale has at least one detail line.
SELECT
    COUNT(*) AS ventas_sin_detalles
FROM VENTAS AS v
LEFT JOIN DETALLE_VENTA AS dv
    ON dv.fk_venta = v.pk_venta
WHERE dv.pk_detalle IS NULL;


-- Check the number of sales without a payment record.
SELECT
    COUNT(*) AS ventas_sin_pago
FROM VENTAS AS v
LEFT JOIN PAGOS AS p
    ON p.fk_venta = v.pk_venta
WHERE p.pk_pago IS NULL;


DROP TEMPORARY TABLE IF EXISTS tmp_numeros;

-- =====================================================
-- END OF SCRIPT 05
-- Next script: 06-queries.sql
-- =====================================================
