# Exercise 17 – Cursors and Stored Procedures | Ejercicio 17 – Cursores y procedimientos almacenados

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio calcula bonificaciones escalonadas para empleados a partir del importe total cobrado a través de sus clientes. Se utiliza la base de datos **jardineria**.

### Objetivos de aprendizaje
- Crear un procedimiento almacenado.
- Declarar y utilizar un cursor para recorrer resultados.
- Gestionar el final del cursor mediante un manejador `NOT FOUND`.
- Procesar registros con un bucle `LOOP` y salir mediante `LEAVE`.
- Aplicar condiciones `IF / ELSEIF / ELSE` y calcular importes.

### Reglas de bonificación
El porcentaje se determina según el total cobrado por cada empleado:
- Más de 50.000: 5 %.
- Desde 20.000 hasta 50.000, ambos inclusive: 3 %.
- Menos de 20.000: 1 %.

El importe de la bonificación se calcula y se guarda en la tabla `bonificacion_empleados`.

### Contenido del ejercicio
El procedimiento `sp_calcular_bonificaciones_empleados` recorre los empleados asociados a clientes con pagos registrados, calcula el total cobrado y guarda el porcentaje y el importe de la bonificación. La tabla de resultados se vacía antes de cada ejecución.

### Conceptos SQL
`CREATE PROCEDURE`, cursores (`DECLARE CURSOR`, `OPEN`, `FETCH`, `CLOSE`), `CONTINUE HANDLER`, `NOT FOUND`, `LOOP`, `LEAVE`, `IF`, `SUM()`, `COALESCE()` y `ROUND()`.

### Base de datos
`jardineria`.

### Soluciones
El procedimiento y sus consultas de ejecución están en [scripts.sql](scripts.sql).

### Ejecución
Abre el archivo en MySQL Workbench y ejecuta la definición completa del procedimiento respetando el delimitador `$$`. Después ejecuta `CALL sp_calcular_bonificaciones_empleados();` y consulta la tabla `bonificacion_empleados`.

## English

### Overview
This exercise calculates tiered employee bonuses based on the total amount collected through their customers. It uses the **jardineria** database.

### Learning objectives
- Create a stored procedure.
- Declare and use a cursor to iterate through query results.
- Handle the end of a cursor with a `NOT FOUND` handler.
- Process records with a `LOOP` and exit using `LEAVE`.
- Apply `IF / ELSEIF / ELSE` conditions and calculate amounts.

### Bonus rules
The percentage depends on the total amount collected by each employee:
- More than 50,000: 5%.
- From 20,000 through 50,000, inclusive: 3%.
- Less than 20,000: 1%.

The bonus amount is calculated and stored in the `bonificacion_empleados` table.

### Exercise contents
The `sp_calcular_bonificaciones_empleados` procedure iterates over employees associated with customers who have registered payments, calculates the total collected, and stores the bonus percentage and amount. The results table is cleared before each execution.

### SQL concepts
`CREATE PROCEDURE`, cursors (`DECLARE CURSOR`, `OPEN`, `FETCH`, `CLOSE`), `CONTINUE HANDLER`, `NOT FOUND`, `LOOP`, `LEAVE`, `IF`, `SUM()`, `COALESCE()` and `ROUND()`.

### Database
`jardineria`.

### Solutions
The procedure and its execution queries are available in [scripts.sql](scripts.sql).

### How to run
Open the file in MySQL Workbench and execute the complete procedure definition while preserving the `$$` delimiter. Then run `CALL sp_calcular_bonificaciones_empleados();` and query the `bonificacion_empleados` table.
