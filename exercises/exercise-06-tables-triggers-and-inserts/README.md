# Exercise 06 – Tables, Triggers and Data Insertion | Ejercicio 06 – Tablas, triggers e inserción de datos

[Español](#español) | [English](#english)

## Español

### Descripción
Práctica de creación de bases de datos y tablas relacionadas, definición de triggers, inserción de registros y actualización de precios. El ejercicio se basa en el documento proporcionado *Ejercicio6(1).pdf*.

### Objetivos de aprendizaje
- Crear una base de datos y tablas relacionadas mediante claves primarias y foráneas.
- Definir un trigger `BEFORE INSERT` para modificar valores antes de guardar una fila.
- Insertar registros relacionados respetando las restricciones de integridad.
- Actualizar precios con diferentes porcentajes según el fabricante.
- Crear triggers para validar datos en la tabla de empleados de `nomina`.

### Contenido
1. Crear la base de datos `tienda` y las tablas `fabricante` y `producto`.
2. Crear un trigger que convierte el nombre del fabricante a mayúsculas antes de insertar.
3. Insertar los 9 fabricantes y los 11 productos indicados en el enunciado.
4. Aumentar un 15 % los precios de ASUS, LENOVO y SAMSUNG, y un 20 % los del resto.
5. Crear dos triggers en `nomina.empleado` para impedir salarios iguales o inferiores a cero al insertar o actualizar.
6. Crear la base de datos del Ejercicio 5 de UF2 y añadir restricciones y un trigger. **Pendiente:** falta el enunciado del Ejercicio 5 de UF2 para implementar esta parte correctamente.

### Modelo de datos
- `fabricante`: `id_fabricante` (PK), `nombre_fabricante`.
- `producto`: `id_producto` (PK), `nombre_producto`, `precio`, `id_fabricante` (FK).

La relación es uno-a-muchos: un fabricante puede tener varios productos.

### Conceptos SQL
`CREATE DATABASE`, `CREATE TABLE`, `PRIMARY KEY`, `FOREIGN KEY`, `CHECK`, `CREATE TRIGGER`, `BEFORE INSERT`, `BEFORE UPDATE`, `NEW`, `UPPER()`, `SIGNAL SQLSTATE`, `INSERT`, `UPDATE`, `INNER JOIN` y `SHOW TRIGGERS`.

### Bases de datos
- `tienda`: tablas, trigger de mayúsculas, datos y actualización de precios.
- `nomina`: dos triggers de validación de salario.

### Soluciones
El script SQL está en [scripts.sql](scripts.sql).

### Ejecución
1. Ejecuta el script en MySQL Workbench con un usuario que tenga permisos para crear bases de datos, tablas y triggers.
2. Asegúrate de que la base de datos `nomina` y la tabla `empleado` existan antes de ejecutar la parte 5.
3. Ejecuta el script completo **una sola vez** en una base de datos de ejercicio limpia: los INSERT no son duplicados y los aumentos de precio se aplicarían de nuevo si repites esa sección.
4. La parte 6 queda pendiente hasta disponer del enunciado del Ejercicio 5 de UF2.

## English

### Overview
This exercise practises database and related-table creation, trigger definitions, record insertion and price updates. It is based on the supplied *Ejercicio6(1).pdf* document.

### Learning objectives
- Create a database and related tables using primary and foreign keys.
- Define a `BEFORE INSERT` trigger to modify values before a row is stored.
- Insert related records while respecting integrity constraints.
- Update prices using different percentages depending on the manufacturer.
- Create triggers to validate data in the `nomina` employee table.

### Exercise contents
1. Create the `tienda` database and the `fabricante` and `producto` tables.
2. Create a trigger that converts manufacturer names to uppercase before insertion.
3. Insert the 9 manufacturers and 11 products listed in the assignment.
4. Increase prices by 15% for ASUS, LENOVO and SAMSUNG, and by 20% for all other manufacturers.
5. Create two triggers on `nomina.empleado` to reject salaries equal to or below zero on insert or update.
6. Create the database specified in UF2 Exercise 5, add constraints and create a trigger. **Pending:** the UF2 Exercise 5 specification was not supplied, so this part cannot yet be implemented accurately.

### Data model
- `fabricante`: `id_fabricante` (PK), `nombre_fabricante`.
- `producto`: `id_producto` (PK), `nombre_producto`, `precio`, `id_fabricante` (FK).

The relationship is one-to-many: one manufacturer can have multiple products.

### SQL concepts
`CREATE DATABASE`, `CREATE TABLE`, `PRIMARY KEY`, `FOREIGN KEY`, `CHECK`, `CREATE TRIGGER`, `BEFORE INSERT`, `BEFORE UPDATE`, `NEW`, `UPPER()`, `SIGNAL SQLSTATE`, `INSERT`, `UPDATE`, `INNER JOIN` and `SHOW TRIGGERS`.

### Databases
- `tienda`: tables, uppercase trigger, data and price updates.
- `nomina`: two salary-validation triggers.

### Solutions
The SQL script is available in [scripts.sql](scripts.sql).

### How to run
1. Run the script in MySQL Workbench using a user with permission to create databases, tables and triggers.
2. Ensure the `nomina` database and its `empleado` table exist before running part 5.
3. Run the script **only once** on a clean exercise database: the INSERT statements are not duplicates-safe, and repeating the price updates would increase prices again.
4. Part 6 remains pending until the UF2 Exercise 5 assignment is available.
