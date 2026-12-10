-- CLUB DEPORTIVO 300% - Complemento SQL
-- Ejecutar después de las migraciones, los datos semilla,
-- 010_procedimientos.sql y 011_disparadores.sql.

-- ================================================================
-- 012 - TRANSACCIONES Y NIVELES DE AISLAMIENTO
-- ================================================================
-- Una transacción agrupa varias sentencias en un "todo o nada":
--   BEGIN                  abre la transacción
--   COMMIT                 confirma todo lo hecho desde el BEGIN
--   ROLLBACK               deshace todo lo hecho desde el BEGIN
--   SAVEPOINT marca        pone una marca con nombre
--   ROLLBACK TO SAVEPOINT  deshace solo lo hecho después de la marca;
--                          la transacción sigue abierta
--
-- PARTE A: las tres transacciones del guion. No tienen errores, así
--          que se pueden ejecutar todas en orden (o una por una).
--          Cambian los datos semilla: se ejecutan UNA vez. Para
--          repetirlas: reiniciar.sql y volver a cargar todo.
-- PARTE B: qué pasa si una sentencia falla dentro de una transacción
--          (comentada porque falla a propósito).
-- PARTE C: errores de los procedimientos y disparadores (comentada).
-- PARTE D: niveles de aislamiento con dos sesiones (comentada).
--
-- En pgAdmin, si una sentencia falla dentro de un BEGIN, la
-- transacción queda abierta y abortada: ejecutar ROLLBACK aparte.

-- ################################################################
-- PARTE A - LAS TRES TRANSACCIONES DEL GUION
-- ################################################################

-- ----------------------------------------------------------------
-- TRANSACCIÓN 1 - CONFIRMA (COMMIT)
-- Se paga el cobro 2 (estaba PENDIENTE) y se confirma.
-- Qué queda: el cobro 2 PAGADO con fecha y método, y una fila en la
-- bitácora (PENDIENTE -> PAGADO) escrita por trg_bitacora_pago.
-- ----------------------------------------------------------------
BEGIN;
CALL registrar_pago(2, DATE '2026-12-10', 'EFECTIVO');
COMMIT;

SELECT id_pago, estado, fecha_pago, metodo_pago FROM pago WHERE id_pago = 2;
SELECT * FROM bitacora_pago WHERE id_pago = 2;

-- ----------------------------------------------------------------
-- TRANSACCIÓN 2 - SE DESHACE (ROLLBACK)
-- Se cancela la inscripción 7 por error y se deshace.
-- Dentro de la transacción la inscripción se ve CANCELADA; después
-- del ROLLBACK vuelve a estar ACTIVA, sin fecha de finalización.
-- Qué queda: nada; la base queda como antes del BEGIN.
-- ----------------------------------------------------------------
BEGIN;
CALL cancelar_inscripcion(7, DATE '2026-12-10');
SELECT id_inscripcion, estado, fecha_finalizacion FROM inscripcion WHERE id_inscripcion = 7;  -- CANCELADA
ROLLBACK;

SELECT id_inscripcion, estado, fecha_finalizacion FROM inscripcion WHERE id_inscripcion = 7;  -- ACTIVA

-- ----------------------------------------------------------------
-- TRANSACCIÓN 3 - ROLLBACK TO SAVEPOINT
-- Se paga el cobro 5, se pone una marca y luego se anula por error
-- el cobro 10. Se vuelve a la marca y se confirma.
-- Qué queda: el cobro 5 PAGADO (se hizo antes de la marca) y el
-- cobro 10 sigue PENDIENTE (se hizo después de la marca y se
-- deshizo). En la bitácora queda el cambio del 5; el del 10 también
-- se deshizo, porque la bitácora es parte de la misma transacción.
-- ----------------------------------------------------------------
BEGIN;
CALL registrar_pago(5, DATE '2026-12-10', 'TRANSFERENCIA');
SAVEPOINT antes_de_anular;
UPDATE pago SET estado = 'ANULADO' WHERE id_pago = 10;   -- error: era otro cobro
ROLLBACK TO SAVEPOINT antes_de_anular;
COMMIT;

SELECT id_pago, estado, fecha_pago, metodo_pago FROM pago WHERE id_pago IN (5, 10) ORDER BY id_pago;
SELECT * FROM bitacora_pago ORDER BY id_bitacora;

-- ################################################################
-- PARTE B - QUÉ PASA SI UNA SENTENCIA FALLA (comentada)
-- ################################################################
-- Seleccionar cada bloque, quitar los dos guiones y ejecutar.

-- B1. Sin SAVEPOINT: un error aborta toda la transacción.
-- Después del error, PostgreSQL rechaza cualquier sentencia con
-- "ERROR: current transaction is aborted, commands ignored until end
-- of transaction block" (SQLSTATE 25P02). Solo sirve ROLLBACK, y se
-- pierde también lo que estaba bien (el pago del cobro 102).
-- Aunque se escriba COMMIT, PostgreSQL hace ROLLBACK.
-- BEGIN;
-- CALL registrar_pago(102, DATE '2026-12-10', 'EFECTIVO');  -- bien
-- CALL registrar_pago(9, DATE '2026-12-10', 'EFECTIVO');    -- ERROR: el cobro 9 está ANULADO
-- SELECT estado FROM pago WHERE id_pago = 102;              -- ERROR 25P02
-- ROLLBACK;
-- SELECT estado FROM pago WHERE id_pago = 102;              -- sigue PENDIENTE

-- B2. Con SAVEPOINT: se vuelve a la marca y se conserva lo anterior.
-- Si se ejecuta con COMMIT, el cobro 102 queda PAGADO.
-- BEGIN;
-- CALL registrar_pago(102, DATE '2026-12-10', 'EFECTIVO');  -- bien
-- SAVEPOINT antes_del_9;
-- CALL registrar_pago(9, DATE '2026-12-10', 'EFECTIVO');    -- ERROR: el cobro 9 está ANULADO
-- ROLLBACK TO SAVEPOINT antes_del_9;                        -- la transacción sigue viva
-- SELECT estado FROM pago WHERE id_pago = 102;              -- PAGADO (aún sin confirmar)
-- COMMIT;

-- ################################################################
-- PARTE C - ERRORES DE PROCEDIMIENTOS Y DISPARADORES (comentada)
-- ################################################################
-- Cada bloque falla a propósito y termina en ROLLBACK, así que no
-- deja cambios. Si el error ocurre, ejecutar el ROLLBACK aparte.

-- C1. Procedimiento: el cobro no existe.
-- BEGIN;
-- CALL registrar_pago(999, DATE '2026-12-10', 'EFECTIVO');  -- El cobro 999 no existe
-- ROLLBACK;

-- C2. Procedimiento: la inscripción ya está cancelada.
-- BEGIN;
-- CALL cancelar_inscripcion(8, DATE '2026-12-10');          -- La inscripción 8 ya está CANCELADA
-- ROLLBACK;

-- C3. Disparador BEFORE: edad fuera de la categoría.
-- BEGIN;
-- CALL registrar_inscripcion(9002, 21, 7, DATE '2026-12-10', 80000);
-- ROLLBACK;

-- C4. Disparador BEFORE: grupo lleno (se baja el cupo del grupo 1 a 2,
-- que ya tiene 2 inscritos activos).
-- BEGIN;
-- UPDATE grupo SET cupo_maximo = 2 WHERE id_grupo = 1;
-- CALL registrar_inscripcion(9003, 26, 1, DATE '2026-12-10', 80000);
-- ROLLBACK;

-- C5. Disparador BEFORE: no se puede borrar un pago.
-- BEGIN;
-- DELETE FROM pago WHERE id_pago = 1;                       -- Debe anularse
-- ROLLBACK;

-- ################################################################
-- PARTE D - NIVELES DE AISLAMIENTO (comentada)
-- ################################################################
-- PRÁCTICAS CON DOS QUERY TOOLS (A y B) de la misma base de pruebas.
-- Abrir conexiones independientes, con autocommit habilitado.
-- Cada línea debe ejecutarse seleccionándola y quitando los dos guiones.

-- 1. READ UNCOMMITTED: en PostgreSQL equivale a READ COMMITTED.
-- Anomalía: lectura sucia (leer un cambio que todavía no se confirmó).
-- PostgreSQL nunca la permite: A no ve el 21 que B no ha confirmado.
-- BEGIN; -- Sesión B
-- UPDATE grupo SET cupo_maximo = 21 WHERE id_grupo = 1; -- Sesión B
-- BEGIN ISOLATION LEVEL READ UNCOMMITTED; -- Sesión A
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20, no 21 -- Sesión A
-- ROLLBACK; -- Sesión B
-- COMMIT; -- Sesión A

-- 2. READ COMMITTED: dos lecturas pueden observar valores distintos.
-- Anomalía que permite: lectura no repetible (A lee 20 y luego 21
-- dentro de la misma transacción). Es el nivel por defecto.
-- BEGIN ISOLATION LEVEL READ COMMITTED; -- Sesión A
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20 -- Sesión A
-- BEGIN; -- Sesión B
-- UPDATE grupo SET cupo_maximo = 21 WHERE id_grupo = 1; -- Sesión B
-- COMMIT; -- Sesión B
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 21 -- Sesión A
-- COMMIT; -- Sesión A
-- UPDATE grupo SET cupo_maximo = 20 WHERE id_grupo = 1; -- Sesión B

-- 3. REPEATABLE READ: mantiene el snapshot de la primera consulta.
-- Evita la lectura no repetible: A sigue viendo 20 hasta su COMMIT.
-- BEGIN ISOLATION LEVEL REPEATABLE READ; -- Sesión A
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20 -- Sesión A
-- BEGIN; -- Sesión B
-- UPDATE grupo SET cupo_maximo = 21 WHERE id_grupo = 1; -- Sesión B
-- COMMIT; -- Sesión B
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20 -- Sesión A
-- COMMIT; -- Sesión A
-- UPDATE grupo SET cupo_maximo = 20 WHERE id_grupo = 1; -- Sesión B

-- 4. SERIALIZABLE: evita resultados incompatibles con un orden serial.
-- Anomalía que evita: anomalía de serialización (write skew). Cada
-- sesión lee el total, decide con ese dato y cambia una fila distinta;
-- en REPEATABLE READ las dos confirmarían y el total quedaría en 33.
-- Ejemplo: conservar al menos 34 cupos totales entre grupos 1 y 2.
-- Es una condición de la práctica, no una nueva regla del club.
-- BEGIN ISOLATION LEVEL SERIALIZABLE; -- Sesión A
-- BEGIN ISOLATION LEVEL SERIALIZABLE; -- Sesión B
-- SELECT SUM(cupo_maximo) FROM grupo WHERE id_grupo IN (1, 2); -- 35 -- Sesión A
-- SELECT SUM(cupo_maximo) FROM grupo WHERE id_grupo IN (1, 2); -- 35 -- Sesión B
-- UPDATE grupo SET cupo_maximo = cupo_maximo - 1 WHERE id_grupo = 1; -- Sesión A
-- UPDATE grupo SET cupo_maximo = cupo_maximo - 1 WHERE id_grupo = 2; -- Sesión B
-- COMMIT; -- Sesión A
-- COMMIT; -- Sesión B
-- Se espera que una transacción falle con SQLSTATE 40001 (al actualizar
-- o confirmar). Si falla antes de COMMIT, ejecutar ROLLBACK en esa sesión.
-- En una aplicación se reintenta la transacción completa, comprobando
-- nuevamente el total antes de decidir si se puede reducir otro cupo.
-- Una vez cerradas ambas transacciones, restablecer las semillas:
-- UPDATE grupo SET cupo_maximo = 20 WHERE id_grupo = 1; -- Sesión A
-- UPDATE grupo SET cupo_maximo = 15 WHERE id_grupo = 2; -- Sesión A
