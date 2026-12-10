-- =====================================================================
-- REINICIAR LA BASE
-- Borra todo lo que crea el proyecto, en orden inverso al de creación:
-- disparadores, funciones, procedimientos, la bitácora y las 28 tablas.
-- Solo para volver a empezar desde cero en un entorno de pruebas.
-- Se puede ejecutar también sobre una base vacía (IF EXISTS).
-- =====================================================================

-- 011 - Disparadores: primero el disparador y después su función
DROP TRIGGER IF EXISTS trg_bitacora_pago ON pago;
DROP TRIGGER IF EXISTS trg_proteger_pago ON pago;
DROP TRIGGER IF EXISTS trg_validar_edad ON inscripcion;
DROP TRIGGER IF EXISTS trg_validar_cupo ON inscripcion;
DROP FUNCTION IF EXISTS fn_registrar_bitacora_pago();
DROP FUNCTION IF EXISTS fn_proteger_pago();
DROP FUNCTION IF EXISTS fn_validar_edad();
DROP FUNCTION IF EXISTS fn_validar_cupo();
DROP TABLE IF EXISTS bitacora_pago;

-- 010 - Procedimientos: se borran con los tipos de sus parámetros
DROP PROCEDURE IF EXISTS cancelar_inscripcion(INTEGER, DATE);
DROP PROCEDURE IF EXISTS registrar_pago(INTEGER, DATE, VARCHAR);
DROP PROCEDURE IF EXISTS registrar_inscripcion(INTEGER, INTEGER, INTEGER, DATE, NUMERIC);

-- 007
DROP TABLE IF EXISTS convocatoria;
DROP TABLE IF EXISTS partido;
DROP TABLE IF EXISTS torneo;
-- 006
DROP TABLE IF EXISTS evaluacion_fisica;
DROP TABLE IF EXISTS lesion;
DROP TABLE IF EXISTS certificado_medico;
-- 005
DROP TABLE IF EXISTS asistencia;
DROP TABLE IF EXISTS entrenamiento;
-- 004
DROP TABLE IF EXISTS pago;
DROP TABLE IF EXISTS beca_inscripcion;
DROP TABLE IF EXISTS beca;
DROP TABLE IF EXISTS inscripcion;
-- 003
DROP TABLE IF EXISTS horario_grupo;
DROP TABLE IF EXISTS grupo;
DROP TABLE IF EXISTS escenario;
-- 002
DROP TABLE IF EXISTS estudiante_acudiente;
DROP TABLE IF EXISTS estudiante;
DROP TABLE IF EXISTS acudiente;
DROP TABLE IF EXISTS entrenador;
DROP TABLE IF EXISTS persona;
-- 001
DROP TABLE IF EXISTS equipo_rival;
DROP TABLE IF EXISTS eps;
DROP TABLE IF EXISTS tipo_lesion;
DROP TABLE IF EXISTS sede;
DROP TABLE IF EXISTS tipo_escenario;
DROP TABLE IF EXISTS parentesco;
DROP TABLE IF EXISTS categoria;
DROP TABLE IF EXISTS deporte;
