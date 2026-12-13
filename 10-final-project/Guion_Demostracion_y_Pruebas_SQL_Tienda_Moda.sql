-- ============================================================================
-- GUION DE DEMOSTRACION Y PRUEBAS - PROYECTO IFCD47
-- Sistema de Gestión de una Tienda de Moda Omnicanal
-- Autor: Mustafa Habibi
-- Motor: MySQL Community Server 8.4.13
--
-- USO:
--   1) Abrir este archivo en MySQL Workbench.
--   2) Ejecutar por BLOQUES, no todo de golpe.
--   3) Seleccionar el bloque y pulsar el rayo (Execute).
--   4) Los bloques marcados "ERROR ESPERADO" deben producir el error indicado.
--
-- SEGURIDAD:
--   Este guion es principalmente de lectura. Las pruebas negativas de triggers
--   provocan SIGNAL y no deben modificar filas. NO ejecutar la llamada real
--   del procedimiento de mantenimiento durante la presentación.
--   No incluye contraseñas. Para probar usuarios, iniciar otra conexión.
--
-- REQUISITO:
--   La base de datos y los 14 scripts del proyecto deben estar instalados.
-- ============================================================================

USE tienda_moda_omnicanal;

-- ============================================================================
-- 0. COMPROBAR ENTORNO Y BASE DE DATOS
-- ============================================================================

SELECT VERSION() AS version_mysql, DATABASE() AS base_de_datos_actual,
       CURRENT_USER() AS usuario_actual, CURRENT_ROLE() AS rol_actual;

SHOW TABLES;

-- Esperado: 15 tablas base y 3 vistas (si todos los scripts están instalados).
SELECT TABLE_TYPE, COUNT(*) AS total
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE()
GROUP BY TABLE_TYPE;

-- ============================================================================
-- 1. MODELO: TABLAS, COLUMNAS, PK, FK Y RESTRICCIONES
-- ============================================================================

-- Ver las 15 tablas y sus motores.
SELECT TABLE_NAME, ENGINE, TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_TYPE, TABLE_NAME;

-- Describir tablas principales (ejecutar individualmente si se desea).
DESCRIBE PRODUCTOS;
DESCRIBE VARIANTES_PRODUCTO;
DESCRIBE INVENTARIO;
DESCRIBE VENTAS;
DESCRIBE DETALLE_VENTA;
DESCRIBE PAGOS;

-- Inventario de claves foráneas.
SELECT TABLE_NAME AS tabla, CONSTRAINT_NAME AS clave_foranea,
       REFERENCED_TABLE_NAME AS tabla_referenciada,
       UPDATE_RULE, DELETE_RULE
FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

-- Inventario de restricciones CHECK: deben aparecer 10.
SELECT tc.TABLE_NAME, tc.CONSTRAINT_NAME, cc.CHECK_CLAUSE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
JOIN INFORMATION_SCHEMA.CHECK_CONSTRAINTS cc
  ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
 AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = DATABASE()
  AND tc.CONSTRAINT_TYPE = 'CHECK'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_NAME;

-- ============================================================================
-- 2. DATOS: RECUENTOS REALES Y CALIDAD
-- ============================================================================

-- Recuento real de filas por tabla (no usar TABLE_ROWS de InnoDB como exacto).
SELECT nombre_tabla, total_registros
FROM registros_tablas
ORDER BY nombre_tabla;

-- Resumen de las tablas de negocio.
SELECT
 (SELECT COUNT(*) FROM PRODUCTOS) AS productos,
 (SELECT COUNT(*) FROM VARIANTES_PRODUCTO) AS variantes,
 (SELECT COUNT(*) FROM SUCURSALES) AS sucursales,
 (SELECT COUNT(*) FROM INVENTARIO) AS registros_inventario,
 (SELECT COUNT(*) FROM CLIENTES) AS clientes,
 (SELECT COUNT(*) FROM VENTAS) AS ventas,
 (SELECT COUNT(*) FROM DETALLE_VENTA) AS lineas_venta,
 (SELECT COUNT(*) FROM PAGOS) AS pagos;

-- Mínimo de 15 filas para tablas que no son de referencia.
SELECT nombre_tabla, total_registros,
       CASE WHEN total_registros >= 15 THEN 'OK' ELSE 'REVISAR' END AS resultado
FROM registros_tablas
WHERE nombre_tabla NOT IN ('CATEGORIAS','SUBCATEGORIAS','PUBLICOS_OBJETIVO')
ORDER BY total_registros, nombre_tabla;

-- Comprobar especialización total y disjunta de productos.
-- Resultado esperado: 0 incidencias.
SELECT COUNT(*) AS productos_con_especializacion_incorrecta
FROM PRODUCTOS p
LEFT JOIN ROPA r ON r.pk_producto = p.pk_producto
LEFT JOIN CALZADO z ON z.pk_producto = p.pk_producto
LEFT JOIN COMPLEMENTOS c ON c.pk_producto = p.pk_producto
WHERE
 (CASE WHEN r.pk_producto IS NULL THEN 0 ELSE 1 END) +
 (CASE WHEN z.pk_producto IS NULL THEN 0 ELSE 1 END) +
 (CASE WHEN c.pk_producto IS NULL THEN 0 ELSE 1 END) <> 1;

-- ============================================================================
-- 3. CONSULTAS PRINCIPALES (01-17)
-- Ejecutar las consultas individualmente durante la explicación.
-- ============================================================================

-- Q01. Productos activos con precio base superior a 50 euros.
SELECT pk_producto, nombre_producto, precio_base, porcentaje_iva, estado_producto
FROM PRODUCTOS
WHERE estado_producto = 'Activo' AND precio_base > 50
ORDER BY precio_base DESC LIMIT 20;

-- Q02. INNER JOIN: producto + subcategoría + categoría.
SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria,
       sc.nombre_subcategoria, p.precio_base
FROM PRODUCTOS p
JOIN SUBCATEGORIAS sc ON p.fk_subcategoria = sc.pk_subcategoria
JOIN CATEGORIAS c ON sc.fk_categoria = c.pk_categoria
ORDER BY c.nombre_categoria, sc.nombre_subcategoria, p.nombre_producto
LIMIT 50;

-- Q03. LEFT JOIN: variantes con stock bajo o sin inventario.
SELECT vp.pk_variante, vp.sku, p.nombre_producto, s.nombre_sucursal,
       COALESCE(i.cantidad_disponible,0) AS stock_actual,
       COALESCE(i.stock_minimo,0) AS stock_minimo,
       CASE WHEN i.pk_inventario IS NULL THEN 'Sin registro de inventario'
            WHEN i.cantidad_disponible <= i.stock_minimo THEN 'Reponer'
            ELSE 'Stock suficiente' END AS situacion_stock
FROM VARIANTES_PRODUCTO vp
JOIN PRODUCTOS p ON vp.fk_producto = p.pk_producto
LEFT JOIN INVENTARIO i ON vp.pk_variante = i.fk_variante
LEFT JOIN SUCURSALES s ON i.fk_sucursal = s.pk_sucursal
WHERE i.pk_inventario IS NULL OR i.cantidad_disponible <= i.stock_minimo
ORDER BY stock_actual, p.nombre_producto LIMIT 100;

-- Q04. Relación N:M: productos y públicos objetivo.
SELECT p.pk_producto, p.nombre_producto,
       GROUP_CONCAT(po.nombre_publico ORDER BY po.nombre_publico SEPARATOR ', ')
         AS publicos_objetivo
FROM PRODUCTOS p
LEFT JOIN PRODUCTO_PUBLICO pp ON p.pk_producto = pp.fk_producto
LEFT JOIN PUBLICOS_OBJETIVO po ON pp.fk_publico = po.pk_publico
GROUP BY p.pk_producto, p.nombre_producto
ORDER BY p.pk_producto LIMIT 50;

-- Q05. Ventas con cliente y sucursal; LEFT JOIN conserva ventas anónimas.
SELECT v.pk_venta, v.fecha_venta, v.canal_venta, v.estado_venta,
       COALESCE(CONCAT(c.nombre,' ',c.apellidos),'Cliente no identificado') AS cliente,
       s.nombre_sucursal, s.ciudad
FROM VENTAS v
LEFT JOIN CLIENTES c ON v.fk_cliente = c.pk_cliente
JOIN SUCURSALES s ON v.fk_sucursal = s.pk_sucursal
ORDER BY v.fecha_venta DESC LIMIT 50;

-- Q06. Rendimiento por sucursal.
SELECT s.pk_sucursal, s.nombre_sucursal, s.ciudad,
       COUNT(DISTINCT v.pk_venta) AS numero_ventas,
       ROUND(SUM(pg.importe),2) AS ingresos_totales,
       ROUND(AVG(pg.importe),2) AS importe_medio_venta
FROM SUCURSALES s
LEFT JOIN VENTAS v ON s.pk_sucursal = v.fk_sucursal
 AND v.estado_venta = 'Completada'
LEFT JOIN PAGOS pg ON v.pk_venta = pg.fk_venta
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY ingresos_totales DESC;

-- Q07. Ingresos por año y mes.
SELECT YEAR(fecha_pago) AS anio, MONTH(fecha_pago) AS numero_mes,
       DATE_FORMAT(fecha_pago,'%Y-%m') AS periodo,
       COUNT(*) AS pagos_realizados, ROUND(SUM(importe),2) AS ingresos_mensuales
FROM PAGOS
WHERE estado_pago = 'Pagado'
GROUP BY YEAR(fecha_pago), MONTH(fecha_pago), DATE_FORMAT(fecha_pago,'%Y-%m')
ORDER BY anio, numero_mes;

-- Q08. Subconsulta escalar no correlacionada: productos sobre la media global.
SELECT pk_producto, nombre_producto, precio_base
FROM PRODUCTOS
WHERE precio_base > (SELECT AVG(precio_base) FROM PRODUCTOS)
ORDER BY precio_base DESC;

-- Q09. CTE: clientes con gasto superior al gasto medio.
WITH gasto_clientes AS (
 SELECT c.pk_cliente, c.nombre, c.apellidos, SUM(pg.importe) AS gasto_total
 FROM CLIENTES c
 JOIN VENTAS v ON c.pk_cliente = v.fk_cliente
 JOIN PAGOS pg ON v.pk_venta = pg.fk_venta
 WHERE pg.estado_pago = 'Pagado'
 GROUP BY c.pk_cliente, c.nombre, c.apellidos
)
SELECT pk_cliente, CONCAT(nombre,' ',apellidos) AS cliente,
       ROUND(gasto_total,2) AS gasto_total
FROM gasto_clientes
WHERE gasto_total > (SELECT AVG(gasto_total) FROM gasto_clientes)
ORDER BY gasto_total DESC LIMIT 50;

-- Q10. Productos más vendidos.
SELECT p.pk_producto, p.nombre_producto, SUM(dv.cantidad) AS unidades_vendidas,
       ROUND(SUM(dv.cantidad*dv.precio_unitario*
         (1+dv.porcentaje_iva/100)),2) AS ingresos_generados
FROM PRODUCTOS p
JOIN VARIANTES_PRODUCTO vp ON p.pk_producto = vp.fk_producto
JOIN DETALLE_VENTA dv ON vp.pk_variante = dv.fk_variante
JOIN VENTAS v ON dv.fk_venta = v.pk_venta
WHERE v.estado_venta = 'Completada'
GROUP BY p.pk_producto, p.nombre_producto
ORDER BY unidades_vendidas DESC, ingresos_generados DESC LIMIT 20;

-- Q11. Window Function: ranking de sucursales por ingresos.
WITH ingresos_sucursal AS (
 SELECT s.pk_sucursal, s.nombre_sucursal, s.ciudad,
        COALESCE(SUM(pg.importe),0) AS ingresos
 FROM SUCURSALES s
 LEFT JOIN VENTAS v ON s.pk_sucursal = v.fk_sucursal
   AND v.estado_venta = 'Completada'
 LEFT JOIN PAGOS pg ON v.pk_venta = pg.fk_venta
 GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
)
SELECT pk_sucursal, nombre_sucursal, ciudad, ROUND(ingresos,2) AS ingresos,
       RANK() OVER (ORDER BY ingresos DESC) AS ranking_ingresos
FROM ingresos_sucursal
ORDER BY ranking_ingresos, nombre_sucursal;

-- Q12. Window Function: ingresos mensuales acumulados.
WITH ingresos_mensuales AS (
 SELECT DATE_FORMAT(fecha_pago,'%Y-%m') AS periodo, SUM(importe) AS ingresos
 FROM PAGOS WHERE estado_pago = 'Pagado'
 GROUP BY DATE_FORMAT(fecha_pago,'%Y-%m')
)
SELECT periodo, ROUND(ingresos,2) AS ingresos_mensuales,
       ROUND(SUM(ingresos) OVER (
         ORDER BY periodo ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ),2) AS ingresos_acumulados
FROM ingresos_mensuales ORDER BY periodo;

-- Q13. Window Function: última venta de cada cliente.
WITH ventas_ordenadas AS (
 SELECT v.pk_venta, v.fk_cliente, v.fecha_venta, v.canal_venta, v.estado_venta,
        ROW_NUMBER() OVER (PARTITION BY v.fk_cliente
          ORDER BY v.fecha_venta DESC, v.pk_venta DESC) AS numero_fila
 FROM VENTAS v WHERE v.fk_cliente IS NOT NULL
)
SELECT c.pk_cliente, CONCAT(c.nombre,' ',c.apellidos) AS cliente,
       vo.pk_venta, vo.fecha_venta, vo.canal_venta, vo.estado_venta
FROM ventas_ordenadas vo JOIN CLIENTES c ON vo.fk_cliente = c.pk_cliente
WHERE vo.numero_fila = 1 ORDER BY vo.fecha_venta DESC LIMIT 50;

-- Q14. Días transcurridos entre venta y pago.
SELECT v.pk_venta, v.fecha_venta, pg.fecha_pago, pg.metodo_pago, pg.estado_pago,
       DATEDIFF(pg.fecha_pago,v.fecha_venta) AS dias_hasta_pago,
       ROUND(pg.importe,2) AS importe_pagado
FROM VENTAS v JOIN PAGOS pg ON v.pk_venta = pg.fk_venta
ORDER BY dias_hasta_pago DESC, v.pk_venta LIMIT 50;

-- Q15. Precio efectivo de la variante y SKU en mayúsculas.
SELECT p.pk_producto, p.nombre_producto, UPPER(vp.sku) AS sku,
       vp.color, vp.talla, vp.precio_variante, p.precio_base,
       COALESCE(vp.precio_variante,p.precio_base) AS precio_final
FROM PRODUCTOS p JOIN VARIANTES_PRODUCTO vp ON p.pk_producto = vp.fk_producto
ORDER BY p.pk_producto, vp.pk_variante LIMIT 50;

-- Q16. Valor estimado del inventario por sucursal.
SELECT s.pk_sucursal, s.nombre_sucursal, s.ciudad,
       COUNT(i.pk_inventario) AS referencias_en_inventario,
       SUM(i.cantidad_disponible) AS unidades_disponibles,
       ROUND(SUM(i.cantidad_disponible *
         COALESCE(vp.precio_variante,p.precio_base)),2) AS valor_estimado_inventario
FROM SUCURSALES s
JOIN INVENTARIO i ON s.pk_sucursal = i.fk_sucursal
JOIN VARIANTES_PRODUCTO vp ON i.fk_variante = vp.pk_variante
JOIN PRODUCTOS p ON vp.fk_producto = p.pk_producto
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY valor_estimado_inventario DESC;

-- Q17. Sucursales con más de 100 ventas completadas.
SELECT s.pk_sucursal, s.nombre_sucursal, COUNT(v.pk_venta) AS ventas_completadas
FROM SUCURSALES s JOIN VENTAS v ON s.pk_sucursal = v.fk_sucursal
WHERE v.estado_venta = 'Completada'
GROUP BY s.pk_sucursal, s.nombre_sucursal
HAVING COUNT(v.pk_venta) > 100
ORDER BY ventas_completadas DESC;

-- ============================================================================
-- 4. CONSULTAS AVANZADAS (18-29)
-- ============================================================================

-- Q18. Subconsulta correlacionada: precio superior a la media de su categoría.
SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria, p.precio_base
FROM PRODUCTOS p
JOIN SUBCATEGORIAS sc ON p.fk_subcategoria = sc.pk_subcategoria
JOIN CATEGORIAS c ON sc.fk_categoria = c.pk_categoria
WHERE p.precio_base > (
 SELECT AVG(p2.precio_base)
 FROM PRODUCTOS p2
 JOIN SUBCATEGORIAS sc2 ON p2.fk_subcategoria = sc2.pk_subcategoria
 WHERE sc2.fk_categoria = sc.fk_categoria
)
ORDER BY c.nombre_categoria, p.precio_base DESC;

-- Q19. EXISTS: productos con alguna variante con stock positivo.
SELECT p.pk_producto, p.nombre_producto
FROM PRODUCTOS p
WHERE EXISTS (
 SELECT 1 FROM VARIANTES_PRODUCTO vp
 JOIN INVENTARIO i ON i.fk_variante = vp.pk_variante
 WHERE vp.fk_producto = p.pk_producto AND i.cantidad_disponible > 0
)
ORDER BY p.pk_producto LIMIT 100;

-- Q20. NOT EXISTS: productos nunca incluidos en detalles de venta.
SELECT p.pk_producto, p.nombre_producto
FROM PRODUCTOS p
WHERE NOT EXISTS (
 SELECT 1 FROM VARIANTES_PRODUCTO vp
 JOIN DETALLE_VENTA dv ON dv.fk_variante = vp.pk_variante
 WHERE vp.fk_producto = p.pk_producto
)
ORDER BY p.pk_producto;

-- Q21. IN: productos de las categorías Ropa y Calzado.
SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria
FROM PRODUCTOS p
JOIN SUBCATEGORIAS sc ON p.fk_subcategoria = sc.pk_subcategoria
JOIN CATEGORIAS c ON sc.fk_categoria = c.pk_categoria
WHERE c.nombre_categoria IN ('Ropa','Calzado')
ORDER BY c.nombre_categoria, p.nombre_producto LIMIT 100;

-- Q22. INTERSECT: clientes con ventas completadas en ambos canales.
SELECT fk_cliente AS pk_cliente FROM VENTAS
WHERE fk_cliente IS NOT NULL AND estado_venta='Completada' AND canal_venta='Online'
INTERSECT
SELECT fk_cliente FROM VENTAS
WHERE fk_cliente IS NOT NULL AND estado_venta='Completada' AND canal_venta='Tienda';

-- Q23. EXCEPT: clientes con ventas, pero sin ninguna venta completada.
SELECT fk_cliente AS pk_cliente FROM VENTAS WHERE fk_cliente IS NOT NULL
EXCEPT
SELECT fk_cliente FROM VENTAS
WHERE fk_cliente IS NOT NULL AND estado_venta='Completada';

-- Q24a. ANY: precio mayor que al menos una media de categoría.
SELECT p.pk_producto, p.nombre_producto, p.precio_base
FROM PRODUCTOS p
WHERE p.precio_base > ANY (
 SELECT AVG(p2.precio_base) FROM PRODUCTOS p2
 JOIN SUBCATEGORIAS sc2 ON p2.fk_subcategoria=sc2.pk_subcategoria
 GROUP BY sc2.fk_categoria
)
ORDER BY p.precio_base DESC LIMIT 50;

-- Q24b. ALL: precio mayor que todas las medias de categoría.
SELECT p.pk_producto, p.nombre_producto, p.precio_base
FROM PRODUCTOS p
WHERE p.precio_base > ALL (
 SELECT AVG(p2.precio_base) FROM PRODUCTOS p2
 JOIN SUBCATEGORIAS sc2 ON p2.fk_subcategoria=sc2.pk_subcategoria
 GROUP BY sc2.fk_categoria
)
ORDER BY p.precio_base DESC;

-- Q25. DENSE_RANK: ranking de productos por precio dentro de categoría.
WITH productos_clasificados AS (
 SELECT p.pk_producto, p.nombre_producto, c.nombre_categoria, p.precio_base,
        DENSE_RANK() OVER (PARTITION BY c.pk_categoria
          ORDER BY p.precio_base DESC) AS posicion_precio
 FROM PRODUCTOS p
 JOIN SUBCATEGORIAS sc ON p.fk_subcategoria=sc.pk_subcategoria
 JOIN CATEGORIAS c ON sc.fk_categoria=c.pk_categoria
)
SELECT * FROM productos_clasificados
WHERE posicion_precio <= 10
ORDER BY nombre_categoria, posicion_precio, nombre_producto;

-- Q26. LAG y LEAD: comparar ingresos del mes anterior y siguiente.
WITH ingresos_mensuales AS (
 SELECT DATE_FORMAT(fecha_pago,'%Y-%m') AS periodo, SUM(importe) AS ingresos
 FROM PAGOS WHERE estado_pago='Pagado'
 GROUP BY DATE_FORMAT(fecha_pago,'%Y-%m')
),
comparativa AS (
 SELECT periodo, ingresos,
        LAG(ingresos) OVER (ORDER BY periodo) AS ingresos_mes_anterior,
        LEAD(ingresos) OVER (ORDER BY periodo) AS ingresos_mes_siguiente
 FROM ingresos_mensuales
)
SELECT periodo, ROUND(ingresos,2) AS ingresos,
       ROUND(ingresos_mes_anterior,2) AS ingresos_mes_anterior,
       ROUND(ingresos-ingresos_mes_anterior,2) AS variacion_vs_mes_anterior,
       ROUND(ingresos_mes_siguiente,2) AS ingresos_mes_siguiente
FROM comparativa ORDER BY periodo;

-- Q27. ROWS frente a RANGE en funciones de ventana.
SELECT pk_pago, DATE(fecha_pago) AS fecha, importe,
       ROUND(SUM(importe) OVER (
         ORDER BY fecha_pago, pk_pago
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ),2) AS acumulado_filas_rows,
       ROUND(SUM(importe) OVER (
         ORDER BY DATE(fecha_pago)
         RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ),2) AS acumulado_fecha_range
FROM PAGOS WHERE estado_pago='Pagado'
ORDER BY fecha_pago, pk_pago LIMIT 100;

-- Q28. Variables de sesión: cambia la ciudad y vuelve a ejecutar.
SET @ciudad = 'Barcelona';
SELECT s.nombre_sucursal, s.ciudad, COUNT(v.pk_venta) AS ventas_registradas
FROM SUCURSALES s LEFT JOIN VENTAS v ON v.fk_sucursal=s.pk_sucursal
WHERE s.ciudad=@ciudad
GROUP BY s.pk_sucursal, s.nombre_sucursal, s.ciudad
ORDER BY ventas_registradas DESC, s.nombre_sucursal;

-- Q29. Tabla temporal de resumen mensual (se elimina al final).
DROP TEMPORARY TABLE IF EXISTS tmp_resumen_ventas_mensuales;
CREATE TEMPORARY TABLE tmp_resumen_ventas_mensuales AS
SELECT DATE_FORMAT(v.fecha_venta,'%Y-%m') AS periodo, v.canal_venta,
       COUNT(DISTINCT v.pk_venta) AS numero_ventas,
       COUNT(dv.pk_detalle) AS lineas_venta
FROM VENTAS v LEFT JOIN DETALLE_VENTA dv ON v.pk_venta=dv.fk_venta
GROUP BY DATE_FORMAT(v.fecha_venta,'%Y-%m'), v.canal_venta;
SELECT * FROM tmp_resumen_ventas_mensuales ORDER BY periodo, canal_venta;
DROP TEMPORARY TABLE IF EXISTS tmp_resumen_ventas_mensuales;

-- ============================================================================
-- 5. TRES VISTAS
-- ============================================================================

SELECT COUNT(*) AS columnas_documentadas FROM info_tablas;
SELECT * FROM info_tablas ORDER BY `Tabla`, posicion_columna LIMIT 30;
SELECT * FROM registros_tablas ORDER BY nombre_tabla;
SELECT * FROM estructura_bbdd ORDER BY tipo_objeto, nombre_objeto;

-- ============================================================================
-- 6. DOS FUNCIONES UDF
-- ============================================================================

-- Esperado: 121.00
SELECT fn_calcular_precio_con_iva(100.00,21.00) AS precio_con_iva;

-- Esperado: AGOTADO | REPOSICION NECESARIA | STOCK SUFICIENTE
SELECT fn_clasificar_stock(0,5) AS caso_1,
       fn_clasificar_stock(3,5) AS caso_2,
       fn_clasificar_stock(12,5) AS caso_3;

-- Aplicación de ambas funciones a datos reales del inventario.
SELECT vp.sku, p.nombre_producto, s.nombre_sucursal,
       i.cantidad_disponible, i.stock_minimo,
       fn_calcular_precio_con_iva(
         COALESCE(vp.precio_variante,p.precio_base),p.porcentaje_iva
       ) AS precio_final_con_iva,
       fn_clasificar_stock(i.cantidad_disponible,i.stock_minimo) AS estado_stock
FROM INVENTARIO i
JOIN VARIANTES_PRODUCTO vp ON i.fk_variante=vp.pk_variante
JOIN PRODUCTOS p ON vp.fk_producto=p.pk_producto
JOIN SUCURSALES s ON i.fk_sucursal=s.pk_sucursal
ORDER BY s.pk_sucursal,vp.pk_variante LIMIT 20;

-- ============================================================================
-- 7. CINCO TRIGGERS: INVENTARIO, DEFINICIÓN Y PRUEBAS NEGATIVAS
-- ============================================================================

-- Mostrar los cinco triggers.
SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, ACTION_TIMING
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA=DATABASE()
ORDER BY EVENT_OBJECT_TABLE, TRIGGER_NAME;

-- Mostrar código de cada trigger (ejecutar por separado).
SHOW CREATE TRIGGER trg_validar_detalle_venta_insert;
SHOW CREATE TRIGGER trg_validar_detalle_venta_update;
SHOW CREATE TRIGGER trg_validar_detalle_venta_delete;
SHOW CREATE TRIGGER trg_validar_pago_insert;
SHOW CREATE TRIGGER trg_validar_pago_update;

-- TEST NEGATIVO INSERT:
-- Se elige una venta Completada y una variante activa.
-- ERROR ESPERADO: Cannot add a detail to a cancelled or completed sale.
SET @venta_completada = (
 SELECT pk_venta FROM VENTAS WHERE estado_venta='Completada' ORDER BY pk_venta LIMIT 1
);
SET @variante_activa = (
 SELECT vp.pk_variante FROM VARIANTES_PRODUCTO vp
 JOIN PRODUCTOS p ON p.pk_producto=vp.fk_producto
 WHERE vp.estado_variante='Activa' AND p.estado_producto='Activo'
 ORDER BY vp.pk_variante LIMIT 1
);
SELECT @venta_completada AS venta_para_prueba, @variante_activa AS variante_para_prueba;
-- Ejecutar esta sentencia individualmente; el trigger debe rechazarla.
-- INSERT INTO DETALLE_VENTA (fk_venta,fk_variante,cantidad,precio_unitario,porcentaje_iva)
-- VALUES (@venta_completada,@variante_activa,1,10.00,21.00);

-- TEST NEGATIVO UPDATE:
-- Se selecciona un detalle que pertenece a una venta completada.
-- ERROR ESPERADO: Cannot modify details of a cancelled or completed sale.
SET @detalle_completado = (
 SELECT dv.pk_detalle FROM DETALLE_VENTA dv
 JOIN VENTAS v ON v.pk_venta=dv.fk_venta
 WHERE v.estado_venta='Completada' ORDER BY dv.pk_detalle LIMIT 1
);
SELECT @detalle_completado AS detalle_para_prueba;
-- Ejecutar individualmente; la sentencia debe ser rechazada y no cambiar datos.
-- UPDATE DETALLE_VENTA SET cantidad=cantidad+1 WHERE pk_detalle=@detalle_completado;

-- TEST NEGATIVO DELETE:
-- ERROR ESPERADO: Cannot delete details of a cancelled or completed sale.
-- Ejecutar individualmente; el trigger debe impedir el borrado.
-- DELETE FROM DETALLE_VENTA WHERE pk_detalle=@detalle_completado;

-- TEST NEGATIVO de pago INSERT:
-- Elegir venta Pendiente sin pago. ERROR ESPERADO:
-- Payment is only allowed for a completed sale.
SET @venta_pendiente = (
 SELECT v.pk_venta FROM VENTAS v
 LEFT JOIN PAGOS p ON p.fk_venta=v.pk_venta
 WHERE v.estado_venta='Pendiente' AND p.pk_pago IS NULL
 ORDER BY v.pk_venta LIMIT 1
);
SELECT @venta_pendiente AS venta_pendiente_para_prueba;
-- Ejecutar individualmente; debe ser rechazada por trg_validar_pago_insert.
-- INSERT INTO PAGOS (fk_venta,metodo_pago,fecha_pago,importe,estado_pago)
-- VALUES (@venta_pendiente,'Tarjeta',NOW(),1.00,'Pagado');

-- TEST NEGATIVO de pago UPDATE:
-- Seleccionar pago existente. Se suma 1 euro para provocar discrepancia.
-- ERROR ESPERADO: Payment amount does not match the sale total.
SET @pago_existente = (
 SELECT pg.pk_pago FROM PAGOS pg
 JOIN VENTAS v ON v.pk_venta=pg.fk_venta
 WHERE v.estado_venta='Completada' ORDER BY pg.pk_pago LIMIT 1
);
SELECT @pago_existente AS pago_para_prueba;
-- Ejecutar individualmente; debe ser rechazada y el importe original se conserva.
-- UPDATE PAGOS SET importe=importe+1.00 WHERE pk_pago=@pago_existente;

-- ============================================================================
-- 8. PROCEDIMIENTO ALMACENADO: PREVISUALIZACIÓN SEGURA
-- ============================================================================

SELECT ROUTINE_NAME, ROUTINE_TYPE
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA=DATABASE()
  AND ROUTINE_NAME='sp_mantenimiento_ventas_pendientes';

-- Vista previa de registros que serían cancelados con antigüedad de 90 días.
-- NO modifica datos.
SELECT v.pk_venta, v.fecha_venta, v.estado_venta
FROM VENTAS v
WHERE v.estado_venta='Pendiente'
  AND v.fecha_venta < DATE_SUB(NOW(),INTERVAL 90 DAY)
  AND NOT EXISTS (SELECT 1 FROM PAGOS p WHERE p.fk_venta=v.pk_venta)
ORDER BY v.fecha_venta;

SELECT COUNT(*) AS ventas_candidatas
FROM VENTAS v
WHERE v.estado_venta='Pendiente'
  AND v.fecha_venta < DATE_SUB(NOW(),INTERVAL 90 DAY)
  AND NOT EXISTS (SELECT 1 FROM PAGOS p WHERE p.fk_venta=v.pk_venta);

-- TEST DE VALIDACIÓN:
-- Ejecutar individualmente. ERROR ESPERADO 1644 / SQLSTATE 45000:
-- "The number of days must be greater than zero."
-- CALL sp_mantenimiento_ventas_pendientes(0,@resultado);
-- SELECT @resultado;

-- NO ejecutar durante la presentación salvo autorización expresa:
-- Esta llamada REAL actualiza ventas pendientes antiguas sin pago.
-- CALL sp_mantenimiento_ventas_pendientes(90,@ventas_canceladas);
-- SELECT @ventas_canceladas AS ventas_canceladas;

-- ============================================================================
-- 9. EVENTO PROGRAMADO
-- ============================================================================

SHOW VARIABLES LIKE 'event_scheduler';

SELECT EVENT_NAME, STATUS, EVENT_TYPE, INTERVAL_VALUE, INTERVAL_FIELD,
       STARTS, LAST_EXECUTED, EVENT_COMMENT
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA=DATABASE()
  AND EVENT_NAME='ev_mantenimiento_ventas_diario';

-- Si event_scheduler está OFF, un administrador puede activarlo globalmente:
-- SET GLOBAL event_scheduler=ON;
-- Requiere privilegios administrativos y afecta al servidor, no solo al esquema.

-- ============================================================================
-- 10. ROLES Y USUARIOS
-- ============================================================================

-- Ver permisos de roles y usuarios (ejecutar con una cuenta autorizada).
SHOW GRANTS FOR 'rol_admin_tienda'@'%';
SHOW GRANTS FOR 'rol_usuario_tienda'@'%';
SHOW GRANTS FOR 'admin_tienda'@'localhost';
SHOW GRANTS FOR 'usuario_tienda'@'localhost';

-- Para demostrar identidad, ejecutar después de conectarse con cada usuario:
-- SELECT CURRENT_USER(), CURRENT_ROLE();
-- SET ROLE DEFAULT;
-- SELECT CURRENT_USER(), CURRENT_ROLE();

-- PRUEBA DE PERMISO DENEGADO:
-- Conectarse como usuario_tienda y ejecutar:
-- DELETE FROM CATEGORIAS WHERE 1=0;
-- ERROR ESPERADO: 1142 - DELETE command denied.
-- La condición WHERE 1=0 evita borrar filas; MySQL comprueba el privilegio igualmente.

-- ============================================================================
-- 11. RESUMEN FINAL DE OBJETOS
-- ============================================================================

SELECT
 (SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE') AS tablas,
 (SELECT COUNT(*) FROM INFORMATION_SCHEMA.VIEWS
  WHERE TABLE_SCHEMA=DATABASE()) AS vistas,
 (SELECT COUNT(*) FROM INFORMATION_SCHEMA.TRIGGERS
  WHERE TRIGGER_SCHEMA=DATABASE()) AS triggers,
 (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES
  WHERE ROUTINE_SCHEMA=DATABASE() AND ROUTINE_TYPE='FUNCTION') AS funciones,
 (SELECT COUNT(*) FROM INFORMATION_SCHEMA.ROUTINES
  WHERE ROUTINE_SCHEMA=DATABASE() AND ROUTINE_TYPE='PROCEDURE') AS procedimientos,
 (SELECT COUNT(*) FROM INFORMATION_SCHEMA.EVENTS
  WHERE EVENT_SCHEMA=DATABASE()) AS eventos;

-- Inventario unificado y legible de objetos.
SELECT tipo_objeto, nombre_objeto, detalle, caracteristica
FROM estructura_bbdd
ORDER BY tipo_objeto, nombre_objeto;

-- FIN DEL GUION DE DEMOSTRACION
-- Recuerda: ejecutar los bloques de prueba negativa individualmente y
-- explicar el error esperado. No ejecutar el CALL real del mantenimiento.
