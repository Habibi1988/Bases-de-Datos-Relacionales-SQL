# Ejercicio 2 — Sistema de ventas | Exercise 2 — Sales System

[Español](#español) · [English](#english)

## Español

### Objetivo

Diseñar e implementar una base de datos relacional para un sistema de ventas con MySQL 8.4. La base de datos almacena clientes, sus teléfonos de contacto, proveedores, categorías de productos, productos, facturas y los productos incluidos en cada factura.

### Base de datos

- Nombre: `ventas`
- Sistema gestor: MySQL 8.4
- Scripts SQL: `sql/`

### Estructura relacional

| Tabla | Finalidad | Clave primaria |
|---|---|---|
| `clientes` | Datos del cliente y dirección | `cif_nif` |
| `telefonos_clientes` | Teléfonos de los clientes | `telefono` |
| `proveedores` | Datos de los proveedores | `cif_nif` |
| `categorias` | Categorías de productos | `id_categoria` |
| `productos` | Productos, stock, precio actual, proveedor y categoría | `id_productos` |
| `facturas` | Cabecera de factura y cliente | `numero_factura` |
| `facturas_productos` | Productos y detalles de venta de cada factura | Compuesta: `numero_factura`, `id_producto` |

### Relaciones principales

- Un cliente puede tener varios números de teléfono.
- Un cliente puede tener varias facturas; cada factura pertenece a un cliente.
- Un proveedor puede suministrar varios productos; cada producto referencia a un proveedor.
- Una categoría puede contener varios productos; cada producto referencia a una categoría.
- Una factura puede contener varios productos y un producto puede aparecer en varias facturas. La tabla intermedia `facturas_productos` almacena la cantidad, el precio aplicado en el momento de la venta y el IVA para cada pareja factura/producto.

### Archivos SQL

- [`schema.sql`](sql/schema.sql): crea la base de datos `ventas` y sus siete tablas, incluidas las claves primarias, las claves foráneas y las restricciones de campos obligatorios.
- [`sample_data.sql`](sql/sample_data.sql): inserta registros de ejemplo en las siete tablas.

### Cómo ejecutar

Ejecuta estos scripts en MySQL Workbench, en este orden y sobre una base de datos nueva o vacía:

1. Abrir y ejecutar `sql/schema.sql`.
2. Abrir y ejecutar `sql/sample_data.sql`.

**Importante:** el script de datos de ejemplo está pensado para ejecutarse una sola vez. Si se vuelve a ejecutar sobre una base de datos ya poblada, pueden producirse errores por claves primarias duplicadas. No elimines ni recrees una base de datos existente únicamente para volver a cargar los datos de ejemplo.

### Nota de modelado

La implementación sigue el diagrama de Access seleccionado por el profesor para este ejercicio. Dos detalles del enunciado escrito no aparecen como atributos en ese diagrama: el nombre de la calle del proveedor y un importe total independiente para cada línea de producto de la factura. Por ese motivo, no se han añadido al esquema. Conviene confirmar con el docente si el enunciado escrito tiene prioridad sobre el diagrama.

### Alcance

Este ejercicio documenta el diseño relacional y su implementación en MySQL. Los registros de ejemplo son datos demostrativos, no información real de clientes o proveedores.

---

## English

### Objective

Design and implement a relational database for a sales system using MySQL 8.4. The database stores customers, their contact telephone numbers, suppliers, product categories, products, invoices and the products included in each invoice.

### Database

- Database name: `ventas`
- DBMS: MySQL 8.4
- SQL scripts: `sql/`

### Relational structure

| Table | Purpose | Primary key |
|---|---|---|
| `clientes` | Customer details and address | `cif_nif` |
| `telefonos_clientes` | Customer telephone numbers | `telefono` |
| `proveedores` | Supplier details | `cif_nif` |
| `categorias` | Product categories | `id_categoria` |
| `productos` | Products, stock, current price, supplier and category | `id_productos` |
| `facturas` | Invoice header and customer | `numero_factura` |
| `facturas_productos` | Products and sale details for each invoice | Composite: `numero_factura`, `id_producto` |

### Main relationships

- One customer can have multiple telephone numbers.
- One customer can have multiple invoices; each invoice belongs to one customer.
- One supplier can supply multiple products; each product references one supplier.
- One category can contain multiple products; each product references one category.
- An invoice can contain multiple products, and a product can appear on multiple invoices. The junction table `facturas_productos` stores quantity, sale-time price and VAT for each invoice/product pair.

### SQL files

- [`schema.sql`](sql/schema.sql): creates the `ventas` database and its seven tables, including primary keys, foreign keys and required-field constraints.
- [`sample_data.sql`](sql/sample_data.sql): inserts example records into the seven tables.

### How to run

Run these scripts in MySQL Workbench in this order, on a **new or empty** database:

1. Open and execute `sql/schema.sql`.
2. Open and execute `sql/sample_data.sql`.

**Important:** The sample-data script is intended to be run once. Running it again against the same populated database can produce duplicate-primary-key errors. Do not drop or recreate an existing database just to rerun the sample data.

### Modelling note

The implementation follows the professor's Access diagram selected for this exercise. Two details in the written brief are not represented as attributes in that diagram: the supplier's street name and a separate line-total amount for each invoice product. They have therefore not been added to this schema. Confirm with the instructor if the written brief takes precedence over the diagram.

### Scope

This exercise documents the relational design and its MySQL implementation. The example records are demonstration data, not real customer or supplier information.
