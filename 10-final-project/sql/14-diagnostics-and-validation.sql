-- =====================================================
-- Project: Omnichannel Fashion Retail Database
-- DBMS: MySQL Community Server 8.4
-- File: 14-diagnostics-and-validation.sql
-- Purpose: Read-only structural and data-quality checks.
--
-- Run after scripts 01-12. This script does not change
-- permanent project data or create permanent objects.
-- Investigate non-zero incident counts; this script does
-- not repair data.
-- =====================================================

USE tienda_moda_omnicanal;

-- 1. Structural inventory: expected 15 base tables.
SELECT
    COUNT(*) AS tablas_base_encontradas,
    CASE WHEN COUNT(*) = 15 THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_TYPE = 'BASE TABLE';

-- 2. Current row counts for all 15 tables.
SELECT nombre_tabla, total_registros
FROM registros_tablas
ORDER BY nombre_tabla;

-- 3. Fifteen-row minimum for every non-reference table.
SELECT
    nombre_tabla,
    total_registros,
    CASE WHEN total_registros >= 15 THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM registros_tablas
WHERE nombre_tabla NOT IN ('CATEGORIAS', 'SUBCATEGORIAS', 'PUBLICOS_OBJETIVO')
ORDER BY total_registros, nombre_tabla;

-- 4. Total and disjoint product specialisation (ISA). Expected incidents: 0.
SELECT COUNT(*) AS productos_con_especializacion_incorrecta
FROM PRODUCTOS AS p
LEFT JOIN ROPA AS r ON r.pk_producto = p.pk_producto
LEFT JOIN CALZADO AS z ON z.pk_producto = p.pk_producto
LEFT JOIN COMPLEMENTOS AS c ON c.pk_producto = p.pk_producto
WHERE
    (CASE WHEN r.pk_producto IS NULL THEN 0 ELSE 1 END) +
    (CASE WHEN z.pk_producto IS NULL THEN 0 ELSE 1 END) +
    (CASE WHEN c.pk_producto IS NULL THEN 0 ELSE 1 END) <> 1;

-- 5. Products without variants. Expected incidents: 0 for sample data.
SELECT COUNT(*) AS productos_sin_variantes
FROM PRODUCTOS AS p
WHERE NOT EXISTS (
    SELECT 1 FROM VARIANTES_PRODUCTO AS vp
    WHERE vp.fk_producto = p.pk_producto
);

-- 6. Sales without detail lines. Expected incidents: 0 for sample data.
SELECT COUNT(*) AS ventas_sin_detalles
FROM VENTAS AS v
WHERE NOT EXISTS (
    SELECT 1 FROM DETALLE_VENTA AS dv
    WHERE dv.fk_venta = v.pk_venta
);

-- 7. Payments linked to sales that are not completed.
SELECT COUNT(*) AS pagos_de_ventas_no_completadas
FROM PAGOS AS pg
INNER JOIN VENTAS AS v ON v.pk_venta = pg.fk_venta
WHERE v.estado_venta <> 'Completada';

-- 8. Payments whose amount differs from sale total including VAT.
SELECT COUNT(*) AS pagos_con_importe_no_coincidente
FROM PAGOS AS pg
INNER JOIN (
    SELECT
        fk_venta,
        ROUND(SUM(cantidad * precio_unitario *
            (1 + porcentaje_iva / 100)), 2) AS total_venta
    FROM DETALLE_VENTA
    GROUP BY fk_venta
) AS totales ON totales.fk_venta = pg.fk_venta
WHERE ABS(pg.importe - totales.total_venta) > 0.01;

-- 9. Required metadata labels in INFO_TABLAS. Expected count: 6.
SELECT COUNT(DISTINCT COLUMN_NAME) AS campos_requeridos_en_info_tablas
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'info_tablas'
  AND COLUMN_NAME IN (
      'Tabla', 'Campo', 'Tipo', 'Tamano', 'Claves', 'Comentarios del campo'
  );

-- 10. Inventory of programmable objects.
SELECT 'TRIGGERS' AS tipo_objeto, COUNT(*) AS total
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = DATABASE()
UNION ALL
SELECT ROUTINE_TYPE, COUNT(*)
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
GROUP BY ROUTINE_TYPE
UNION ALL
SELECT 'EVENTS', COUNT(*)
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = DATABASE()
ORDER BY tipo_objeto;

-- 11. Expected project object counts.
SELECT
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.VIEWS
     WHERE TABLE_SCHEMA = DATABASE()) AS vistas,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.TRIGGERS
     WHERE TRIGGER_SCHEMA = DATABASE()) AS triggers,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES
     WHERE ROUTINE_SCHEMA = DATABASE() AND ROUTINE_TYPE = 'FUNCTION') AS funciones,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES
     WHERE ROUTINE_SCHEMA = DATABASE() AND ROUTINE_TYPE = 'PROCEDURE') AS procedimientos,
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.EVENTS
     WHERE EVENT_SCHEMA = DATABASE()) AS eventos;

-- 12. Event Scheduler state and event status.
SHOW VARIABLES LIKE 'event_scheduler';

SELECT
    EVENT_NAME, STATUS, EVENT_TYPE, INTERVAL_VALUE, INTERVAL_FIELD,
    STARTS, LAST_EXECUTED
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = DATABASE();

-- 13. CHECK constraints registered in the schema.
SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    cc.CHECK_CLAUSE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS AS tc
INNER JOIN INFORMATION_SCHEMA.CHECK_CONSTRAINTS AS cc
    ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
   AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = DATABASE()
  AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_NAME;

-- 14. Foreign-key inventory.
SELECT
    TABLE_NAME AS tabla,
    CONSTRAINT_NAME AS clave_foranea,
    REFERENCED_TABLE_NAME AS tabla_referenciada,
    UPDATE_RULE,
    DELETE_RULE
FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

-- END OF SCRIPT 14
