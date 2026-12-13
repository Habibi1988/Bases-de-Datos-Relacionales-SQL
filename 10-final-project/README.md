# Proyecto final — Base de datos para una tienda de moda omnicanal | Final Project — Omnichannel Fashion Retail Database

[Español](#español) · [English](#english)

## Español

### Identificación
**Diseño e Implementación de una Base de Datos para la Gestión Omnicanal de Productos, Inventario y Ventas de una Tienda de Moda**

Proyecto académico desarrollado con **MySQL 8.4.13** para modelar y gestionar productos, variantes, inventario, clientes, ventas y pagos en una tienda de moda con canales online y físicos.

### Alcance y reglas de negocio
- Especializaciones de producto: `ROPA`, `CALZADO` y `COMPLEMENTOS`.
- El modelo conceptual define la especialización ISA como **Total y Disjunta**: cada producto debe pertenecer exactamente a uno de los tres subtipos. Esta regla requiere validación adicional a las claves foráneas.
- Los públicos objetivo son independientes del tipo de producto: Hombre, Mujer, Unisex e Infantil.
- Un producto puede dirigirse a varios públicos mediante `PRODUCTO_PUBLICO`.
- Cada variante pertenece a un producto y tiene un SKU único. Talla y color pueden ser NULL cuando no sean aplicables.
- El inventario se controla por variante y sucursal; la combinación variante/sucursal es única.
- Una venta en tienda puede no tener un cliente identificado.
- Cada venta está asociada a una sucursal física, incluida la sucursal que prepara los pedidos online.
- Una venta puede tener como máximo un registro de pago.
- `DETALLE_VENTA` conserva el precio unitario y el IVA aplicados históricamente.

**Nota de integridad:** las claves foráneas actuales no garantizan por sí solas que todo producto tenga al menos una variante ni que toda venta tenga al menos una línea de detalle. La especialización ISA Total y Disjunta también requiere validación adicional. Estas limitaciones deben tenerse en cuenta al evaluar la implementación.

### Modelo relacional
El modelo contiene **15 tablas**: `CATEGORIAS`, `SUBCATEGORIAS`, `PRODUCTOS`, `ROPA`, `CALZADO`, `COMPLEMENTOS`, `VARIANTES_PRODUCTO`, `PUBLICOS_OBJETIVO`, `PRODUCTO_PUBLICO`, `SUCURSALES`, `INVENTARIO`, `CLIENTES`, `VENTAS`, `DETALLE_VENTA` y `PAGOS`.

### Implementación SQL
Los **14 scripts SQL** se encuentran en [sql/](sql/):

| Script | Contenido |
|---|---|
| 01 | Creación de la base de datos |
| 02 | Creación de las 15 tablas |
| 03 | Diez restricciones CHECK |
| 04 | Datos de referencia |
| 05 | Datos de prueba |
| 06 | 17 consultas analíticas y de selección |
| 07 | Tres vistas de metadatos |
| 08 | Dos funciones definidas por el usuario (UDF) |
| 09 | Cinco triggers |
| 10 | Procedimiento almacenado transaccional |
| 11 | Evento de mantenimiento diario |
| 12 | Dos roles, dos usuarios y permisos |
| 13 | 12 consultas avanzadas: subconsultas correlacionadas, EXISTS, NOT EXISTS, IN, INTERSECT, EXCEPT, ANY, ALL, DENSE_RANK, LAG, LEAD, ROWS/RANGE, variables de sesión y CTAS temporal |
| 14 | Diagnóstico de solo lectura: estructura, cardinalidades, recuentos, pagos, metadatos y objetos SQL |

### Consultas avanzadas y validación
El script 13 amplía la colección con 12 consultas adicionales (consultas 18–29), alineadas con los ejercicios avanzados del curso: subconsultas correlacionadas, EXISTS/NOT EXISTS, IN, INTERSECT, EXCEPT, ANY/ALL, DENSE_RANK, LAG/LEAD, marcos ROWS/RANGE, variables de sesión y creación de una tabla temporal mediante CTAS. No modifica tablas permanentes.

El script 14 reúne comprobaciones de solo lectura para revisar estructura, volumen de datos, especialización ISA, productos sin variantes, ventas sin detalle, coherencia de pagos, metadatos, restricciones y objetos programables. Es un diagnóstico, no un mecanismo de reparación.

### Datos de prueba
La vista `REGISTROS_TABLAS` se ejecutó y sus recuentos se verificaron. Los registros confirmados son:

| Tabla | Registros |
|---|---:|
| PRODUCTOS | 1.000 |
| ROPA | 400 |
| CALZADO | 350 |
| COMPLEMENTOS | 250 |
| VARIANTES_PRODUCTO | 10.000 |
| PRODUCTO_PUBLICO | 2.000 |
| SUCURSALES | 30 |
| INVENTARIO | 10.000 |
| CLIENTES | 5.000 |
| VENTAS | 10.000 |
| DETALLE_VENTA | 25.000 |
| PAGOS | 9.000 |

Las tablas de referencia `CATEGORIAS`, `SUBCATEGORIAS` y `PUBLICOS_OBJETIVO` contienen 3, 9 y 4 registros, respectivamente. Todas las tablas no consideradas de referencia superan el mínimo de 15 registros establecido en los requisitos del proyecto.

### Objetos de base de datos y seguridad
- **Vistas:** `INFO_TABLAS`, `REGISTROS_TABLAS` y `ESTRUCTURA_BBDD`. `INFO_TABLAS` incluye los seis campos de metadatos exigidos (`Tabla`, `Campo`, `Tipo`, `Tamano`, `Claves` y `Comentarios del campo`), además de información estructural adicional. `REGISTROS_TABLAS` cuenta las filas reales de las 15 tablas mediante `UNION ALL`.
- **UDF:** `fn_calcular_precio_con_iva` y `fn_clasificar_stock`.
- **Triggers:** validación de detalles de venta en INSERT, UPDATE y DELETE; validación de pagos en INSERT y UPDATE.
- **Reglas de detalle:** se permite añadir, modificar o eliminar líneas mientras la venta está Pendiente; estas operaciones se bloquean cuando está Completada o Cancelada.
- **Reglas de pago:** solo se permite registrar o modificar pagos de ventas Completadas, con líneas de detalle y con un importe que coincida con el total de la venta incluido el IVA.
- **Procedimiento:** `sp_mantenimiento_ventas_pendientes`, que utiliza una transacción para cancelar ventas pendientes y no pagadas con una antigüedad superior al número de días indicado; el evento lo ejecuta con un umbral de 90 días.
- **Evento:** `ev_mantenimiento_ventas_diario`, configurado para ejecutar el procedimiento cada día.
- **Roles:** `rol_admin_tienda` y `rol_usuario_tienda`.
- **Usuarios:** `admin_tienda` y `usuario_tienda`, con sus roles predeterminados.

El evento se verificó como ENABLED y la variable global `event_scheduler` como ON. En la comprobación inicial, la primera ejecución estaba programada para el 6 de diciembre de 2026 y `LAST_EXECUTED` aún aparecía como NULL. Esta información describe aquella comprobación, no garantiza el estado actual del planificador.

### Documentación y entregables
**Modelo conceptual**
- [Diagrama Entidad–Relación (PDF)](er-diagram/Diagrama-ER-Tienda-Moda-Omnicanal.pdf)

**Modelo lógico**
- [Diagrama del Modelo Relacional (PDF)](relational-model/Modelo-Relacional-15-Tablas.pdf)
- [Especificación del Modelo Relacional (Markdown)](relational-model/Modelo-Relacional-Tienda-Moda.md)

**Normalización**
- [Diagrama de normalización (SVG)](documentation/Normalizacion-Tienda-Moda.svg)
- [Análisis de normalización (Markdown)](documentation/Normalizacion-Tienda-Moda.md)

**Implementación**
- [Scripts SQL](sql/)
- [README de los scripts SQL](sql/README.md)

**Calidad y trazabilidad**
- [Matriz de trazabilidad de los 20 ejercicios IFCD47](documentation/Matriz-Trazabilidad-IFCD47.md)
- [Plan de pruebas y validación](documentation/Plan-Pruebas-y-Validacion.md)
- [Guía de instalación, ejecución y mantenimiento](documentation/Guia-Instalacion-y-Ejecucion.md)

### Estado del proyecto
| Área | Estado |
|---|---|
| Alcance y reglas de negocio | Documentado |
| Modelo conceptual E/R | Diagrama PDF disponible; revisión visual final pendiente |
| Modelo relacional (15 tablas) | Diagrama y especificación disponibles; cotejo final pendiente |
| Análisis 1FN, 2FN y 3FN | Documentado |
| DDL, restricciones y datos de prueba | Ejecutados en MySQL |
| Consultas | Ejecutadas en MySQL |
| Vistas | Las tres vistas se ejecutaron; `INFO_TABLAS` se volvió a ejecutar y su salida se verificó |
| Dos UDF y cinco triggers | Ejecutados; pruebas funcionales de los triggers completadas |
| Procedimiento almacenado | Creado; pendiente de completar la prueba funcional controlada |
| Evento y event_scheduler | Creación y configuración verificadas |
| Roles, usuarios y permisos | Inicio de sesión probado con ambas cuentas; se verificó que el usuario estándar no puede ejecutar `DELETE` |
| Consultas avanzadas y diagnóstico | Scripts 13 y 14 ejecutados sin errores |
| Trazabilidad de los 20 ejercicios del curso | Documentada |
| Plan de pruebas y guía de instalación | Documentados; las pruebas locales pendientes siguen identificadas |
| Prueba funcional del procedimiento | Pendiente; no se ejecutó la operación que cambia ventas |\n| Revisión final de integridad y documentación | En curso |

### Curso
- **Curso:** Programació amb SQL i bases de dades relacionals (IFCD47)
- **Centro:** CIFO La Violeta, Barcelona

---

## English

### Project identity
**Design and Implementation of a Database for Omnichannel Product, Inventory and Sales Management in a Fashion Retail Store**

An academic project developed with **MySQL 8.4.13** to model and manage products, variants, inventory, customers, sales and payments across online and physical retail channels.

### Scope and business rules
- Product specializations: `ROPA`, `CALZADO` and `COMPLEMENTOS`.
- The conceptual model defines the ISA specialization as **Total and Disjoint**: every product must belong to exactly one of the three subtypes. This rule requires validation beyond foreign keys.
- Target audiences are independent of product type: Hombre, Mujer, Unisex and Infantil.
- A product can target multiple audiences through `PRODUCTO_PUBLICO`.
- Each variant belongs to one product and has a unique SKU. Size and color may be NULL when not applicable.
- Inventory is tracked by variant and store; each variant/store pair is unique.
- An in-store sale may have no identified customer.
- Every sale is associated with a physical store, including the store fulfilling online orders.
- A sale can have at most one payment record.
- `DETALLE_VENTA` preserves the unit price and VAT rate applied at the time of sale.

**Integrity note:** the current foreign keys alone do not guarantee that every product has at least one variant or that every sale has at least one detail line. The Total and Disjoint ISA rule also requires additional validation. These limitations should be considered when evaluating the implementation.

### Relational model
The database contains **15 tables**: `CATEGORIAS`, `SUBCATEGORIAS`, `PRODUCTOS`, `ROPA`, `CALZADO`, `COMPLEMENTOS`, `VARIANTES_PRODUCTO`, `PUBLICOS_OBJETIVO`, `PRODUCTO_PUBLICO`, `SUCURSALES`, `INVENTARIO`, `CLIENTES`, `VENTAS`, `DETALLE_VENTA` and `PAGOS`.

### SQL implementation
All **14 SQL scripts** are available in [sql/](sql/):

| Script | Contents |
|---|---|
| 01 | Database creation |
| 02 | Creation of all 15 tables |
| 03 | Ten CHECK constraints |
| 04 | Reference data |
| 05 | Sample data |
| 06 | 17 analytical and selection queries |
| 07 | Three metadata views |
| 08 | Two user-defined functions (UDFs) |
| 09 | Five triggers |
| 10 | Transactional stored procedure |
| 11 | Daily maintenance event |
| 12 | Two roles, two users and privileges |
| 13 | 12 advanced queries: correlated subqueries, EXISTS, NOT EXISTS, IN, INTERSECT, EXCEPT, ANY, ALL, DENSE_RANK, LAG, LEAD, ROWS/RANGE, session variables and temporary CTAS |
| 14 | Read-only diagnostics: structure, cardinalities, counts, payments, metadata and SQL objects |

### Advanced queries and validation
Script 13 adds 12 advanced queries (queries 18–29) aligned with the course's advanced topics: correlated subqueries, EXISTS/NOT EXISTS, IN, INTERSECT, EXCEPT, ANY/ALL, DENSE_RANK, LAG/LEAD, ROWS/RANGE frames, session variables and a temporary CTAS table. It does not modify permanent tables.

Script 14 provides read-only checks for structure, data volumes, ISA specialisation, products without variants, sales without details, payment consistency, metadata, constraints and programmable objects. It is diagnostic, not a repair mechanism.

### Sample data
The `REGISTROS_TABLAS` view was executed and its counts were verified. The confirmed record counts are:

| Table | Records |
|---|---:|
| PRODUCTOS | 1,000 |
| ROPA | 400 |
| CALZADO | 350 |
| COMPLEMENTOS | 250 |
| VARIANTES_PRODUCTO | 10,000 |
| PRODUCTO_PUBLICO | 2,000 |
| SUCURSALES | 30 |
| INVENTARIO | 10,000 |
| CLIENTES | 5,000 |
| VENTAS | 10,000 |
| DETALLE_VENTA | 25,000 |
| PAGOS | 9,000 |

The reference tables `CATEGORIAS`, `SUBCATEGORIAS` and `PUBLICOS_OBJETIVO` contain 3, 9 and 4 records, respectively. Every non-reference table exceeds the 15-record minimum specified in the project requirements.

### Database objects and security
- **Views:** `INFO_TABLAS`, `REGISTROS_TABLAS` and `ESTRUCTURA_BBDD`. `INFO_TABLAS` includes the six metadata fields required by the brief (`Tabla`, `Campo`, `Tipo`, `Tamano`, `Claves` and `Comentarios del campo`), plus additional structural information. `REGISTROS_TABLAS` counts the actual rows in all 15 tables using `UNION ALL`.
- **UDFs:** `fn_calcular_precio_con_iva` and `fn_clasificar_stock`.
- **Triggers:** sale-detail validation on INSERT, UPDATE and DELETE; payment validation on INSERT and UPDATE.
- **Sale-detail rules:** lines can be added, modified or deleted while a sale is Pendiente; these operations are blocked when the sale is Completada or Cancelada.
- **Payment rules:** payments can only be inserted or updated for Completada sales that have detail lines, and the payment amount must match the sale total including VAT.
- **Procedure:** `sp_mantenimiento_ventas_pendientes`, which uses a transaction to cancel pending, unpaid sales older than a supplied number of days; the event calls it with a 90-day threshold.
- **Event:** `ev_mantenimiento_ventas_diario`, configured to execute the procedure every day.
- **Roles:** `rol_admin_tienda` and `rol_usuario_tienda`.
- **Users:** `admin_tienda` and `usuario_tienda`, with their corresponding default roles.

The event was verified as ENABLED and the global `event_scheduler` variable as ON. During the initial check, its first execution was scheduled for 6 December 2026 and `LAST_EXECUTED` was still NULL. This records that earlier check and does not guarantee the scheduler's current state.

### Documentation and deliverables
**Conceptual model**
- [Entity–Relationship diagram (PDF)](er-diagram/Diagrama-ER-Tienda-Moda-Omnicanal.pdf)

**Logical model**
- [Relational Model diagram (PDF)](relational-model/Modelo-Relacional-15-Tablas.pdf)
- [Relational Model specification (Markdown)](relational-model/Modelo-Relacional-Tienda-Moda.md)

**Normalization**
- [Normalization diagram (SVG)](documentation/Normalizacion-Tienda-Moda.svg)
- [Normalization analysis (Markdown)](documentation/Normalizacion-Tienda-Moda.md)

**Implementation**
- [SQL scripts](sql/)
- [SQL scripts README](sql/README.md)

**Quality and traceability**
- [IFCD47 20-exercise traceability matrix](documentation/Matriz-Trazabilidad-IFCD47.md)
- [Test and validation plan](documentation/Plan-Pruebas-y-Validacion.md)
- [Installation, execution and maintenance guide](documentation/Guia-Instalacion-y-Ejecucion.md)

### Project status
| Area | Status |
|---|---|
| Business scope and rules | Documented |
| E/R conceptual model | PDF diagram available; final visual review pending |
| Relational model (15 tables) | Diagram and specification available; final cross-check pending |
| 1NF, 2NF and 3NF analysis | Documented |
| DDL, constraints and sample data | Executed in MySQL |
| Queries | Executed in MySQL |\n| Views | All three views were executed; `INFO_TABLAS` was rerun and its output verified |
| Two UDFs and five triggers | Executed; trigger functional tests completed |
| Stored procedure | Created; controlled functional test still pending |
| Event and event_scheduler | Creation and configuration verified |
| Roles, users and privileges | Both accounts were used to verify login; the standard user was correctly denied `DELETE` |
| Advanced queries and diagnostics | Scripts 13 and 14 executed without errors |
| Traceability to the 20 course exercises | Documented |
| Test plan and installation guide | Documented; pending local tests remain explicitly identified |
| Stored procedure functional test | Pending; the operation that changes sales was not executed |\n| Final integrity and documentation review | In progress |

### Course
- **Course:** Programació amb SQL i bases de dades relacionals (IFCD47)
- **Institution:** CIFO La Violeta, Barcelona
