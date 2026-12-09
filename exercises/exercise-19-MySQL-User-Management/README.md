# Exercise 19 – MySQL User Management | Ejercicio 19 – Gestión de usuarios

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio configura dos cuentas de MySQL 8.x para trabajar con la base de datos **jardineria**, aplicando el principio de mínimo privilegio.

### Objetivos de aprendizaje
- Crear usuarios de MySQL que se conectan desde `localhost`.
- Asignar permisos a nivel de base de datos y de tabla mediante `GRANT`.
- Diferenciar los permisos de lectura de los permisos de modificación.
- Verificar los privilegios con `SHOW GRANTS`.
- Probar los permisos mediante conexiones independientes de MySQL Workbench.

### Usuarios y permisos

| Usuario | Permisos | Alcance |
|---|---|---|
| `lector_jardineria` | `SELECT` | Todas las tablas de `jardineria` |
| `gestor_ventas_jardineria` | `SELECT` | Todas las tablas de `jardineria` |
| `gestor_ventas_jardineria` | `INSERT`, `UPDATE` | Solo `pedido` y `pago` |

Ninguno de los dos usuarios recibe permisos `DELETE` ni privilegios administrativos o de modificación de esquema.

### Implementación
El script `scripts.sql`:
1. Crea los dos usuarios con `CREATE USER IF NOT EXISTS`.
2. Concede `SELECT` sobre `jardineria.*` a ambos usuarios.
3. Concede `INSERT` y `UPDATE` únicamente sobre `jardineria.pedido` y `jardineria.pago` al usuario gestor.
4. Muestra los permisos asignados con `SHOW GRANTS`.
5. Incluye pruebas comentadas para verificar operaciones permitidas y denegadas.

**Seguridad:** sustituye los marcadores de contraseña del script por contraseñas fuertes y distintas antes de ejecutarlo. No publiques contraseñas reales en GitHub. Ejecuta el script con una cuenta administrativa que tenga los privilegios necesarios para crear usuarios y conceder permisos.

### Verificación y pruebas realizadas
Las pruebas se realizaron en MySQL Workbench con conexiones separadas para cada usuario.

| Prueba | Resultado esperado | Resultado |
|---|---|---|
| Lector: consultar `cliente` | Permitido | Correcto |
| Lector: actualizar `cliente` | Denegado (`ERROR 1142`) | Correcto |
| Gestor: consultar `cliente` | Permitido | Correcto |
| Gestor: actualizar `pedido` | Permitido | Correcto |
| Gestor: actualizar `pago` | Permitido | Correcto |
| Gestor: actualizar `cliente` | Denegado (`ERROR 1142`) | Correcto |
| Gestor: borrar en `pedido` | Denegado (`ERROR 1142`) | Correcto |

Para probar `UPDATE` y `DELETE` sin modificar registros existentes, se utilizaron condiciones que no coinciden con ninguna fila. La primera prueba de `UPDATE pedido` se ajustó al nombre real de la clave primaria, `pk_pedido`.

### Conexiones de MySQL Workbench
Se configuraron conexiones independientes para:
- `lector_jardineria`
- `gestor_ventas_jardineria`

Cada conexión utiliza `localhost`, el puerto del servidor MySQL local y su propia contraseña. Se selecciona `jardineria` como esquema predeterminado o se ejecuta `USE jardineria;` al iniciar la sesión.

### Conceptos SQL
`CREATE USER`, `IF NOT EXISTS`, `GRANT`, `SELECT`, `INSERT`, `UPDATE`, privilegios globales y de tabla, `SHOW GRANTS), y principio de mínimo privilegio.

### Base de datos
`jardineria`.

### Solución
La implementación SQL y las pruebas comentadas están en [scripts.sql](scripts.sql).

### Ejecución
1. Abre `scripts.sql` en MySQL Workbench.
2. Sustituye los marcadores de contraseña por contraseñas seguras y diferentes.
3. Ejecuta el script con una cuenta administrativa.
4. Revisa los resultados de ambos comandos `SHOW GRANTS`.
5. Crea o abre las dos conexiones independientes de Workbench y ejecuta las pruebas comentadas individualmente.

## English

### Overview
This exercise configures two MySQL 8.x accounts for the **jardineria** database, following the principle of least privilege.

### Learning objectives
- Create MySQL users that connect from `localhost`.
- Assign database-level and table-level privileges with `GRANT`.
- Distinguish read permissions from data-modification permissions.
- Verify privileges with `SHOW GRANTS`.
- Test permissions through separate MySQL Workbench connections.

### Users and privileges

| User | Privileges | Scope |
|---|---|---|
| `lector_jardineria` | `SELECT` | All tables in `jardineria` |
| `gestor_ventas_jardineria` | `SELECT` | All tables in `jardineria` |
| `gestor_ventas_jardineria` | `INSERT`, `UPDATE` | Only `pedido` and `pago` |

Neither user receives `DELETE`, administrative, or schema-modification privileges.

### Implementation
The `scripts.sql` file:
1. Creates both users with `CREATE USER IF NOT EXISTS`.
2. Grants `SELECT` on `jardineria.*` to both users.
3. Grants `INSERT` and `UPDATE` only on `jardineria.pedido` and `jardineria.pago` to the sales-management user.
4. Displays assigned privileges with `SHOW GRANTS`.
5. Includes commented tests for permitted and denied operations.

**Security:** replace the password placeholders with strong, different passwords before running the script. Never publish real passwords on GitHub. Run the script using an administrative account with the privileges required to create users and grant permissions.

### Verification and tests performed
The tests were performed in MySQL Workbench using separate connections for each user.

| Test | Expected behavior | Result |
|---|---|---|
| Reader: query `cliente` | Allowed | Passed |
| Reader: update `cliente` | Denied (`ERROR 1142`) | Passed |
| Manager: query `cliente` | Allowed | Passed |
| Manager: update `pedido` | Allowed | Passed |
| Manager: update `pago` | Allowed | Passed |
| Manager: update `cliente` | Denied (`ERROR 1142`) | Passed |
| Manager: delete from `pedido` | Denied (`ERROR 1142`) | Passed |

To test `UPDATE` and `DELETE` without changing existing records, the statements used predicates that match no rows. The initial `UPDATE pedido` test was corrected to use the table's actual primary-key column, `pk_pedido`.

### MySQL Workbench connections
Separate Workbench connections were configured for:
- `lector_jardineria`
- `gestor_ventas_jardineria`

Each connection uses `localhost`, the local MySQL server port, and its own password. Set `jardineria` as the default schema or run `USE jardineria;` after connecting.

### SQL concepts
`CREATE USER`, `IF NOT EXISTS`, `GRANT`, `SELECT`, `INSERT`, `UPDATE`, global and table-level privileges, `SHOW GRANTS), and the principle of least privilege.

### Database
`jardineria`.

### Solution
The SQL implementation and commented tests are available in [scripts.sql](scripts.sql).

### How to run
1. Open `scripts.sql` in MySQL Workbench.
2. Replace the password placeholders with strong, different passwords.
3. Run the script using an administrative account.
4. Review the output of both `SHOW GRANTS` statements.
5. Create or open the two separate Workbench connections and run the commented tests individually.
