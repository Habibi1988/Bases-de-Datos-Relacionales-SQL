# Ejercicio 11 — Consultas de datos agrupados

[Español](#español) | [English](#english)

## Español

Este ejercicio reúne 24 consultas SQL centradas en el cálculo de valores agregados, la agrupación de registros y el filtrado de resultados agrupados.

### Temas principales

- Funciones de agregación: `COUNT()`, `AVG()`, `SUM()`, `MIN()` y `MAX()`
- Agrupación de registros con `GROUP BY`
- Ordenación de resultados con `ORDER BY`
- Filtrado de registros con `WHERE`
- Filtrado de grupos con `HAVING`
- Combinación de tablas mediante `INNER JOIN` y `LEFT JOIN`
- Cálculo de edades a partir de fechas de nacimiento

### Ejercicios

1. Contar el número total de empleados.
2. Contar el número total de departamentos.
3. Calcular el sueldo medio de todos los empleados.
4. Identificar al empleado más joven.
5. Identificar al empleado de mayor edad.
6. Contar los empleados por estado civil.
7. Contar los empleados contratados en cada año.
8. Obtener el producto más caro.
9. Calcular la suma de los salarios por departamento.
10. Calcular la suma de los salarios por sexo.
11. Contar los empleados cuyo cargo es Asistente.
12. Calcular la media de hijos por sexo y estado civil.
13. Obtener el sueldo mínimo de los Analistas.
14. Obtener el sueldo máximo de los Analistas.
15. Mostrar sueldo máximo, mínimo, promedio y número de empleados por cargo.
16. Mostrar sueldo máximo, mínimo, promedio y número de empleados por departamento, ordenado por sueldo promedio descendente.
17. Mostrar edad máxima, mínima, promedio y número de empleados en los departamentos cuya edad promedio supera los 45 años.
18. Contar los empleados con un sueldo mayor o igual a 1800 €.
19. Contar los empleados con una edad menor o igual a 28 años.
20. Listar los departamentos cuya edad promedio es mayor o igual a 35 años.
21. Listar los cargos que tienen cinco o más empleados.
22. Listar los departamentos cuya edad promedio supera los 40 años.
23. Contar los empleados de cada departamento, incluidos los departamentos sin empleados, y ordenar el resultado de forma descendente.
24. Explicar las diferencias entre las cláusulas `WHERE` y `HAVING`.

### Bases de datos

- `nomina`: consultas sobre empleados, departamentos y cargos.
- `jardineria`: consulta sobre el producto con el precio de venta más alto (ejercicio 8).

### Conceptos importantes

- `WHERE` filtra filas antes de la agrupación.
- `HAVING` filtra grupos después de aplicar `GROUP BY`.
- Para incluir departamentos sin empleados en el ejercicio 23, se utiliza `LEFT JOIN` desde `departamento` hacia `empleado` y `COUNT(e.pk_empleado)` para que los departamentos sin coincidencias muestren cero.
- La edad se calcula a partir de `fecha_nacimiento` mediante `TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())`.

### Notas

Las bases de datos del curso están organizadas por separado en la carpeta [`databases/`](../../databases/). Esta carpeta contiene los ejercicios y sus scripts SQL y documentación de apoyo.

---

## English

This exercise contains 24 SQL queries focused on aggregate calculations, grouping records, and filtering grouped results.

### Main topics

- Aggregate functions: `COUNT()`, `AVG()`, `SUM()`, `MIN()`, and `MAX()`
- Grouping records with `GROUP BY`
- Sorting results with `ORDER BY`
- Filtering individual rows with `WHERE`
- Filtering groups with `HAVING`
- Joining tables with `INNER JOIN` and `LEFT JOIN`
- Calculating ages from dates of birth

### Exercises

1. Count the total number of employees.
2. Count the total number of departments.
3. Calculate the average salary of all employees.
4. Identify the youngest employee.
5. Identify the oldest employee.
6. Count employees by marital status.
7. Count employees hired in each year.
8. Find the most expensive product.
9. Calculate the sum of salaries by department.
10. Calculate the sum of salaries by sex.
11. Count employees whose job title is Assistant.
12. Calculate the average number of children by sex and marital status.
13. Find the lowest salary among Analysts.
14. Find the highest salary among Analysts.
15. Show the maximum, minimum and average salary, and employee count by job title.
16. Show the maximum, minimum and average salary, and employee count by department, sorted by descending average salary.
17. Show the maximum, minimum and average age, and employee count for departments with an average age above 45.
18. Count employees earning at least €1,800.
19. Count employees aged 28 or younger.
20. List departments whose average employee age is at least 35.
21. List job titles with five or more employees.
22. List departments whose average employee age is above 40.
23. Count employees in each department, including departments with no employees, and sort the result in descending order.
24. Explain the differences between the `WHERE` and `HAVING` clauses.

### Databases

- `nomina`: queries about employees, departments, and job titles.
- `jardineria`: query for the product with the highest sale price (exercise 8).

### Key concepts

- `WHERE` filters rows before grouping.
- `HAVING` filters groups after `GROUP BY`.
- To include departments with no employees in exercise 23, use a `LEFT JOIN` from `departamento` to `empleado` and `COUNT(e.pk_empleado)`, so departments without matching employees return zero.
- Calculate age from `fecha_nacimiento` with `TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE())`.

### Notes

The course databases are organized separately in the [`databases/`](../../databases/) folder. This folder contains the exercises, their SQL scripts, and supporting documentation.
