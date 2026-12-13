# Entrega MF02 — Sistema de Gestión de una Tienda de Moda Omnicanal

**Repositorio:** https://github.com/Habibi1988/Bases-de-Datos-Relacionales-SQL  
**Carpeta del proyecto:** [10-final-project](https://github.com/Habibi1988/Bases-de-Datos-Relacionales-SQL/tree/main/10-final-project)  
**Motor:** MySQL Community Server 8.4.13

## Documentación y modelo

- [Documentación principal del proyecto](README.md)
- [Web del proyecto — español](index.html)
- [Project website — English](index-en.html)
- [Modelo relacional y documentación](relational-model/)
- [Documentación técnica y trazabilidad](documentation/)

## Archivos SQL para entregar

Los scripts se mantienen como archivos independientes dentro de [sql/](sql/). Ejecutarlos en este orden:

1. [01-create-database.sql](sql/01-create-database.sql) — creación de la base de datos.
2. [02-create-tables.sql](sql/02-create-tables.sql) — creación de las 15 tablas.
3. [03-add-constraints.sql](sql/03-add-constraints.sql) — claves y restricciones.
4. [04-insert-reference-data.sql](sql/04-insert-reference-data.sql) — datos de referencia.
5. [05-insert-sample-data.sql](sql/05-insert-sample-data.sql) — datos de ejemplo.
6. [06-queries.sql](sql/06-queries.sql) — consultas SQL principales.
7. [07-views.sql](sql/07-views.sql) — vistas.
8. [08-functions.sql](sql/08-functions.sql) — funciones definidas por el usuario.
9. [09-triggers.sql](sql/09-triggers.sql) — triggers.
10. [10-procedures.sql](sql/10-procedures.sql) — procedimientos almacenados.
11. [11-events.sql](sql/11-events.sql) — eventos programados.
12. [12-users-and-roles.sql](sql/12-users-and-roles.sql) — usuarios y roles.
13. [13-advanced-queries.sql](sql/13-advanced-queries.sql) — consultas avanzadas.
14. [14-diagnostics-and-validation.sql](sql/14-diagnostics-and-validation.sql) — diagnóstico y validación.

> **Importante:** Los scripts SQL se entregan por separado y deben ejecutarse siguiendo el orden indicado. El script de usuarios y roles requiere privilegios administrativos. Revisar las credenciales y los permisos antes de ejecutarlo en otro entorno.

## Alcance del modelo

El diseño lógico contiene 15 tablas: CATEGORIAS, SUBCATEGORIAS, PRODUCTOS, ROPA, CALZADO, COMPLEMENTOS, VARIANTES_PRODUCTO, PUBLICOS_OBJETIVO, PRODUCTO_PUBLICO, SUCURSALES, INVENTARIO, CLIENTES, VENTAS, DETALLE_VENTA y PAGOS.

## Entrega PDF

El documento PDF de entrega MF02 debe acompañar esta carpeta y los 14 archivos SQL al realizar la entrega académica.  
