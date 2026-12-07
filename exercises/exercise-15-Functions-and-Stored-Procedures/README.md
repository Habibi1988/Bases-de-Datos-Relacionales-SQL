# Exercise 15 – Functions and Stored Procedures | Ejercicio 15 – Funciones y procedimientos almacenados

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio reúne ejemplos de funciones definidas por el usuario, procedimientos almacenados y vistas. El script trabaja con las bases de datos **nomina** y **jardineria**.

### Objetivos de aprendizaje
- Crear y utilizar funciones almacenadas.
- Recibir parámetros y devolver valores mediante `RETURN`.
- Aplicar condiciones `IF` dentro de una función.
- Crear procedimientos almacenados para actualizar datos o devolver consultas.
- Guardar resultados de consultas en vistas.

### Contenido del ejercicio
- Función `nombre_resumido`: genera una versión abreviada del nombre y apellido.
- Función `fx_bonos_mes`: calcula bonificaciones por cumpleaños y aniversario laboral.
- Procedimiento `sp_actualizar_bonos_mes`: actualiza la columna `bono` de los empleados.
- Vista `vista_bonos_del_mes`: presenta los datos de empleados y sus bonificaciones.
- Procedimiento `sp_mayor_limite_credito`: devuelve clientes cuyo límite de crédito supera el parámetro recibido.

### Conceptos SQL
`CREATE FUNCTION`, `CREATE PROCEDURE`, parámetros `IN`, `RETURN`, `IF`, `MONTH()`, `ALTER TABLE`, `UPDATE`, `CREATE VIEW` y `CALL`.

### Bases de datos
- `nomina`: funciones y procedimiento de bonificaciones.
- `jardineria`: procedimiento de límite de crédito.

### Soluciones
El código está en [scripts.sql](scripts.sql).

### Ejecución
Comprueba que las bases de datos `nomina` y `jardineria` estén disponibles. Ejecuta el script en MySQL Workbench. El archivo cambia de base de datos mediante las instrucciones `USE`; para crear rutinas, ejecuta los bloques completos respetando sus delimitadores.

## English

### Overview
This exercise contains examples of user-defined functions, stored procedures and views. The script uses the **nomina** and **jardineria** databases.

### Learning objectives
- Create and use stored functions.
- Accept parameters and return values with `RETURN`.
- Apply `IF` conditions inside a function.
- Create stored procedures to update data or return query results.
- Save query results in views.

### Exercise contents
- `nombre_resumido` function: produces an abbreviated name from a first name and surname.
- `fx_bonos_mes` function: calculates birthday and work-anniversary bonuses.
- `sp_actualizar_bonos_mes` procedure: updates the employees' `bono` column.
- `vista_bonos_del_mes` view: displays employee details and their bonuses.
- `sp_mayor_limite_credito` procedure: returns customers whose credit limit exceeds the supplied parameter.

### SQL concepts
`CREATE FUNCTION`, `CREATE PROCEDURE`, `IN` parameters, `RETURN`, `IF`, `MONTH()`, `ALTER TABLE`, `UPDATE`, `CREATE VIEW` and `CALL`.

### Databases
- `nomina`: bonus functions and procedure.
- `jardineria`: credit-limit procedure.

### Solutions
The code is available in [scripts.sql](scripts.sql).

### How to run
Make sure both the `nomina` and `jardineria` databases are available. Run the script in MySQL Workbench. The file switches databases using `USE`; execute complete routine definitions while preserving their delimiters.
