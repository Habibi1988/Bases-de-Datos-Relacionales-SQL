# Implementación SQL | SQL Implementation

[Español](#español) · [English](#english)

## Español

Esta carpeta contiene los scripts SQL de creación, carga, consulta, diagnóstico y administración de la base de datos del proyecto final: **Gestión Omnicanal de una Tienda de Moda**.

La base de datos se llama `tienda_moda_omnicanal`, utiliza MySQL 8.4.13 y contiene 15 tablas.

### Scripts disponibles

| Archivo | Contenido |
|---|---|
| [01-create-database.sql](01-create-database.sql) | Creación de la base de datos y selección del esquema |
| [02-create-tables.sql](02-create-tables.sql) | Creación de las 15 tablas, claves primarias y claves foráneas |
| [03-add-constraints.sql](03-add-constraints.sql) | Incorporación de 10 restricciones CHECK |
| [04-insert-reference-data.sql](04-insert-reference-data.sql) | Inserción de categorías, subcategorías y públicos objetivo |
| [05-insert-sample-data.sql](05-insert-sample-data.sql) | Generación e inserción de datos de prueba |
| [06-queries.sql](06-queries.sql) | 17 consultas de selección y análisis |
| [07-views.sql](07-views.sql) | Tres vistas de metadatos |
| [08-functions.sql](08-functions.sql) | Dos funciones definidas por el usuario |
| [09-triggers.sql](09-triggers.sql) | Cinco triggers para validar detalles de venta y pagos |
| [10-procedures.sql](10-procedures.sql) | Procedimiento almacenado de mantenimiento con transacción |
| [11-events.sql](11-events.sql) | Evento programado de mantenimiento diario |
| [12-users-and-roles.sql](12-users-and-roles.sql) | Creación de roles, usuarios y asignación de permisos |
| [13-advanced-queries.sql](13-advanced-queries.sql) | 12 consultas avanzadas: subconsultas correlacionadas, EXISTS, NOT EXISTS, IN, INTERSECT, EXCEPT, ANY, ALL y funciones de ventana |
| [14-diagnostics-and-validation.sql](14-diagnostics-and-validation.sql) | Comprobaciones de solo lectura sobre estructura, datos, metadatos y objetos SQL |

### Documentación complementaria

- [Matriz de trazabilidad IFCD47](../documentation/Matriz-Trazabilidad-IFCD47.md)
- [Plan de pruebas y validación](../documentation/Plan-Pruebas-y-Validacion.md)
- [Guía de instalación y ejecución](../documentation/Guia-Instalacion-y-Ejecucion.md)

### Orden de ejecución

Los scripts están numerados para reflejar sus dependencias. En una instalación nueva, ejecuta del 01 al 12 en orden. Los scripts 13 y 14 son complementarios: el 13 amplía las consultas y el 14 realiza comprobaciones de solo lectura. Los scripts de creación y carga de datos utilizan comprobaciones de existencia o mecanismos de inserción repetible en los casos previstos; aun así, revisa el contenido de cada script antes de volver a ejecutarlo en una base de datos que ya tenga datos.

### Requisitos y comprobaciones

- MySQL Server 8.4.13 o una versión compatible.
- Ejecutar los scripts con una cuenta que disponga de los permisos adecuados.
- Para el evento programado, el parámetro global `event_scheduler` debe estar activado.
- Los scripts 10 y 11 crean la rutina y el evento. La prueba funcional del procedimiento debe realizarse de forma controlada, revisando primero qué ventas cumplen los criterios para evitar modificar datos de muestra no destinados a la prueba.
- El script 12 crea los roles `rol_admin_tienda` y `rol_usuario_tienda`, además de los usuarios correspondientes. MySQL genera contraseñas aleatorias; guárdalas de forma segura y **no las publiques ni las incluyas en GitHub**.

### Validaciones realizadas

- Se verificó la existencia de las 15 tablas, tres vistas, diez restricciones CHECK, cinco triggers, tres rutinas y un evento.
- Las dos funciones definidas por el usuario se probaron con valores normales, límites y entradas NULL.
- Se probaron los cinco triggers: las reglas de detalle para ventas Pendiente, Completada y Cancelada, y las validaciones de pago para ventas completadas e importes coincidentes.
- Se verificaron la creación del evento, su estado ENABLED y el parámetro `event_scheduler` en ON.
- Se verificaron los roles, los usuarios y sus roles predeterminados. La prueba de inicio de sesión con cada cuenta forma parte de la revisión final.

Consulta también el [resumen del proyecto](../README.md), el [modelo relacional](../relational-model/Modelo-Relacional-Tienda-Moda.md) y el [análisis de normalización](../documentation/Normalizacion-Tienda-Moda.md).

---

## English

This folder contains the SQL scripts for creating, loading, querying and administering the final-project database: **Omnichannel Fashion Retail Management**.

The database is named `tienda_moda_omnicanal`, runs on MySQL 8.4.13 and contains 15 tables.

### Available scripts

| File | Contents |
|---|---|
| [01-create-database.sql](01-create-database.sql) | Database creation and schema selection |
| [02-create-tables.sql](02-create-tables.sql) | Creation of all 15 tables, primary keys and foreign keys |
| [03-add-constraints.sql](03-add-constraints.sql) | Addition of ten CHECK constraints |
| [04-insert-reference-data.sql](04-insert-reference-data.sql) | Insertion of categories, subcategories and target audiences |
| [05-insert-sample-data.sql](05-insert-sample-data.sql) | Generation and insertion of sample data |
| [06-queries.sql](06-queries.sql) | 17 selection and analytical queries |
| [07-views.sql](07-views.sql) | Three metadata views |
| [08-functions.sql](08-functions.sql) | Two user-defined functions |
| [09-triggers.sql](09-triggers.sql) | Five triggers validating sale details and payments |
| [10-procedures.sql](10-procedures.sql) | Transactional maintenance stored procedure |
| [11-events.sql](11-events.sql) | Scheduled daily maintenance event |
| [12-users-and-roles.sql](12-users-and-roles.sql) | Creation of roles and users, and privilege assignment |
| [13-advanced-queries.sql](13-advanced-queries.sql) | 12 advanced queries covering correlated subqueries, EXISTS, NOT EXISTS, IN, INTERSECT, EXCEPT, ANY, ALL and window functions |
| [14-diagnostics-and-validation.sql](14-diagnostics-and-validation.sql) | Read-only checks for schema structure, data quality, metadata and SQL objects |

### Additional documentation

- [IFCD47 traceability matrix](../documentation/Matriz-Trazabilidad-IFCD47.md)
- [Test and validation plan](../documentation/Plan-Pruebas-y-Validacion.md)
- [Installation and execution guide](../documentation/Guia-Instalacion-y-Ejecucion.md)

### Execution order

The scripts are numbered to reflect their dependencies. For a new installation, execute them in order from 01 to 12. The creation and sample-data scripts use existence checks or repeatable insertion mechanisms where intended; nevertheless, review each script before running it again against a database that already contains data.

### Requirements and checks

- MySQL Server 8.4.13 or a compatible version.
- Run the scripts using an account with the required privileges.
- The global `event_scheduler` setting must be enabled for the scheduled event to run.
- Scripts 10 and 11 create the stored routine and event. The procedure's functional test should be performed in a controlled manner, first checking which sales meet its criteria so that sample records not intended for testing are not modified.
- Script 12 creates the `rol_admin_tienda` and `rol_usuario_tienda` roles, as well as their corresponding users. MySQL generates random passwords; store them securely and **never publish or commit them to GitHub**.

### Completed validations

- Verified the existence of 15 tables, three views, ten CHECK constraints, five triggers, three routines and one event.
- Tested both user-defined functions with normal values, boundary values and NULL inputs.
- Tested all five triggers: sale-detail rules for Pendiente, Completada and Cancelada sales, and payment validation for completed sales and matching amounts.
- Verified event creation, its ENABLED status and the `event_scheduler` setting being ON.
- Verified roles, user accounts and their default roles. Logging in with each account remains part of the final review.

Also see the [project overview](../README.md), [relational model](../relational-model/Modelo-Relacional-Tienda-Moda.md) and [normalization analysis](../documentation/Normalizacion-Tienda-Moda.md).
