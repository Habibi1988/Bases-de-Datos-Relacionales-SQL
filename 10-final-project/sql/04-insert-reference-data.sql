-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4.13 LTS
-- File: 04-insert-reference-data.sql
-- Purpose: Insert controlled lookup/reference data.
--
-- Prerequisites:
--   01-create-database.sql
--   02-create-tables.sql
--   03-add-constraints.sql
--
-- Safe to re-run: each INSERT checks whether the natural-key
-- value already exists before inserting it.
-- =====================================================

USE tienda_moda_omnicanal;

START TRANSACTION;


-- =====================================================
-- 1. CATEGORIAS
-- Main product categories.
-- =====================================================

INSERT INTO CATEGORIAS (nombre_categoria, descripcion)
SELECT 'Ropa', 'Clothing products'
WHERE NOT EXISTS (
    SELECT 1
    FROM CATEGORIAS
    WHERE nombre_categoria = 'Ropa'
);

INSERT INTO CATEGORIAS (nombre_categoria, descripcion)
SELECT 'Calzado', 'Footwear products'
WHERE NOT EXISTS (
    SELECT 1
    FROM CATEGORIAS
    WHERE nombre_categoria = 'Calzado'
);

INSERT INTO CATEGORIAS (nombre_categoria, descripcion)
SELECT 'Complementos', 'Fashion accessories'
WHERE NOT EXISTS (
    SELECT 1
    FROM CATEGORIAS
    WHERE nombre_categoria = 'Complementos'
);


-- =====================================================
-- 2. SUBCATEGORIAS
-- Each subcategory is associated with its parent category.
-- The category ID is looked up by name, not hard-coded.
-- =====================================================

INSERT INTO SUBCATEGORIAS
    (nombre_subcategoria, descripcion, fk_categoria)
SELECT
    s.nombre_subcategoria,
    s.descripcion,
    c.pk_categoria
FROM (
    SELECT 'Camisetas' AS nombre_subcategoria,
           'T-shirts and tops' AS descripcion,
           'Ropa' AS nombre_categoria
    UNION ALL
    SELECT 'Pantalones', 'Trousers and jeans', 'Ropa'
    UNION ALL
    SELECT 'Chaquetas', 'Jackets and coats', 'Ropa'
    UNION ALL
    SELECT 'Zapatillas', 'Casual and sports shoes', 'Calzado'
    UNION ALL
    SELECT 'Botas', 'Boots', 'Calzado'
    UNION ALL
    SELECT 'Sandalias', 'Sandals', 'Calzado'
    UNION ALL
    SELECT 'Bolsos', 'Bags and handbags', 'Complementos'
    UNION ALL
    SELECT 'Cinturones', 'Belts', 'Complementos'
    UNION ALL
    SELECT 'Gorras', 'Caps and hats', 'Complementos'
) AS s
INNER JOIN CATEGORIAS AS c
    ON c.nombre_categoria = s.nombre_categoria
WHERE NOT EXISTS (
    SELECT 1
    FROM SUBCATEGORIAS AS existing
    WHERE existing.fk_categoria = c.pk_categoria
      AND existing.nombre_subcategoria = s.nombre_subcategoria
);


-- =====================================================
-- 3. PUBLICOS_OBJETIVO
-- Controlled list of product target audiences.
-- =====================================================

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Hombre'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Hombre'
);

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Mujer'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Mujer'
);

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Unisex'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Unisex'
);

INSERT INTO PUBLICOS_OBJETIVO (nombre_publico)
SELECT 'Infantil'
WHERE NOT EXISTS (
    SELECT 1
    FROM PUBLICOS_OBJETIVO
    WHERE nombre_publico = 'Infantil'
);


COMMIT;


-- =====================================================
-- VERIFICATION
-- Check the inserted reference records.
-- =====================================================

SELECT
    c.pk_categoria,
    c.nombre_categoria,
    s.pk_subcategoria,
    s.nombre_subcategoria
FROM CATEGORIAS AS c
LEFT JOIN SUBCATEGORIAS AS s
    ON s.fk_categoria = c.pk_categoria
ORDER BY c.pk_categoria, s.pk_subcategoria;

SELECT
    pk_publico,
    nombre_publico
FROM PUBLICOS_OBJETIVO
ORDER BY pk_publico;


-- =====================================================
-- END OF REFERENCE DATA
-- Expected records on an empty database:
--   CATEGORIAS:          3
--   SUBCATEGORIAS:       9
--   PUBLICOS_OBJETIVO:   4
-- Total reference records: 16
--
-- Next script: 05-insert-sample-data.sql
-- =====================================================
