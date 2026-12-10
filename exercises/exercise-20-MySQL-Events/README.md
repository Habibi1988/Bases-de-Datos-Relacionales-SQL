# Exercise 20 – MySQL Events | Ejercicio 20 – Eventos MySQL

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio practica la creación y administración de eventos programados en MySQL mediante el Event Scheduler. Los eventos permiten ejecutar sentencias SQL automáticamente según una planificación temporal.

### Objetivos de aprendizaje
- Comprobar el estado de `event_scheduler`.
- Crear eventos de una sola ejecución y eventos recurrentes.
- Programar eventos con `AT`, `EVERY`, `STARTS` y `ENDS`.
- Conservar la definición de un evento de una sola ejecución con `ON COMPLETION PRESERVE`.
- Consultar eventos mediante `SHOW EVENTS` e `INFORMATION_SCHEMA.EVENTS`.
- Desactivar y eliminar eventos.

### Base de datos y tablas
Base de datos: `tienda_eventos`.

| Tabla | Propósito |
|---|---|
| `productos` | Productos y estado de oferta |
| `registros_auditoria` | Historial de acciones |
| `carritos_abandonados` | Carritos pendientes de limpieza |

### Tareas realizadas
1. Comprobar que el Event Scheduler está activo.
2. Crear `activar_oferta_flash`: evento de una sola ejecución, programado dos minutos después, que activa ofertas para productos con precio superior a 50,00. Se utiliza `ON COMPLETION PRESERVE`.
3. Crear `limpiar_auditoria_antigua`: evento diario desde el día siguiente a las 02:00, que elimina registros de auditoría con más de 30 días.
4. Crear `depurar_carritos_campana`: evento cada seis horas, que comienza una hora después de su creación y termina siete días después de su inicio. Elimina carritos con más de siete días.
5. Inspeccionar los eventos con `SHOW EVENTS` y consultar `INFORMATION_SCHEMA.EVENTS`.
6. Desactivar el evento de auditoría y eliminar el evento de carritos.

### Resultados verificados
- El evento flash se ejecutó y marcó como oferta los productos de 85,00 y 260,00; el producto de 45,00 permaneció sin oferta.
- Los tres eventos se crearon correctamente y se verificaron sus tipos, estados y horarios.
- En la comprobación final, `activar_oferta_flash` y `limpiar_auditoria_antigua` aparecieron como `DISABLED`.
- `depurar_carritos_campana` ya no aparecía porque se eliminó correctamente.

### Conceptos SQL
`event_scheduler`, `CREATE EVENT`, `AT`, `EVERY`, `ON COMPLETION PRESERVE`, `STARTS`, `ENDS`, `INTERVAL`, `SHOW EVENTS`, `INFORMATION_SCHEMA.EVENTS`, `ALTER EVENT ... DISABLE` y `DROP EVENT IF EXISTS`.

### Ejecución y advertencias
1. Abrir `scripts.sql` en MySQL Workbench.
2. Ejecutar las secciones en orden y revisar las salidas.
3. Confirmar que `event_scheduler` está en `ON`; para cambiarlo puede ser necesario utilizar una cuenta con privilegios suficientes.
4. Recordar que los eventos se ejecutan según su horario y no necesariamente al crearles.

**Advertencia:** la sección inicial ejecuta `DROP DATABASE IF EXISTS tienda_eventos`, lo que elimina la base de datos del ejercicio y sus datos existentes. Ejecutarla solo cuando se quiera reiniciar el ejercicio. Los eventos de limpieza eliminan automáticamente filas que cumplen sus condiciones.

## English

### Overview
This exercise practices creating and managing scheduled MySQL events with the Event Scheduler. Events execute SQL statements automatically according to a time-based schedule.

### Learning objectives
- Check whether `event_scheduler` is enabled.
- Create one-time and recurring events.
- Schedule events using `AT`, `EVERY`, `STARTS`, and `ENDS`.
- Preserve a one-time event definition with `ON COMPLETION PRESERVE`.
- Inspect events using `SHOW EVENTS` and `INFORMATION_SCHEMA.EVENTS`.
- Disable and drop events.

### Database and tables
Database: `tienda_eventos`.

| Table | Purpose |
|---|---|
| `productos` | Products and offer status |
| `registros_auditoria` | Audit history |
| `carritos_abandonados` | Carts scheduled for cleanup |

### Tasks completed
1. Check that the Event Scheduler is enabled.
2. Create `activar_oferta_flash`: a one-time event scheduled two minutes later, activating offers for products priced above 50.00. It uses `ON COMPLETION PRESERVE`.
3. Create `limpiar_auditoria_antigua`: a daily event starting the following day at 02:00, deleting audit records older than 30 days.
4. Create `depurar_carritos_campana`: an event recurring every six hours, starting one hour after creation and ending seven days after its start. It deletes carts older than seven days.
5. Inspect events with `SHOW EVENTS` and query `INFORMATION_SCHEMA.EVENTS`.
6. Disable the audit event and drop the cart-cleanup event.

### Verified results
- The flash event ran and marked the products priced 85.00 and 260.00 as on offer; the 45.00 product remained unchanged.
- All three events were created successfully, and their types, statuses, and schedules were inspected.
- In the final check, `activar_oferta_flash` and `limpiar_auditoria_antigua` appeared as `DISABLED`.
- `depurar_carritos_campana` was absent because it had been successfully dropped.

### SQL concepts
`event_scheduler`, `CREATE EVENT`, `AT`, `EVERY`, `ON COMPLETION PRESERVE`, `STARTS`, `ENDS`, `INTERVAL`, `SHOW EVENTS`, `INFORMATION_SCHEMA.EVENTS`, `ALTER EVENT ... DISABLE`, and `DROP EVENT IF EXISTS`.

### How to run and warnings
1. Open `scripts.sql` in MySQL Workbench.
2. Execute the sections in order and inspect the outputs.
3. Make sure `event_scheduler` is `ON`; changing it may require an account with sufficient privileges.
4. Remember that scheduled events run according to their schedule, not necessarily immediately after creation.

**Warning:** The initial setup runs `DROP DATABASE IF EXISTS tienda_eventos`, which deletes the existing exercise database and its data. Run it only when you intend to reset the exercise. Cleanup events automatically delete rows matching their conditions.
