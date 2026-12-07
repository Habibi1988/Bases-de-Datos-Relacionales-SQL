# Exercise 16 – Stored Procedures and Control Structures | Ejercicio 16 – Procedimientos y estructuras de control

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio practica la creación de procedimientos almacenados y el uso de estructuras de control para validar datos, clasificar resultados y generar fechas. El script utiliza las bases de datos **nomina** y **jardineria**.

### Objetivos de aprendizaje
- Crear procedimientos almacenados con parámetros de entrada y salida.
- Validar la existencia de registros y gestionar casos sin resultados.
- Clasificar valores con `IF / ELSEIF / ELSE` y `CASE`.
- Repetir operaciones mediante bucles `REPEAT`, `WHILE` y `LOOP`.
- Utilizar variables locales, tablas permanentes y tablas temporales.

### Contenido del ejercicio
El script incluye procedimientos para:
1. Consultar empleados por departamento y gestionar departamentos inexistentes o sin empleados.
2. Clasificar el stock de un producto mediante un parámetro `OUT`.
3. Calcular el total pagado por un cliente y asignarle una categoría con `CASE`.
4. Generar un calendario y obtener las fechas sin pedidos mediante `REPEAT`.
5. Repetir la generación del calendario mediante `WHILE`.
6. Repetir la generación del calendario mediante `LOOP` y salir con `LEAVE`.

### Conceptos SQL
Procedimientos almacenados, parámetros `IN` y `OUT`, variables locales, `IF`, `CASE`, `EXISTS`, `COALESCE()`, `REPEAT`, `WHILE`, `LOOP`, `LEAVE`, tablas temporales e `INSERT IGNORE`.

### Bases de datos
- `nomina`: consulta de empleados por departamento.
- `jardineria`: clasificación de productos, pagos de clientes y generación de calendario.

### Soluciones
El código y las pruebas están en [scripts.sql](scripts.sql).

### Ejecución
Asegúrate de que ambas bases de datos estén disponibles. Abre el archivo en MySQL Workbench y ejecuta cada definición de procedimiento como un bloque completo, respetando los delimitadores `$$` o `//`. Después ejecuta las llamadas de prueba correspondientes.

## English

### Overview
This exercise practises stored procedures and control structures to validate data, classify results and generate dates. The script uses the **nomina** and **jardineria** databases.

### Learning objectives
- Create stored procedures with input and output parameters.
- Check whether records exist and handle empty-result cases.
- Classify values using `IF / ELSEIF / ELSE` and `CASE`.
- Repeat operations with `REPEAT`, `WHILE` and `LOOP` loops.
- Use local variables, permanent tables and temporary tables.

### Exercise contents
The script includes procedures to:
1. Retrieve employees by department and handle missing or empty departments.
2. Classify product stock using an `OUT` parameter.
3. Calculate a customer's total payments and assign a category using `CASE`.
4. Generate a calendar and find dates without orders using `REPEAT`.
5. Repeat calendar generation using `WHILE`.
6. Repeat calendar generation using `LOOP` and exit with `LEAVE`.

### SQL concepts
Stored procedures, `IN` and `OUT` parameters, local variables, `IF`, `CASE`, `EXISTS`, `COALESCE()`, `REPEAT`, `WHILE`, `LOOP`, `LEAVE`, temporary tables and `INSERT IGNORE`.

### Databases
- `nomina`: employee lookup by department.
- `jardineria`: product classification, customer payments and calendar generation.

### Solutions
The code and test calls are available in [scripts.sql](scripts.sql).

### How to run
Make sure both databases are available. Open the file in MySQL Workbench and execute each stored procedure definition as a complete block, preserving the `$$` or `//` delimiters. Then run the corresponding test calls.
