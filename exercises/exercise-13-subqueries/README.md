# Exercise 13 – Subqueries and CTEs | Ejercicio 13 – Subconsultas y CTE

[Español](#español) | [English](#english)

## Español

### Descripción
Práctica de subconsultas SQL utilizando la base de datos **jardineria**, desde comparaciones básicas hasta expresiones de tabla comunes (CTE).

### Objetivos de aprendizaje
- Utilizar subconsultas en cláusulas `WHERE` y `FROM`.
- Comparar valores con operadores y cuantificadores.
- Comprobar la existencia o ausencia de registros relacionados.
- Reescribir subconsultas mediante `WITH`.

### Contenido del ejercicio
El script contiene 22 apartados organizados en estos bloques:
- Operadores básicos de comparación.
- Operadores `ALL` y `ANY`.
- Operadores `IN` y `NOT IN`.
- Subconsultas correlacionadas con `EXISTS` y `NOT EXISTS`.
- Common Table Expressions mediante `WITH`.

Los ejemplos consultan clientes, productos, empleados, pagos, pedidos, detalles de pedido y oficinas.

### Conceptos SQL
Subconsultas escalares y correlacionadas, `MAX()`, `MIN()`, `SUM()`, `GROUP BY`, `HAVING`, `IN`, `NOT IN`, `ALL`, `ANY`, `EXISTS`, `NOT EXISTS` y CTE.

### Base de datos
`jardineria`.

### Soluciones
Las consultas están en [scripts.sql](scripts.sql).

### Ejecución
Abre el archivo en MySQL Workbench y ejecuta las consultas en la conexión de la base de datos `jardineria`. Puedes ejecutar el script completo o cada apartado por separado.

## English

### Overview
This exercise practises SQL subqueries with the **jardineria** database, from basic comparisons to Common Table Expressions (CTEs).

### Learning objectives
- Use subqueries in `WHERE` and `FROM` clauses.
- Compare values using operators and quantifiers.
- Check whether related records exist or do not exist.
- Rewrite subqueries using `WITH`.

### Exercise contents
The script contains 22 sections grouped into:
- Basic comparison operators.
- `ALL` and `ANY` operators.
- `IN` and `NOT IN` operators.
- Correlated subqueries with `EXISTS` and `NOT EXISTS`.
- Common Table Expressions using `WITH`.

The examples query customers, products, employees, payments, orders, order details and offices.

### SQL concepts
Scalar and correlated subqueries, `MAX()`, `MIN()`, `SUM()`, `GROUP BY`, `HAVING`, `IN`, `NOT IN`, `ALL`, `ANY`, `EXISTS`, `NOT EXISTS` and CTEs.

### Database
`jardineria`.

### Solutions
The queries are available in [scripts.sql](scripts.sql).

### How to run
Open the file in MySQL Workbench and use a connection to the `jardineria` database. You can run the complete script or execute each section individually.
