-- CLUB DEPORTIVO 300% - Complemento SQL
-- Ejecutar después de las migraciones y los datos semilla.

-- ================================================================
-- 012 - TRANSACCIONES Y NIVELES DE AISLAMIENTO
-- ================================================================
-- Los ejemplos están comentados para que ejecutar el archivo entero
-- no cambie los datos semilla ni genere errores de manera intencional.
-- Descomentar y ejecutar cada bloque seleccionado, en base de pruebas.

-- PRUEBA POSITIVA: se registra una inscripción válida y se cancela.
-- BEGIN;
-- CALL registrar_inscripcion(9001, 26, 7, DATE '2026-12-02', 75000);
-- SELECT * FROM inscripcion WHERE id_inscripcion = 9001;
-- CALL cancelar_inscripcion(9001, DATE '2026-12-03');
-- SELECT * FROM inscripcion WHERE id_inscripcion = 9001;
-- ROLLBACK;

-- PRUEBA POSITIVA: registrar el cobro pendiente 2 sin dejar cambios.
-- BEGIN;
-- CALL registrar_pago(2, DATE '2026-12-02', 'EFECTIVO');
-- SELECT * FROM pago WHERE id_pago = 2;
-- ROLLBACK;

-- PRUEBA NEGATIVA: edad fuera de categoría (error esperado).
-- BEGIN;
-- CALL registrar_inscripcion(9002, 21, 7, DATE '2026-12-02', 80000);
-- ROLLBACK;

-- PRUEBA NEGATIVA: grupo lleno (error esperado; ejecutar ROLLBACK aparte).
-- BEGIN;
-- UPDATE grupo SET cupo_maximo = 2 WHERE id_grupo = 1;
-- CALL registrar_inscripcion(9003, 21, 1, DATE '2026-12-02', 80000);
-- ROLLBACK;

-- PRUEBA NEGATIVA: eliminación de un pago (error esperado).
-- BEGIN;
-- DELETE FROM pago WHERE id_pago = 2;
-- ROLLBACK;

-- OPERACIÓN ATÓMICA: registrar dos cobros en una sola transacción.
-- Si uno falla, ejecutar ROLLBACK: no se confirma ninguno.
-- BEGIN;
-- CALL registrar_pago(2, DATE '2026-12-02', 'EFECTIVO');
-- CALL registrar_pago(5, DATE '2026-12-02', 'TRANSFERENCIA');
-- SELECT id_pago, estado FROM pago WHERE id_pago IN (2, 5);
-- ROLLBACK; -- Para practicar. En una operación real exitosa: COMMIT.

-- PRÁCTICAS CON DOS QUERY TOOLS (A y B) de la misma base de pruebas.
-- Abrir conexiones independientes, con autocommit habilitado.
-- Cada línea debe ejecutarse seleccionándola y quitando los dos guiones.

-- 1. READ UNCOMMITTED: en PostgreSQL equivale a READ COMMITTED.
-- BEGIN; -- Sesión B
-- UPDATE grupo SET cupo_maximo = 21 WHERE id_grupo = 1; -- Sesión B
-- BEGIN ISOLATION LEVEL READ UNCOMMITTED; -- Sesión A
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20, no 21 -- Sesión A
-- ROLLBACK; -- Sesión B
-- COMMIT; -- Sesión A

-- 2. READ COMMITTED: dos lecturas pueden observar valores distintos.
-- BEGIN ISOLATION LEVEL READ COMMITTED; -- Sesión A
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20 -- Sesión A
-- BEGIN; -- Sesión B
-- UPDATE grupo SET cupo_maximo = 21 WHERE id_grupo = 1; -- Sesión B
-- COMMIT; -- Sesión B
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 21 -- Sesión A
-- COMMIT; -- Sesión A
-- UPDATE grupo SET cupo_maximo = 20 WHERE id_grupo = 1; -- Sesión B

-- 3. REPEATABLE READ: mantiene el snapshot de la primera consulta.
-- BEGIN ISOLATION LEVEL REPEATABLE READ; -- Sesión A
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20 -- Sesión A
-- BEGIN; -- Sesión B
-- UPDATE grupo SET cupo_maximo = 21 WHERE id_grupo = 1; -- Sesión B
-- COMMIT; -- Sesión B
-- SELECT cupo_maximo FROM grupo WHERE id_grupo = 1; -- 20 -- Sesión A
-- COMMIT; -- Sesión A
-- UPDATE grupo SET cupo_maximo = 20 WHERE id_grupo = 1; -- Sesión B

-- 4. SERIALIZABLE: evita resultados incompatibles con un orden serial.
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
