-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 08-functions.sql
-- Purpose: Create and test user-defined stored functions.
--
-- Functions:
--   1. fn_calcular_precio_con_iva
--   2. fn_clasificar_stock
--
-- A stored function returns one value and can be used
-- inside SELECT statements and other SQL expressions.
-- =====================================================

USE tienda_moda_omnicanal;


-- FUNCTION 1. Calculate a product price including VAT.
-- Example: 100.00 with 21% VAT returns 121.00.

DROP FUNCTION IF EXISTS fn_calcular_precio_con_iva;

DELIMITER $$

CREATE FUNCTION fn_calcular_precio_con_iva(
    p_precio DECIMAL(10,2),
    p_iva DECIMAL(5,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
    IF p_precio IS NULL OR p_iva IS NULL
       OR p_precio < 0 OR p_iva < 0 OR p_iva > 100 THEN
        RETURN NULL;
    END IF;

    RETURN ROUND(p_precio * (1 + p_iva / 100), 2);
END$$

DELIMITER ;


-- FUNCTION 2. Classify inventory according to available
-- quantity and minimum stock threshold.

DROP FUNCTION IF EXISTS fn_clasificar_stock;

DELIMITER $$

CREATE FUNCTION fn_clasificar_stock(
    p_cantidad INT,
    p_stock_minimo INT
)
RETURNS VARCHAR(30)
DETERMINISTIC
NO SQL
BEGIN
    IF p_cantidad IS NULL OR p_stock_minimo IS NULL
       OR p_cantidad < 0 OR p_stock_minimo < 0 THEN
        RETURN 'SIN DATOS';
    ELSEIF p_cantidad = 0 THEN
        RETURN 'AGOTADO';
    ELSEIF p_cantidad <= p_stock_minimo THEN
        RETURN 'REPOSICION NECESARIA';
    ELSE
        RETURN 'STOCK SUFICIENTE';
    END IF;
END$$

DELIMITER ;


-- TEST 1. Expected result: 121.00

SELECT
    fn_calcular_precio_con_iva(100.00, 21.00) AS precio_con_iva;


-- TEST 2. Expected:
-- 0 units, minimum 5  -> AGOTADO
-- 3 units, minimum 5  -> REPOSICION NECESARIA
-- 12 units, minimum 5 -> STOCK SUFICIENTE

SELECT
    fn_clasificar_stock(0, 5) AS stock_agotado,
    fn_clasificar_stock(3, 5) AS stock_bajo,
    fn_clasificar_stock(12, 5) AS stock_suficiente;


-- TEST 3. Use both functions with project data.

SELECT
    vp.sku,
    p.nombre_producto,
    s.nombre_sucursal,
    i.cantidad_disponible,
    i.stock_minimo,
    fn_calcular_precio_con_iva(
        COALESCE(vp.precio_variante, p.precio_base),
        p.porcentaje_iva
    ) AS precio_final_con_iva,
    fn_clasificar_stock(
        i.cantidad_disponible,
        i.stock_minimo
    ) AS estado_stock
FROM INVENTARIO AS i
INNER JOIN VARIANTES_PRODUCTO AS vp
    ON i.fk_variante = vp.pk_variante
INNER JOIN PRODUCTOS AS p
    ON vp.fk_producto = p.pk_producto
INNER JOIN SUCURSALES AS s
    ON i.fk_sucursal = s.pk_sucursal
ORDER BY s.pk_sucursal, vp.pk_variante
LIMIT 50;


-- END OF SCRIPT 08
-- Next script: 09-triggers.sql
