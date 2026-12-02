-- =====================================================================
-- REINICIAR LA BASE
-- Borra las 28 tablas en orden inverso al de creación.
-- Solo para volver a empezar desde cero en un entorno de pruebas.
-- =====================================================================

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
