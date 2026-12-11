# Plan de pruebas y validación

## 1. Objetivo

Definir una validación reproducible para el proyecto **Sistema de Gestión de una Tienda de Moda Omnicanal**, separando comprobaciones estructurales, calidad de datos, comportamiento de objetos programables, planificación de eventos y seguridad.

Este documento es un plan de pruebas. No declara como ejecutadas las comprobaciones que todavía no se han realizado en la instancia local.

## 2. Preparación

- MySQL Server 8.4.x.
- MySQL Workbench u otro cliente compatible.
- Ejecutar scripts 01–12 en orden en una base de datos de pruebas o instalación limpia.
- No volver a cargar datos sobre una base de datos que se quiera conservar sin revisar antes el contenido.
- Guardar resultados y capturas no sensibles en results/.

## 3. Pruebas estructurales y de datos

Ejecutar sql/14-diagnostics-and-validation.sql.

| ID | Comprobación | Resultado esperado |
|---|---|---|
| DB-01 | Número de tablas base | 15 |
| DB-02 | Recuento de filas | Coincide con los volúmenes del dataset documentado |
| DB-03 | Mínimo de 15 registros | Todas las tablas no consideradas de referencia tienen al menos 15 |
| DB-04 | Especialización ISA | Cada producto pertenece a exactamente uno de ROPA, CALZADO o COMPLEMENTOS |
| DB-05 | Variantes | Ningún producto sin variante en el dataset suministrado |
| DB-06 | Líneas de venta | Ninguna venta sin detalle en el dataset suministrado |
| DB-07 | Pagos | Cada pago pertenece a una venta completada |
| DB-08 | Importe del pago | Coincide con la suma de las líneas, incluido el IVA, con tolerancia de 0,01 € |
| DB-09 | Vista INFO_TABLAS | Contiene los seis campos exigidos |
| DB-10 | Objetos SQL | Tres vistas, cinco triggers, dos funciones, un procedimiento y un evento |

Si una consulta devuelve incidencias, investigar el registro y la regla correspondiente. El script de diagnóstico no modifica ni corrige datos.

## 4. Pruebas de funciones

Ejecutar sql/08-functions.sql y comprobar:

| ID | Caso | Entrada | Resultado esperado |
|---|---|---|---|
| FN-01 | Precio con IVA | 100,00 y 21 % | 121,00 |
| FN-02 | IVA fuera de rango | Precio 100, IVA 101 | NULL |
| FN-03 | Stock agotado | 0 unidades, mínimo 5 | AGOTADO |
| FN-04 | Reposición | 3 unidades, mínimo 5 | REPOSICION NECESARIA |
| FN-05 | Stock suficiente | 12 unidades, mínimo 5 | STOCK SUFICIENTE |
| FN-06 | Parámetros NULL | NULL y 5 | SIN DATOS |

## 5. Pruebas de triggers

Realizar en una copia de pruebas, no en los datos que se quieran conservar. Preparar una venta pendiente con variante activa y una venta completada con líneas válidas.

| ID | Operación | Resultado esperado |
|---|---|---|
| TR-01 | INSERT de línea en venta pendiente con producto/variante activos | Permitido |
| TR-02 | INSERT de línea en venta completada | Rechazado con SQLSTATE 45000 |
| TR-03 | UPDATE de línea de venta completada | Rechazado |
| TR-04 | DELETE de línea de venta completada o cancelada | Rechazado |
| TR-05 | INSERT/UPDATE de línea con producto o variante inactivos | Rechazado |
| TR-06 | INSERT de pago para venta no completada | Rechazado |
| TR-07 | INSERT de pago para venta completada sin líneas | Rechazado |
| TR-08 | INSERT de pago con importe distinto del total | Rechazado |
| TR-09 | INSERT de pago con importe correcto | Permitido |

## 6. Procedimiento transaccional

Procedimiento: sp_mantenimiento_ventas_pendientes(p_dias_antiguedad, p_ventas_canceladas).

| ID | Caso | Resultado esperado |
|---|---|---|
| SP-01 | Parámetro NULL | SQLSTATE 45000; no se actualizan ventas |
| SP-02 | Parámetro 0 o negativo | SQLSTATE 45000; no se actualizan ventas |
| SP-03 | Venta pendiente antigua sin pago | Se cancela |
| SP-04 | Venta pendiente reciente sin pago | No cambia |
| SP-05 | Venta pendiente antigua con pago | No cambia |
| SP-06 | Error SQL durante la operación | ROLLBACK y propagación del error |
| SP-07 | Parámetro OUT | Devuelve el número de ventas efectivamente modificadas |

Antes de ejecutar SP-03, SP-04 o SP-05, crear casos controlados en una base de pruebas. Consultar previamente qué filas cumplen el filtro del procedimiento.

## 7. Evento programado

- Comprobar SHOW VARIABLES LIKE 'event_scheduler'.
- Verificar ev_mantenimiento_ventas_diario en INFORMATION_SCHEMA.EVENTS.
- Confirmar estado ENABLED y recurrencia de un día.
- El evento requiere que el Event Scheduler del servidor esté activado.
- No cambiar la configuración global de un servidor compartido sin autorización.

La existencia y el estado ENABLED no demuestran que la rutina ya se haya ejecutado. Revisar LAST_EXECUTED después de la siguiente ejecución programada.

## 8. Roles y usuarios

Abrir conexiones independientes con admin_tienda y usuario_tienda; no guardar contraseñas en el repositorio.

| ID | Prueba | Administrador | Usuario |
|---|---|---|---|
| SEC-01 | SELECT en tablas del proyecto | Permitido | Permitido |
| SEC-02 | INSERT/UPDATE en tablas del proyecto | Permitido | Permitido |
| SEC-03 | DELETE y cambios de esquema | Según rol administrador | Denegado |
| SEC-04 | EXECUTE de rutinas | Permitido | Permitido por el GRANT del rol |
| SEC-05 | SHOW GRANTS y rol predeterminado | Verificar asignación | Verificar asignación |

El rol de usuario del script actual tiene SELECT, INSERT, UPDATE y EXECUTE sobre el esquema; no tiene DELETE ni privilegios de administración de cuentas o esquema.

## 9. Evidencias que deben guardarse

Guardar capturas o exportaciones sin credenciales en results/:

1. salida de SHOW TABLES y recuentos;
2. resultado de las seis columnas de INFO_TABLAS;
3. salida de ESTRUCTURA_BBDD;
4. resultados de las pruebas de UDF y triggers;
5. ejecución controlada del procedimiento y su parámetro OUT;
6. estado del evento y LAST_EXECUTED;
7. SHOW GRANTS de ambos usuarios;
8. capturas de conexiones separadas y permisos efectivos.

## 10. Estado actual conocido

Según la documentación existente, el DDL, las restricciones, los datos de muestra y las consultas principales se ejecutaron; las funciones y triggers se crearon y las pruebas funcionales de triggers se documentaron como completadas. La vista INFO_TABLAS se corrigió posteriormente para incluir los seis campos exactos del requisito y debe volver a ejecutarse y verificarse. La prueba funcional controlada del procedimiento y el inicio de sesión independiente con ambos usuarios siguen pendientes de confirmación.

No marcar una prueba como superada hasta conservar su evidencia real.
