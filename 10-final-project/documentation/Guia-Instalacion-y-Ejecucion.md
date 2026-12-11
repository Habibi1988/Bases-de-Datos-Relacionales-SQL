# Guía de instalación, ejecución y mantenimiento

## Requisitos

- MySQL Community Server 8.4.x (desarrollado y documentado con 8.4.13).
- MySQL Workbench 8.x o cliente SQL compatible.
- Permisos para crear esquemas, tablas, vistas, rutinas, triggers, eventos, roles y usuarios.
- Para ejecutar el evento automáticamente, el servidor debe tener event_scheduler=ON.

## Orden de instalación

Ejecutar los scripts en este orden, preferiblemente en una base de datos nueva:

| Orden | Archivo | Resultado |
|---:|---|---|
| 01 | 01-create-database.sql | Crea y selecciona tienda_moda_omnicanal |
| 02 | 02-create-tables.sql | Crea las 15 tablas, PK, FK y restricciones UNIQUE |
| 03 | 03-add-constraints.sql | Añade restricciones CHECK |
| 04 | 04-insert-reference-data.sql | Inserta datos de referencia |
| 05 | 05-insert-sample-data.sql | Inserta datos de prueba |
| 06 | 06-queries.sql | Ejecuta las 17 consultas principales |
| 07 | 07-views.sql | Crea las tres vistas de metadatos |
| 08 | 08-functions.sql | Crea y prueba las dos UDF |
| 09 | 09-triggers.sql | Crea los cinco triggers |
| 10 | 10-procedures.sql | Crea el procedimiento transaccional |
| 11 | 11-events.sql | Crea el evento diario |
| 12 | 12-users-and-roles.sql | Crea roles y usuarios |
| 13 | 13-advanced-queries.sql | Consultas avanzadas de solo lectura |
| 14 | 14-diagnostics-and-validation.sql | Comprobaciones estructurales y de calidad |

Los scripts 13 y 14 no sustituyen a los scripts de instalación. El script 13 utiliza variables de sesión y una tabla temporal; el script 14 es de diagnóstico y no repara datos.

## Advertencias antes de ejecutar

- CREATE TABLE IF NOT EXISTS no actualiza la estructura de una tabla que ya existe.
- El script de datos de muestra usa identificadores explícitos y operaciones de inserción repetibles, pero revisa el estado de la base de datos antes de volver a cargarlo.
- Los scripts de triggers, funciones, procedimientos y eventos recrean objetos con sus nombres; comprueba el esquema seleccionado.
- El script de usuarios genera contraseñas aleatorias. Guárdalas en un gestor seguro y nunca en GitHub.
- La activación global de event_scheduler puede requerir privilegios administrativos y afecta al servidor, no solo a este esquema.
- El procedimiento de mantenimiento cambia el estado de ventas antiguas. Revisa primero la consulta de previsualización incluida en el script 10.
- No ejecutar pruebas de rechazo o de borrado sobre datos que se quieran conservar.

## Verificación posterior

1. Ejecutar el script 14 y revisar cada recuento e incidencia.
2. Seguir el Plan de pruebas y validación.
3. Guardar capturas y resultados no sensibles en results/.
4. Registrar fecha, versión de MySQL, prueba, resultado y evidencia.
5. Actualizar el estado del README y de la web únicamente después de verificar cada paso.

## Recuperación y repetición

Para repetir pruebas, utilizar una base de datos separada o crear registros de prueba identificables. No incluir un comando genérico DROP DATABASE en la guía de ejecución: podría borrar datos de forma irreversible.
