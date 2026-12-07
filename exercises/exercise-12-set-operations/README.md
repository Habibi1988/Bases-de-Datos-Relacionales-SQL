# Exercise 12 – Set Operations | Ejercicio 12 – Operaciones de conjunto

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio trabaja con operaciones de conjuntos en SQL sobre la base de datos **jardineria**.

### Objetivos de aprendizaje
- Combinar resultados de consultas mediante `UNION`.
- Comparar conjuntos de resultados mediante `EXCEPT` e `INTERSECT`.
- Crear y consultar vistas para reutilizar resultados.
- Relacionar clientes, empleados, oficinas, pedidos y pagos.

### Contenido del ejercicio
1. Crear la vista `vista_contactos` con datos de clientes y empleados.
2. Crear la vista `clientes_morosos` para identificar clientes con pedidos entregados y sin pagos.
3. Consultar los datos de esos clientes mediante `INNER JOIN`.
4. Crear `clientes_con_pagos` y mostrar los datos de clientes, fechas e importes de pago.

### Conceptos SQL
`UNION`, `EXCEPT`, `INTERSECT`, `CREATE OR REPLACE VIEW`, `INNER JOIN`, `LPAD()`, `CONCAT()` y `LEFT()`.

### Base de datos
`jardineria`.

### Soluciones
Las consultas están en [scripts.sql](scripts.sql).

### Ejecución
Abre el archivo en MySQL Workbench, selecciona la conexión que contiene la base de datos `jardineria` y ejecuta el script. Las vistas se crean en esa base de datos.

## English

### Overview
This exercise practises SQL set operations using the **jardineria** database.

### Learning objectives
- Combine query results with `UNION`.
- Compare result sets with `EXCEPT` and `INTERSECT`.
- Create and query views to reuse results.
- Work with customer, employee, office, order and payment data.

### Exercise contents
1. Create `vista_contactos` from customer and employee information.
2. Create `clientes_morosos` to identify customers with delivered orders and no payments.
3. Retrieve those customers' details using `INNER JOIN`.
4. Create `clientes_con_pagos` and display customer details, payment dates and amounts.

### SQL concepts
`UNION`, `EXCEPT`, `INTERSECT`, `CREATE OR REPLACE VIEW`, `INNER JOIN`, `LPAD()`, `CONCAT()` and `LEFT()`.

### Database
`jardineria`.

### Solutions
The queries are available in [scripts.sql](scripts.sql).

### How to run
Open the script in MySQL Workbench, select the connection containing the `jardineria` database, and execute the script. The views will be created in that database.
