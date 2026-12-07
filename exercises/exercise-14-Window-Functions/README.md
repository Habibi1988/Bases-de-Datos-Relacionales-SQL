# Exercise 14 – Window Functions | Ejercicio 14 – Funciones de ventana

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio utiliza funciones de ventana en la base de datos **jardineria** para calcular métricas por grupo y sobre filas ordenadas sin perder el detalle de cada registro.

### Objetivos de aprendizaje
- Calcular promedios por partición con `PARTITION BY`.
- Crear acumulados con marcos `ROWS` y `RANGE`.
- Comparar el comportamiento de filas empatadas en el orden.
- Calcular promedios móviles y sumas deslizantes.
- Asignar rankings dentro de grupos.

### Contenido del ejercicio
1. Promedio de pagos por cliente.
2. Acumulado por cliente usando `ROWS`.
3. Acumulado por cliente usando `RANGE` y observación de empates por fecha.
4. Promedio móvil global de tres filas.
5. Vista de productos y gama, seguida de una suma de tres productos dentro de cada gama.
6. Ranking de precios por gama con `DENSE_RANK()`.

### Conceptos SQL
Funciones de ventana, `OVER()`, `PARTITION BY`, `ORDER BY`, `ROWS`, `RANGE`, `UNBOUNDED PRECEDING`, `CURRENT ROW`, `AVG()`, `SUM()`, `DENSE_RANK()` y vistas.

### Base de datos
`jardineria`.

### Soluciones
Las consultas están en [scripts.sql](scripts.sql).

### Ejecución
Ejecuta el script en MySQL Workbench con la base de datos `jardineria`. La vista `view_producto_gama` se crea en el apartado 5 y se utiliza en los apartados siguientes.

## English

### Overview
This exercise uses window functions with the **jardineria** database to calculate group-level and ordered-row metrics while retaining individual records.

### Learning objectives
- Calculate partition averages with `PARTITION BY`.
- Build running totals with `ROWS` and `RANGE` frames.
- Compare how tied ordering values are handled.
- Calculate moving averages and sliding sums.
- Rank records within groups.

### Exercise contents
1. Average payments per customer.
2. Running total per customer using `ROWS`.
3. Running total per customer using `RANGE`, observing date ties.
4. Global three-row moving average.
5. Create a product-and-range view, then calculate a three-product sliding sum within each range.
6. Rank product prices within each range using `DENSE_RANK()`.

### SQL concepts
Window functions, `OVER()`, `PARTITION BY`, `ORDER BY`, `ROWS`, `RANGE`, `UNBOUNDED PRECEDING`, `CURRENT ROW`, `AVG()`, `SUM()`, `DENSE_RANK()` and views.

### Database
`jardineria`.

### Solutions
The queries are available in [scripts.sql](scripts.sql).

### How to run
Run the script in MySQL Workbench using the `jardineria` database. The `view_producto_gama` view is created in section 5 and used by the following sections.
