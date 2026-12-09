# Exercise 18 – Stored Procedures and Transactions | Ejercicio 18 – Procedimientos almacenados y transacciones

[Español](#español) | [English](#english)

## Español

### Descripción
Este ejercicio crea el procedimiento almacenado `sp_insertar_pago_simple` en la base de datos **jardineria** para insertar pagos de forma controlada mediante transacciones y gestión de errores.

### Objetivos de aprendizaje
- Crear un procedimiento almacenado con parámetros de entrada (`IN`).
- Validar que el importe del pago sea mayor que cero.
- Gestionar excepciones SQL mediante `DECLARE EXIT HANDLER FOR SQLEXCEPTION`.
- Utilizar transacciones con `START TRANSACTION`, `COMMIT` y `ROLLBACK`.
- Evitar confirmar una inserción cuando se produce un error SQL.

### Funcionamiento
El procedimiento recibe el código del cliente, la forma de pago, el identificador de transacción, la fecha y el importe.

- Si el importe es menor o igual que cero, muestra un mensaje y no inserta el pago.
- Si el importe es positivo, inicia una transacción e inserta el registro en la tabla `pago`.
- Si la inserción termina correctamente, confirma la transacción con `COMMIT`.
- Si ocurre una excepción SQL, el manejador ejecuta `ROLLBACK` y muestra el mensaje de error indicado.

### Parámetros
| Parámetro | Tipo | Descripción |
|---|---|---|
| `p_codigo_cliente` | `INT` | Código del cliente |
| `p_forma_pago` | `VARCHAR(40)` | Forma de pago |
| `p_id_transaccion` | `VARCHAR(50)` | Identificador de la transacción |
| `p_fecha_pago` | `DATE` | Fecha del pago |
| `p_total` | `DECIMAL(15,2)` | Importe del pago |

### Casos de prueba
1. Importe negativo: debe mostrar `El importe debe ser mayor que 0.` y no insertar.
2. Código de cliente inexistente: debe producir una excepción SQL, ejecutar `ROLLBACK` y mostrar el mensaje de error.
3. Cliente válido e importe positivo: debe insertar el pago y mostrar `Pago insertado correctamente.`.

Los tres escenarios se probaron correctamente en MySQL Workbench. Para evitar inserciones duplicadas al repetir el ejercicio, los comandos de prueba del script están comentados. Utiliza un identificador de transacción nuevo en cada ejecución satisfactoria.

### Conceptos SQL
`CREATE PROCEDURE`, parámetros `IN`, `IF / ELSE`, `DECLARE EXIT HANDLER`, `SQLEXCEPTION`, `START TRANSACTION`, `COMMIT`, `ROLLBACK` e `INSERT INTO`.

### Base de datos
`jardineria`.

### Solución
La definición del procedimiento y los casos de prueba están en [scripts.sql](scripts.sql).

### Ejecución
Abre `scripts.sql` en MySQL Workbench y ejecuta el script completo para crear el procedimiento. Después, descomenta y ejecuta cada caso de prueba individualmente. Usa un `id_transaccion` nuevo para cada inserción correcta.

## English

### Overview
This exercise creates the `sp_insertar_pago_simple` stored procedure in the **jardineria** database to insert payments safely using transactions and error handling.

### Learning objectives
- Create a stored procedure with input (`IN`) parameters.
- Validate that the payment amount is greater than zero.
- Handle SQL exceptions with `DECLARE EXIT HANDLER FOR SQLEXCEPTION`.
- Use transactions with `START TRANSACTION`, `COMMIT` and `ROLLBACK`.
- Prevent an insertion from being committed when an SQL error occurs.

### How it works
The procedure receives the customer code, payment method, transaction identifier, payment date and amount.

- If the amount is less than or equal to zero, it displays a message and does not insert the payment.
- If the amount is positive, it starts a transaction and inserts a row into the `pago` table.
- If the insertion succeeds, it commits the transaction with `COMMIT`.
- If an SQL exception occurs, the handler executes `ROLLBACK` and displays the specified error message.

### Parameters
| Parameter | Type | Description |
|---|---|---|
| `p_codigo_cliente` | `INT` | Customer code |
| `p_forma_pago` | `VARCHAR(40)` | Payment method |
| `p_id_transaccion` | `VARCHAR(50)` | Transaction identifier |
| `p_fecha_pago` | `DATE` | Payment date |
| `p_total` | `DECIMAL(15,2)` | Payment amount |

### Test cases
1. Negative amount: should display `El importe debe ser mayor que 0.` and insert nothing.
2. Non-existent customer code: should raise an SQL exception, execute `ROLLBACK` and display the error message.
3. Valid customer and positive amount: should insert the payment and display `Pago insertado correctamente.`.

All three scenarios were successfully tested in MySQL Workbench. To prevent duplicate insertions when repeating the exercise, the test commands in the script are commented out. Use a new transaction identifier for every successful execution.

### SQL concepts
`CREATE PROCEDURE`, `IN` parameters, `IF / ELSE`, `DECLARE EXIT HANDLER`, `SQLEXCEPTION`, `START TRANSACTION`, `COMMIT`, `ROLLBACK` and `INSERT INTO`.

### Database
`jardineria`.

### Solution
The procedure definition and test cases are available in [scripts.sql](scripts.sql).

### How to run
Open `scripts.sql` in MySQL Workbench and execute the complete script to create the procedure. Then uncomment and run each test case individually. Use a new `id_transaccion` for every successful insertion.
