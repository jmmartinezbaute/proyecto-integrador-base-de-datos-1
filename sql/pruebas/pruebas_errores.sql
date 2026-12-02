-- =====================================================================
-- PRUEBAS DE ERRORES
-- Cada sentencia de la parte 1 debe FALLAR a propósito y no cambiar datos.
-- Se ejecutan una por una después de las migraciones y los datos semilla.
-- La parte 2 muestra que CASCADE y SET NULL funcionan; va entre
-- BEGIN y ROLLBACK para no dejar cambios en los datos.
-- =====================================================================

-- =====================================================================
-- PARTE 1 - SENTENCIAS QUE DEBEN FALLAR
-- =====================================================================

-- PRUEBA 1 - RN-01 (uq_persona_documento) - SQLSTATE 23505
-- Documento repetido: 1065001001 ya pertenece a la persona 1.
INSERT INTO persona (id_persona, tipo_documento, num_documento, nombres, apellidos, fecha_nacimiento, genero, direccion)
VALUES (99, 'CC', '1065001001', 'Persona', 'Repetida', '1990-01-01', 'O', 'Calle 1 # 1-1');

-- PRUEBA 2 - RN-11 (ck_pago_estado_datos) - SQLSTATE 23514
-- Pago PAGADO sin fecha_pago ni metodo_pago.
INSERT INTO pago (id_pago, id_inscripcion, periodo_anio, periodo_mes, valor, fecha_vencimiento, estado)
VALUES (99, 3, 2026, 9, 120000.00, '2026-09-05', 'PAGADO');

-- PRUEBA 3 - RN-09 (uq_pago_periodo) - SQLSTATE 23505
-- La inscripción 4 ya tiene pago para 2026-10 (pago 5).
INSERT INTO pago (id_pago, id_inscripcion, periodo_anio, periodo_mes, valor, fecha_vencimiento, estado)
VALUES (99, 4, 2026, 10, 90000.00, '2026-10-05', 'PENDIENTE');

-- PRUEBA 4 - RN-13 (fk_pago_inscripcion, RESTRICT) - SQLSTATE 23503
-- La inscripción 1 tiene pagos asociados.
DELETE FROM inscripcion WHERE id_inscripcion = 1;

-- PRUEBA 5 - RN-03 (fk_inscripcion_estudiante, RESTRICT) - SQLSTATE 23503
-- Borrar a la persona 21 intenta borrar en cascada su rol de estudiante,
-- pero el estudiante tiene inscripciones (RESTRICT) y se cancela todo el borrado.
DELETE FROM persona WHERE id_persona = 21;

-- PRUEBA 6 - RN-06 (NOT NULL en grupo.id_entrenador) - SQLSTATE 23502
INSERT INTO grupo (id_grupo, id_deporte, id_categoria, id_entrenador, seccion, cupo_maximo)
VALUES (99, 3, 3, NULL, 'A', 12);

-- PRUEBA 7 - RN-07 (ck_categoria_edades) - SQLSTATE 23514
-- edad_minima (15) mayor que edad_maxima (10).
INSERT INTO categoria (id_categoria, nombre, edad_minima, edad_maxima)
VALUES (99, 'Sub-99', 15, 10);

-- PRUEBA 8 - RN-24 (ck_partido_marcador) - SQLSTATE 23514
-- Partido JUGADO sin marcador.
INSERT INTO partido (id_partido, id_torneo, id_grupo, id_equipo_rival, id_escenario, fecha, hora_inicio, hora_finalizacion, estado)
VALUES (99, 1, 1, 1, 1, '2026-12-01', '10:00', '11:30', 'JUGADO');

-- PRUEBA 9 - RN-27 (ck_beca_porcentaje) - SQLSTATE 23514
-- Descuento de 100 % (máximo permitido: 90).
INSERT INTO beca (id_beca, nombre, tipo_beca, porcentaje_descuento)
VALUES (99, 'Beca Total', 'OTRA', 100.00);

-- PRUEBA 10 - RN-29 (ck_pago_beca) - SQLSTATE 23514
-- Pago con descuento pero sin beca aplicada.
INSERT INTO pago (id_pago, id_inscripcion, id_beca_inscripcion, periodo_anio, periodo_mes, valor, valor_descuento, fecha_vencimiento, estado)
VALUES (99, 3, NULL, 2026, 12, 100000.00, 20000.00, '2026-12-05', 'PENDIENTE');

-- PRUEBA 11 - Género de un carácter (ck_persona_genero) - SQLSTATE 23514
-- Solo se admite M, F u O.
INSERT INTO persona (id_persona, tipo_documento, num_documento, nombres, apellidos, fecha_nacimiento, genero, direccion)
VALUES (99, 'CC', '1065009999', 'Persona', 'Prueba', '1990-01-01', 'X', 'Calle 1 # 1-1');

-- PRUEBA 12 - Catálogo (fk_ea_parentesco) - SQLSTATE 23503
-- El parentesco 99 no existe en la lista.
UPDATE estudiante_acudiente SET id_parentesco = 99 WHERE id_estudiante = 21;

-- PRUEBA 13 - Catálogo en uso (fk_lesion_tipo, RESTRICT) - SQLSTATE 23503
-- 'Esguince' lo usa la lesión 1; se desactiva (activo = FALSE), no se borra.
DELETE FROM tipo_lesion WHERE id_tipo_lesion = 1;

-- PRUEBA 14 - Nivel de certificación (ck_entrenador_nivel) - SQLSTATE 23514
-- Solo se admite 1, 2 o 3.
UPDATE entrenador SET nivel_certificacion = 5 WHERE id_entrenador = 1;

-- PRUEBA 15 - Sesión duplicada (uq_entren_grupo_fecha) - SQLSTATE 23505
-- El grupo 1 ya tiene sesión el 2026-10-20 a las 16:00.
INSERT INTO entrenamiento (id_entrenamiento, id_grupo, id_entrenador, id_escenario, fecha, hora_inicio, hora_finalizacion)
VALUES (99, 1, 1, 1, '2026-10-20', '16:00', '17:30');

-- PRUEBA 16 - Escenario ocupado (uq_horario_escenario) - SQLSTATE 23505
-- El escenario 1 ya tiene un grupo los martes (2) a las 16:00.
INSERT INTO horario_grupo (id_horario, id_grupo, id_escenario, dia_semana, hora_inicio, hora_finalizacion)
VALUES (99, 5, 1, 2, '16:00', '17:30');

-- PRUEBA 17 - Certificado duplicado (uq_cert_estudiante_fecha) - SQLSTATE 23505
INSERT INTO certificado_medico (id_certificado, id_estudiante, fecha_expedicion, fecha_vencimiento, concepto)
VALUES (99, 21, '2026-01-10', '2027-01-10', 'APTO');

-- PRUEBA 18 - Fecha de alta anterior a la lesión (ck_lesion_alta) - SQLSTATE 23514
UPDATE lesion SET fecha_alta = '2026-09-01' WHERE id_lesion = 2;


-- PRUEBA 19 - RN-02 (NOT NULL en estudiante_acudiente.id_parentesco) - SQLSTATE 23502
-- Todo vínculo registra el parentesco. Daniela (26) aún no tiene acudiente.
INSERT INTO estudiante_acudiente (id_estudiante, id_acudiente, id_parentesco) VALUES (26, 15, NULL);

-- PRUEBA 20 - RN-02 (ck_ea_distintos) - SQLSTATE 23514
-- Nadie es su propio acudiente.
INSERT INTO estudiante_acudiente (id_estudiante, id_acudiente, id_parentesco) VALUES (26, 26, 6);

-- PRUEBA 21 - Catálogo (fk_escenario_tipo) - SQLSTATE 23503
-- El tipo de escenario 99 no existe en la lista.
INSERT INTO escenario (id_escenario, id_tipo_escenario, id_sede, nombre)
VALUES (99, 99, 1, 'Escenario de Prueba');

-- PRUEBA 22 - Cupo del grupo (ck_grupo_cupo) - SQLSTATE 23514
-- El cupo máximo debe ser mayor que 0.
INSERT INTO grupo (id_grupo, id_deporte, id_categoria, id_entrenador, seccion, cupo_maximo)
VALUES (99, 1, 1, 1, 'Z', 0);

-- PRUEBA 23 - RN-05 (uq_grupo_seccion) - SQLSTATE 23505
-- Fútbol (1) Sub-12 (3) sección A ya existe (grupo 1).
INSERT INTO grupo (id_grupo, id_deporte, id_categoria, id_entrenador, seccion, cupo_maximo)
VALUES (99, 1, 3, 1, 'A', 10);

-- PRUEBA 24 - PAGADO exige fecha_pago (ck_pago_estado_datos) - SQLSTATE 23514
-- Tiene método de pago pero no fecha_pago.
INSERT INTO pago (id_pago, id_inscripcion, periodo_anio, periodo_mes, valor, fecha_vencimiento, metodo_pago, estado)
VALUES (99, 3, 2026, 12, 120000.00, '2026-12-05', 'EFECTIVO', 'PAGADO');

-- PRUEBA 25 - RN-03 (fk_grupo_entrenador, RESTRICT) - SQLSTATE 23503
-- Borrar a la persona 1 borraría en cascada su rol de entrenador, pero el
-- entrenador 1 tiene grupos a cargo (RESTRICT) y se cancela todo el borrado.
DELETE FROM persona WHERE id_persona = 1;

-- PRUEBA 26 - Tipo BOOLEAN (activo) - SQLSTATE 22P02
-- Un estado de dos valores solo acepta TRUE o FALSE.
UPDATE estudiante SET activo = 'quizas' WHERE id_estudiante = 21;

-- PRUEBA 27 - Tipo CHAR(1) (persona.genero) - SQLSTATE 22001
-- Dos caracteres no caben en CHAR(1).
INSERT INTO persona (id_persona, tipo_documento, num_documento, nombres, apellidos, fecha_nacimiento, genero, direccion)
VALUES (99, 'CC', '1065009998', 'Persona', 'Prueba', '1990-01-01', 'MM', 'Calle 1 # 1-1');

-- PRUEBA 28 - RN-04 (uq_estudiante_acudiente) - SQLSTATE 23505
-- Cada deportista tiene un solo acudiente principal: Mateo (21) ya tiene a Marta (11).
INSERT INTO estudiante_acudiente (id_estudiante, id_acudiente, id_parentesco) VALUES (21, 12, 2);


-- =====================================================================
-- PARTE 2 - CASCADE Y SET NULL (deben funcionar)
-- =====================================================================

-- PRUEBA 29 - CASCADE: una persona registrada por error, sin historial
BEGIN;
INSERT INTO persona (id_persona, tipo_documento, num_documento, nombres, apellidos, fecha_nacimiento, genero, direccion)
VALUES (98, 'TI', '1100209998', 'Registro', 'Por Error', '2015-05-05', 'M', 'Calle 2 # 2-2');
INSERT INTO estudiante (id_estudiante, id_eps) VALUES (98, 3);
INSERT INTO estudiante_acudiente (id_estudiante, id_acudiente, id_parentesco) VALUES (98, 11, 1);
INSERT INTO certificado_medico (id_certificado, id_estudiante, fecha_expedicion, fecha_vencimiento, concepto)
VALUES (98, 98, '2026-11-01', '2027-11-01', 'APTO');

DELETE FROM persona WHERE id_persona = 98;
-- Resultado esperado: 0, 0 y 0 (el estudiante, su vínculo y su certificado se borraron en cascada)
SELECT (SELECT COUNT(*) FROM estudiante WHERE id_estudiante = 98) AS estudiantes,
       (SELECT COUNT(*) FROM estudiante_acudiente WHERE id_estudiante = 98) AS vinculos,
       (SELECT COUNT(*) FROM certificado_medico WHERE id_estudiante = 98) AS certificados;
ROLLBACK;

-- PRUEBA 30 - SET NULL: se borra un entrenamiento que tiene una lesión asociada
BEGIN;
DELETE FROM entrenamiento WHERE id_entrenamiento = 1;
-- Resultado esperado: la lesión 1 sigue existiendo con id_entrenamiento NULL,
-- y la asistencia de esa sesión se borró en cascada (0)
SELECT id_lesion, id_entrenamiento FROM lesion WHERE id_lesion = 1;
SELECT COUNT(*) AS asistencias_sesion_1 FROM asistencia WHERE id_entrenamiento = 1;
ROLLBACK;

-- PRUEBA 31 - CASCADE: el entrenador es una especialización de persona y no existe sin ella
BEGIN;
INSERT INTO persona (id_persona, tipo_documento, num_documento, nombres, apellidos, fecha_nacimiento, genero, direccion)
VALUES (97, 'CC', '1065009997', 'Entrenador', 'De Prueba', '1990-01-01', 'M', 'Calle 3 # 3-3');
INSERT INTO entrenador (id_entrenador, nivel_certificacion, salario, fecha_ingreso)
VALUES (97, 1, 2400000.00, '2026-11-01');

DELETE FROM persona WHERE id_persona = 97;
-- Resultado esperado: 0 (el entrenador se borró en cascada junto con la persona)
SELECT COUNT(*) AS entrenadores FROM entrenador WHERE id_entrenador = 97;
ROLLBACK;

-- PRUEBA 32 - El nombre del grupo (sección) se puede repetir en otro deporte/categoría
BEGIN;
INSERT INTO grupo (id_grupo, id_deporte, id_categoria, id_entrenador, seccion, cupo_maximo)
VALUES (97, 4, 1, 4, 'A', 10);
-- Resultado esperado: 8 (los 7 grupos de la semilla con sección 'A' + este; sin error)
SELECT COUNT(*) AS grupos_seccion_a FROM grupo WHERE seccion = 'A';
ROLLBACK;

-- PRUEBA 33 - CASCADE: se borra un acudiente y solo se borran sus vínculos
-- Sandra (13) es acudiente de Isabella (24) y de Emilio (27).
BEGIN;
DELETE FROM acudiente WHERE id_acudiente = 13;
-- Resultado esperado: 0 vínculos de Sandra; Isabella y Emilio siguen registrados (2)
SELECT (SELECT COUNT(*) FROM estudiante_acudiente WHERE id_acudiente = 13) AS vinculos_sandra,
       (SELECT COUNT(*) FROM estudiante WHERE id_estudiante IN (24, 27)) AS estudiantes;
ROLLBACK;
