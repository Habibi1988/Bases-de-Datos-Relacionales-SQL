# Matriz de trazabilidad del proyecto final — IFCD47

## Propósito

Esta matriz relaciona el proyecto **Sistema de Gestión de una Tienda de Moda Omnicanal** con los temas de los 20 ejercicios del curso. No pretende convertir los 20 ejercicios en un único sistema: identifica qué conocimientos se aplican directamente, cuáles se adaptan al dominio de la tienda y cuáles no conviene forzar porque no aportan valor funcional.

## Ejercicios 1–5: modelado E/R y transformación relacional

| Ejercicio | Conceptos del curso | Aplicación en el proyecto final | Cobertura |
|---|---|---|---|
| 1. Artículos y encargos | Entidades, atributos, direcciones múltiples, relaciones N:M, atributos de relación y relación recursiva | Productos, ventas, detalles, inventario por variante/sucursal y relación N:M producto/público | Adaptación parcial; fábricas y direcciones múltiples no pertenecen al alcance |
| 2. Sistema de ventas | Clientes, teléfonos, proveedores, facturas, cabecera y líneas | CLIENTES, VENTAS, DETALLE_VENTA y PAGOS separan cabecera, líneas y pago; se conserva precio e IVA histórico | Aplicación directa del patrón cabecera/detalle; no se modelan proveedores ni teléfonos múltiples |
| 3. Carreteras | Entidades dependientes, relaciones complejas, orden y atributos de relación | VARIANTES_PRODUCTO, INVENTARIO y DETALLE_VENTA modelan entidades relacionadas y atributos propios | Conceptos aplicados; la red geográfica no forma parte del dominio |
| 4. Sistema de vuelos | Cardinalidades mínimas/máximas, relaciones N:M, entidades asociativas y orden de escalas | PRODUCTO_PUBLICO e INVENTARIO resuelven relaciones mediante tablas asociativas; DETALLE_VENTA representa líneas de venta | Aplicación parcial; no se añaden aeropuertos ni itinerarios |
| 5. Transporte de mercancías | Especialización ISA total y disjunta, entidades débiles, claves compuestas y relaciones N:M | PRODUCTOS se especializa en ROPA, CALZADO y COMPLEMENTOS; PRODUCTO_PUBLICO e INVENTARIO implementan asociaciones | ISA se refleja en el modelo conceptual; su regla total/disjunta requiere validación adicional |

## Ejercicios 6–14: SQL y consultas

| Ejercicio | Tema | Evidencia en el proyecto | Cobertura |
|---|---|---|---|
| 6. Tablas, triggers e inserciones | DDL, PK/FK, CHECK, triggers, INSERT y UPDATE | Scripts 02–05 y 09 | Directa |
| 7. Consultas sencillas | SELECT, filtros y ordenación | Script 06, consultas 01 y 15 | Directa |
| 8. Consultas sencillas | Recuperación de datos sobre Jardinería | Consultas equivalentes adaptadas al dominio de tienda | Adaptación; no se replica el esquema Jardinería |
| 9. INNER/OUTER JOIN | INNER JOIN, LEFT JOIN, SELF JOIN, NOT EXISTS y registros sin correspondencia | Script 06, consultas 02–06; script 13, consultas EXISTS/NOT EXISTS | Directa para INNER/LEFT y anti-joins; SELF JOIN no es natural en el modelo actual |
| 10. Vistas, tablas y variables de sesión | VIEW, CTAS y variables de sesión | Script 07; script 13, consultas 28–29 | Directa |
| 11. Datos agrupados | COUNT, AVG, SUM, MIN, MAX, GROUP BY y HAVING | Script 06, consultas 04, 06, 07, 10, 16 y 17 | Directa |
| 12. Operaciones de conjunto | UNION, INTERSECT y EXCEPT | Script 07 usa UNION ALL; script 13, consultas 22–23 | Directa |
| 13. Subconsultas | Escalares, correlacionadas, ALL, ANY, IN, EXISTS, NOT EXISTS y CTE | Script 06, consultas 08–09; script 13, consultas 18–24 | Directa |
| 14. Funciones de ventana | PARTITION BY, ROWS, RANGE, DENSE_RANK, LAG y LEAD | Script 06, consultas 11–13; script 13, consultas 25–27 | Directa y ampliada |

## Ejercicios 15–20: programación y administración

| Ejercicio | Tema | Evidencia en el proyecto | Cobertura |
|---|---|---|---|
| 15. Funciones y procedimientos | UDF, parámetros, RETURN, IF y procedimientos | Script 08 y sp_mantenimiento_ventas_pendientes | Directa |
| 16. Procedimientos y estructuras de control | IN/OUT, IF, CASE, bucles y tablas temporales | El procedimiento usa IN/OUT, IF y transacción; script 13 usa una tabla temporal | Parcial; no se añaden bucles artificiales |
| 17. Cursores | CURSOR, FETCH, NOT FOUND, LOOP y LEAVE | No se utiliza cursor en el sistema principal | No incorporado: las operaciones del proyecto se resuelven mejor con consultas basadas en conjuntos |
| 18. Procedimientos y transacciones | START TRANSACTION, COMMIT, ROLLBACK y handlers | Script 10 usa transacción y EXIT HANDLER con ROLLBACK y RESIGNAL | Directa |
| 19. Gestión de usuarios | CREATE USER, roles, GRANT, mínimo privilegio y SHOW GRANTS | Script 12 crea dos roles, dos usuarios y asigna permisos | Directa |
| 20. Eventos MySQL | Event Scheduler, CREATE EVENT, recurrencia y metadatos | Script 11 crea mantenimiento diario y documenta event_scheduler | Directa |

## Criterios de diseño

- El proyecto debe demostrar el dominio de los conceptos, no mezclar entidades de dominios incompatibles.
- No se añaden fábricas, carreteras, aeropuertos, vuelos ni viajes de mercancías a una tienda de moda.
- No se incorpora un cursor solo para demostrar su sintaxis: para recuentos, clasificación de inventario y agregaciones, las operaciones basadas en conjuntos son más claras y escalables.
- Las restricciones de participación mínima y la especialización ISA total/disjunta necesitan comprobaciones adicionales; una FK desde el subtipo al supertipo no garantiza que todo producto pertenezca a un subtipo.
- La presencia de una consulta u objeto en un archivo no demuestra por sí sola que se haya ejecutado correctamente. La evidencia de validación se documenta por separado.

## Evidencias y validación

- Implementación principal: [scripts SQL](../sql/).
- Consultas ampliadas: [13-advanced-queries.sql](../sql/13-advanced-queries.sql).
- Diagnóstico de solo lectura: [14-diagnostics-and-validation.sql](../sql/14-diagnostics-and-validation.sql).
- Plan de pruebas: [Plan de pruebas y validación](Plan-Pruebas-y-Validacion.md).
