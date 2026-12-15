# SQL & Relational Databases Portfolio
### Relational database design · MySQL · SQL development
**CIFO La Violeta · IFCD47 · Barcelona, Spain**

[Español](#español) · [English](#english) · [Open the published portfolio website](https://habibi1988.github.io/Bases-de-Datos-Relacionales-SQL/)

---

## Español

Este repositorio reúne ejercicios y proyectos prácticos realizados durante el curso **Programació amb SQL i bases de dades relacionals (IFCD47)** en **CIFO La Violeta**. Está organizado para que puedas revisar primero el proyecto final y, después, explorar los ejercicios y materiales técnicos del curso.

### Proyecto destacado

## Sistema de Gestión de una Tienda de Moda Omnicanal

Proyecto académico implementado con **MySQL 8.4.13**. El modelo lógico comprende **15 tablas** y el desarrollo se distribuye en **14 scripts SQL**: creación del esquema, restricciones, datos de prueba, consultas, vistas, funciones, triggers, procedimiento transaccional, evento programado, roles, usuarios y diagnóstico.

**[Abrir la página web del proyecto final](https://habibi1988.github.io/Bases-de-Datos-Relacionales-SQL/10-final-project/)**

| Recurso | Descripción |
|---|---|
| [Memoria del proyecto](10-final-project/README.md) | Alcance, modelo, implementación y decisiones técnicas |
| [Entrega MF02 (PDF)](10-final-project/Entrega_Proyecto_MF02_Tienda_Moda_Omnicanal.pdf) | Documento de entrega |
| [Presentación final (PPTX)](10-final-project/Presentacion_Final_Tienda_Moda_Omnicanal_CON_DIAGRAMA_ER.pptx) | Presentación del proyecto |
| [Guía de los 14 scripts (PDF)](10-final-project/Guia_Explicativa_14_Scripts_SQL_Tienda_Moda_ES.pdf) | Explicación del código SQL |
| [14 scripts SQL](10-final-project/sql/) | Scripts individuales en orden de ejecución |
| [Instalador SQL completo](10-final-project/INSTALADOR_COMPLETO_TIENDA_MODA.sql) | Versión consolidada para instalación |
| [Guion de demostración y pruebas](10-final-project/Guion_Demostracion_y_Pruebas_SQL_Tienda_Moda.sql) | Comprobaciones y consultas de demostración |
| [Resultados de demostración](10-final-project/resultados-demostracion.html) | Consultas y resultados esperados por secciones |
| [Diagrama E/R (PDF)](10-final-project/er-diagram/Diagrama-ER-Tienda-Moda-Omnicanal.pdf) | Modelo entidad–relación |
| [Modelo relacional (PDF)](10-final-project/relational-model/Modelo-Relacional-15-Tablas.pdf) | Estructura relacional de 15 tablas |
| [Documentación técnica](10-final-project/documentation/) | Instalación, normalización, trazabilidad y plan de pruebas |
| [Preguntas de negocio](10-final-project/demo/consultas-preguntas-de-negocio.sql) | Consultas orientadas a análisis del negocio |

> Nota de reproducibilidad: el instalador contiene operaciones de creación de objetos y usuarios. Revisa las instrucciones y requisitos antes de ejecutarlo. La creación del evento diario depende de que Event Scheduler esté habilitado en MySQL.

### Ejercicios y aprendizaje

- [Índice de los 20 ejercicios prácticos](exercises/README.md)
- [Ejercicios 1–5: modelado, diagramas E/R y modelos relacionales](exercises/)
- [Ejercicios 6–20: SQL, JOIN, subconsultas, CTE, funciones de ventana, procedimientos, transacciones, usuarios y eventos](exercises/)

### Material del curso por temas

Los directorios numerados del **01 al 09** agrupan materiales complementarios del itinerario: fundamentos de bases de datos, modelado E/R, normalización, DDL, DML, consultas, JOIN, vistas, funciones, triggers, procedimientos y seguridad. También se incluyen bases de datos de práctica en `databases/` y material del curso en `docs/`.

### Tecnologías

**MySQL 8.4 · SQL · MySQL Workbench · Relational modelling · Git · GitHub Pages**

### Estructura del repositorio

```text
.
├── 01-database-fundamentals/
├── 02-er-diagrams-and-relational-models/
├── 03-database-normalization/
├── 04-sql-ddl/
├── 05-sql-dml-and-queries/
├── 06-joins-subqueries-and-ctes/
├── 07-views-and-functions/
├── 08-triggers-and-stored-procedures/
├── 09-database-security/
├── databases/                 # Bases de datos de práctica
├── docs/                      # Material y sitio del curso
├── exercises/                 # 20 ejercicios documentados
├── 10-final-project/          # Proyecto principal
│   ├── demo/
│   ├── documentation/
│   ├── er-diagram/
│   ├── relational-model/
│   └── sql/
└── index.html                 # Portafolio web
```

---

## English

This repository contains practical database design and SQL development work completed during the **Programació amb SQL i bases de dades relacionals (IFCD47)** course at **CIFO La Violeta, Barcelona**. It is organised to help recruiters and reviewers start with the featured final project, then explore the supporting exercises and course materials.

### Featured project

## Omnichannel Fashion Store Management System

An academic project implemented with **MySQL 8.4.13**. The logical model contains **15 tables**, supported by **14 ordered SQL scripts** covering schema creation, constraints, sample data, queries, views, functions, triggers, a transactional procedure, a scheduled event, roles, users and diagnostics.

**[Open the published final project website](https://habibi1988.github.io/Bases-de-Datos-Relacionales-SQL/10-final-project/)**

| Resource | Description |
|---|---|
| [Project report](10-final-project/README.md) | Scope, model, implementation and technical decisions |
| [MF02 submission (PDF)](10-final-project/Entrega_Proyecto_MF02_Tienda_Moda_Omnicanal.pdf) | Submitted project report |
| [Final presentation (PPTX)](10-final-project/Presentacion_Final_Tienda_Moda_Omnicanal_CON_DIAGRAMA_ER.pptx) | Project presentation |
| [14-script guide (PDF)](10-final-project/Guia_Explicativa_14_Scripts_SQL_Tienda_Moda_ES.pdf) | SQL implementation guide |
| [14 SQL scripts](10-final-project/sql/) | Individual scripts in execution order |
| [Complete SQL installer](10-final-project/INSTALADOR_COMPLETO_TIENDA_MODA.sql) | Consolidated installation script |
| [Demo and test runbook](10-final-project/Guion_Demostracion_y_Pruebas_SQL_Tienda_Moda.sql) | Demonstration and validation queries |
| [Demo results](10-final-project/resultados-demostracion.html) | Section-by-section queries and expected outcomes |
| [E/R diagram (PDF)](10-final-project/er-diagram/Diagrama-ER-Tienda-Moda-Omnicanal.pdf) | Entity–relationship model |
| [Relational model (PDF)](10-final-project/relational-model/Modelo-Relacional-15-Tablas.pdf) | Fifteen-table relational structure |
| [Technical documentation](10-final-project/documentation/) | Installation, normalization, traceability and test plan |
| [Business questions](10-final-project/demo/consultas-preguntas-de-negocio.sql) | Business-oriented SQL analysis |

> Reproducibility note: the installer creates database objects and users. Review its instructions and prerequisites before running it. The daily event requires MySQL Event Scheduler to be enabled.

### Exercises and learning path

- [Browse all 20 practical exercises](exercises/README.md)
- [Exercises 1–5: database modelling, E/R diagrams and relational models](exercises/)
- [Exercises 6–20: SQL, joins, subqueries, CTEs, window functions, procedures, transactions, users and events](exercises/)

### Course materials

The numbered directories **01–09** contain supporting course work on database fundamentals, E/R modelling, normalization, DDL, DML, queries, JOINs, views, functions, triggers, stored procedures and database security. Practice databases are in `databases/`; additional course material is in `docs/`.

### Technologies

**MySQL 8.4 · SQL · MySQL Workbench · Relational modelling · Git · GitHub Pages**

### Repository structure

```text
.
├── 01-database-fundamentals/
├── 02-er-diagrams-and-relational-models/
├── 03-database-normalization/
├── 04-sql-ddl/
├── 05-sql-dml-and-queries/
├── 06-joins-subqueries-and-ctes/
├── 07-views-and-functions/
├── 08-triggers-and-stored-procedures/
├── 09-database-security/
├── databases/
├── docs/
├── exercises/
├── 10-final-project/
└── index.html
```

---

**Course:** Programació amb SQL i bases de dades relacionals (IFCD47)  
**Institution:** CIFO La Violeta · **Location:** Barcelona, Spain

[Portfolio website](https://habibi1988.github.io/Bases-de-Datos-Relacionales-SQL/) · [GitHub repository](https://github.com/Habibi1988/Bases-de-Datos-Relacionales-SQL)
