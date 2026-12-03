-- =====================================================================
-- DATOS SEMILLA
-- Datos ficticios pero coherentes para probar el modelo y las consultas.
-- Se ejecuta después de todas las migraciones, sobre la base vacía.
-- Ningún dato corresponde a personas reales.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Catálogos
-- ---------------------------------------------------------------------

INSERT INTO deporte (id_deporte, nombre) VALUES
(1, 'Fútbol'),
(2, 'Baloncesto'),
(3, 'Voleibol'),
(4, 'Tenis');

INSERT INTO categoria (id_categoria, nombre, edad_minima, edad_maxima) VALUES
(1, 'Sub-8',  6,  8),
(2, 'Sub-10', 9,  10),
(3, 'Sub-12', 11, 12),
(4, 'Sub-14', 13, 14),
(5, 'Sub-16', 15, 16),
(6, 'Sub-18', 17, 18),
(7, 'Sub-20', 19, 20);

INSERT INTO parentesco (id_parentesco, nombre) VALUES
(1, 'Madre'),
(2, 'Padre'),
(3, 'Abuelo(a)'),
(4, 'Tío(a)'),
(5, 'Hermano(a)'),
(6, 'Otro');

INSERT INTO tipo_escenario (id_tipo_escenario, nombre) VALUES
(1, 'Cancha de fútbol'),
(2, 'Cancha de baloncesto'),
(3, 'Cancha de voleibol'),
(4, 'Cancha de tenis'),
(5, 'Cancha múltiple'),
(6, 'Coliseo cubierto'),
(7, 'Gimnasio');

INSERT INTO sede (id_sede, nombre, direccion) VALUES
(1, 'Sede Principal', 'Calle 44 # 12-30, Valledupar'),
(2, 'Sede Norte',     'Cra 19 # 50-15, Valledupar');

INSERT INTO tipo_lesion (id_tipo_lesion, nombre) VALUES
(1, 'Esguince'),
(2, 'Fractura'),
(3, 'Contusión'),
(4, 'Tendinitis'),
(5, 'Desgarro'),
(6, 'Otra');

INSERT INTO eps (id_eps, nombre) VALUES
(1, 'Nueva EPS'),
(2, 'Sanitas'),
(3, 'Salud Total');

INSERT INTO equipo_rival (id_equipo_rival, nombre) VALUES
(1, 'Deportivo Los Cardones'),
(2, 'Academia Sabanas FC'),
(3, 'Club Baloncesto Pilonera'),
(4, 'Voley Caribe'),
(5, 'Voley Santa Marta'),
(6, 'Atlético Costa');

-- ---------------------------------------------------------------------
-- Personas y roles
-- Los menores no tienen teléfono propio: su contacto es el acudiente.
-- ---------------------------------------------------------------------

INSERT INTO persona (id_persona, tipo_documento, num_documento, nombres, apellidos, fecha_nacimiento, genero, telefono, correo, direccion, fecha_registro) VALUES
-- Entrenadores
(1,   'CC', '1065001001', 'Carlos Andrés',   'Mejía Pérez',      '1985-03-12', 'M', '3001112201', 'carlos.mejia@club300.co',     'Cra 9 # 12-34, Valledupar',    '2026-01-05 08:00:00'),
(2,   'CC', '1065001002', 'Laura Marcela',   'Ortiz Díaz',       '1990-07-21', 'F', '3001112202', 'laura.ortiz@club300.co',      'Calle 15 # 7-20, Valledupar',  '2026-01-05 08:10:00'),
(3,   'CC', '1065001003', 'Julián David',    'Romero Cuello',    '1988-11-05', 'M', '3001112203', 'julian.romero@club300.co',    'Cra 12 # 20-15, Valledupar',   '2026-01-05 08:20:00'),
(4,   'CC', '1065001004', 'Andrea Paola',    'Vega Serna',       '1992-01-30', 'F', '3001112204', 'andrea.vega@club300.co',      'Calle 6 # 14-08, Valledupar',  '2026-01-05 08:30:00'),
(5,   'CC', '1065001005', 'Ricardo Luis',    'Fuentes Maestre',  '1983-09-18', 'M', '3001112205', 'ricardo.fuentes@club300.co',  'Cra 19 # 9-41, Valledupar',    '2026-01-05 08:40:00'),
-- Acudientes
(11,  'CC', '1065002011', 'Marta Lucía',     'Castro Rojas',     '1980-04-02', 'F', '3012223311', 'marta.castro@correo.com',     'Cra 5 # 18-22, Valledupar',    '2026-01-10 09:00:00'),
(12,  'CC', '1065002012', 'Pedro Pablo',     'Daza Molina',      '1978-12-14', 'M', '3012223312', 'pedro.daza@correo.com',       'Calle 21 # 4-16, Valledupar',  '2026-01-10 09:10:00'),
(13,  'CC', '1065002013', 'Sandra Milena',   'Peñaranda Ruiz',   '1984-06-25', 'F', '3012223313', 'sandra.penaranda@correo.com', 'Cra 8 # 25-30, Valledupar',    '2026-01-10 09:20:00'),
(14,  'CC', '1065002014', 'Hernán Darío',    'Quintero Oñate',   '1975-08-09', 'M', '3012223314', 'hernan.quintero@correo.com',  'Calle 10 # 11-05, Valledupar', '2026-01-10 09:30:00'),
(15,  'CC', '1065002015', 'Gloria Inés',     'Barros Linares',   '1982-02-17', 'F', '3012223315', NULL,                          'Cra 14 # 6-12, Valledupar',    '2026-01-10 09:40:00'),
(111, 'CC', '1065002111', 'Jorge Enrique',   'Maestre Sierra',   '1981-03-08', 'M', '3012223411', 'jorge.maestre@correo.com',    'Calle 12 # 9-18, Valledupar',  '2026-09-28 09:00:00'),
(112, 'CC', '1065002112', 'Luz Marina',      'Orozco Pava',      '1983-09-27', 'F', '3012223412', 'luz.orozco@correo.com',       'Cra 11 # 22-05, Valledupar',   '2026-09-28 09:10:00'),
-- Estudiantes
(21,  'TI', '1100200021', 'Mateo',           'Pérez Castro',     '2014-05-10', 'M', NULL,         NULL,                          'Cra 5 # 18-22, Valledupar',    '2026-01-15 10:00:00'),
(22,  'TI', '1100200022', 'Valentina',       'Pérez Castro',     '2016-08-22', 'F', NULL,         NULL,                          'Cra 5 # 18-22, Valledupar',    '2026-01-15 10:05:00'),
(23,  'TI', '1100200023', 'Santiago',        'Daza Molina',      '2012-02-17', 'M', NULL,         NULL,                          'Calle 21 # 4-16, Valledupar',  '2026-02-01 10:00:00'),
(24,  'TI', '1100200024', 'Isabella',        'Ruiz Peñaranda',   '2010-10-09', 'F', NULL,         NULL,                          'Cra 8 # 25-30, Valledupar',    '2026-02-01 10:10:00'),
(25,  'TI', '1100200025', 'Samuel',          'Quintero Oñate',   '2009-06-15', 'M', NULL,         NULL,                          'Calle 10 # 11-05, Valledupar', '2026-01-20 10:00:00'),
(26,  'CC', '1065002026', 'Daniela',         'Mejía Torres',     '2007-03-03', 'F', '3012223326', 'daniela.mejia@correo.com',    'Cra 3 # 13-27, Valledupar',    '2026-03-01 10:00:00'),
(27,  'RC', '1100200027', 'Emilio',          'Charris Lobo',     '2018-01-25', 'M', NULL,         NULL,                          'Cra 8 # 25-30, Valledupar',    '2026-01-15 10:15:00'),
(121, 'TI', '1100200121', 'Juan Esteban',    'Maestre Villazón', '2013-04-12', 'M', NULL,         NULL,                          'Calle 12 # 9-18, Valledupar',  '2026-10-01 10:00:00'),
(122, 'TI', '1100200122', 'Sofía Alejandra', 'Gutiérrez Orozco', '2015-09-30', 'F', NULL,         NULL,                          'Cra 11 # 22-05, Valledupar',   '2026-10-01 10:05:00');

-- nivel_certificacion: 1, 2 o 3 (se muestra como 'Nivel ' || nivel_certificacion)
INSERT INTO entrenador (id_entrenador, nivel_certificacion, salario, fecha_ingreso, activo) VALUES
(1, 3, 2800000.00, '2020-02-01', TRUE),
(2, 2, 2600000.00, '2021-03-15', TRUE),
(3, 2, 2500000.00, '2022-01-10', TRUE),
(4, 2, 2700000.00, '2019-08-20', TRUE),
(5, 1, 2400000.00, '2023-05-02', TRUE);

INSERT INTO acudiente (id_acudiente, telefono_alterno) VALUES
(11,  '3104445511'),
(12,  '3104445512'),
(13,  '3104445513'),
(14,  NULL),
(15,  '3104445515'),   -- registrada, sin deportistas a cargo por ahora
(111, '3104445611'),
(112, NULL);

-- id_eps: 1 Nueva EPS, 2 Sanitas, 3 Salud Total
INSERT INTO estudiante (id_estudiante, id_eps, activo) VALUES
(21,  3, TRUE),
(22,  3, TRUE),
(23,  1, TRUE),
(24,  2, TRUE),
(25,  3, TRUE),
(26,  2, TRUE),
(27,  1, TRUE),
(121, 1, TRUE),
(122, 3, TRUE);

-- id_parentesco: 1 Madre, 2 Padre, 4 Tío(a)
-- Sandra (13) es madre de Isabella (24) y tía de Emilio (27): el parentesco va en cada vínculo.
-- Daniela (26) es mayor de edad y no tiene acudiente.
INSERT INTO estudiante_acudiente (id_estudiante, id_acudiente, id_parentesco) VALUES
(21,  11,  1),
(22,  11,  1),
(23,  12,  2),
(24,  13,  1),
(25,  14,  2),
(27,  13,  4),
(121, 111, 2),
(122, 112, 1);

-- ---------------------------------------------------------------------
-- Oferta deportiva
-- ---------------------------------------------------------------------

INSERT INTO escenario (id_escenario, id_tipo_escenario, id_sede, nombre, activo) VALUES
(1, 1, 1, 'Cancha Sintética Principal', TRUE),
(2, 5, 2, 'Cancha Múltiple Norte',      TRUE),
(3, 6, 1, 'Coliseo Cubierto',           TRUE),
(4, 4, 1, 'Cancha de Tenis 1',          TRUE),
(5, 5, 2, 'Cancha Auxiliar',            FALSE);

-- Nombre completo del grupo = deporte + categoría + sección (por ejemplo, Fútbol Sub-12 A)
INSERT INTO grupo (id_grupo, id_deporte, id_categoria, id_entrenador, seccion, cupo_maximo, activo) VALUES
(1, 1, 3, 1, 'A', 20, TRUE),
(2, 2, 2, 2, 'A', 15, TRUE),
(3, 3, 5, 3, 'A', 14, TRUE),
(4, 4, 4, 4, 'A',  8, TRUE),
(5, 1, 6, 1, 'A', 22, TRUE),
(6, 1, 1, 5, 'A', 18, TRUE),
(7, 2, 7, 2, 'A', 12, TRUE);

INSERT INTO horario_grupo (id_horario, id_grupo, id_escenario, dia_semana, hora_inicio, hora_finalizacion) VALUES
(1, 1, 1, 2, '16:00', '17:30'),
(2, 1, 1, 4, '16:00', '17:30'),
(3, 2, 3, 1, '15:00', '16:30'),
(4, 3, 3, 3, '17:00', '18:30'),
(5, 4, 4, 5, '15:30', '17:00'),
(6, 5, 1, 2, '18:00', '19:30'),
(7, 6, 2, 6, '09:00', '10:30');

-- ---------------------------------------------------------------------
-- Inscripciones, becas y pagos
-- ---------------------------------------------------------------------

INSERT INTO inscripcion (id_inscripcion, id_estudiante, id_grupo, fecha_inscripcion, fecha_finalizacion, mensualidad_pactada, estado) VALUES
(1,   21,  1, '2026-01-15', NULL,         80000.00,  'ACTIVA'),
(2,   22,  2, '2026-01-15', NULL,         70000.00,  'ACTIVA'),
(3,   23,  4, '2026-02-01', NULL,         120000.00, 'ACTIVA'),
(4,   24,  3, '2026-02-01', NULL,         90000.00,  'ACTIVA'),
(5,   25,  5, '2026-01-20', NULL,         85000.00,  'ACTIVA'),
(6,   26,  7, '2026-03-01', '2026-08-31', 75000.00,  'FINALIZADA'),
(7,   27,  6, '2026-01-15', NULL,         65000.00,  'ACTIVA'),
-- Corregida: antes ponía a un estudiante de 11 años en un grupo Sub-10
(8,   26,  7, '2026-09-01', '2026-10-15', 75000.00,  'CANCELADA'),
(101, 121, 4, '2026-10-01', NULL,         120000.00, 'ACTIVA'),
(102, 122, 1, '2026-10-01', NULL,         80000.00,  'ACTIVA');

INSERT INTO beca (id_beca, nombre, tipo_beca, porcentaje_descuento, descripcion, activa) VALUES
(1, 'Beca Deportiva Élite',       'DEPORTIVA',      50.00, 'Para deportistas con resultados destacados.', TRUE),
(2, 'Beca Socioeconómica',        'SOCIOECONOMICA', 30.00, 'Según estudio socioeconómico de la familia.', TRUE),
(3, 'Descuento por Hermanos',     'HERMANOS',       15.00, 'Cuando dos o más hermanos están inscritos.',  TRUE),
(4, 'Beca Rendimiento Académico', 'OTRA',           20.00, 'Para deportistas con buen promedio escolar.', TRUE),
(5, 'Beca Talento Juvenil',       'DEPORTIVA',      40.00, 'Convocatoria cerrada.',                       FALSE);

INSERT INTO beca_inscripcion (id_beca_inscripcion, id_inscripcion, id_beca, fecha_inicio, fecha_fin, estado, observaciones) VALUES
(1, 3, 2, '2026-02-01', NULL,         'VIGENTE',    'Estudio socioeconómico aprobado.'),
(2, 5, 1, '2026-01-20', NULL,         'VIGENTE',    'Campeón departamental 2025.'),
(3, 2, 3, '2026-01-15', NULL,         'VIGENTE',    'Hermana inscrita en el club.'),
(4, 1, 3, '2026-01-15', NULL,         'VIGENTE',    'Hermano inscrito en el club.'),
(5, 7, 4, '2026-01-15', '2026-06-30', 'FINALIZADA', 'Terminó el período académico.'),
(6, 6, 1, '2026-03-01', '2026-05-31', 'REVOCADA',   'Dejó de cumplir la condición deportiva.');

-- Los pagos PENDIENTE con fecha_vencimiento pasada se consideran vencidos al consultar
INSERT INTO pago (id_pago, id_inscripcion, id_beca_inscripcion, periodo_anio, periodo_mes, valor, valor_descuento, fecha_vencimiento, fecha_pago, metodo_pago, estado) VALUES
(1,   1,   4,    2026, 9,  68000.00,  12000.00, '2026-09-05', '2026-09-03', 'TRANSFERENCIA', 'PAGADO'),
(2,   1,   4,    2026, 10, 68000.00,  12000.00, '2026-10-05', NULL,         NULL,            'PENDIENTE'),
(3,   2,   3,    2026, 10, 59500.00,  10500.00, '2026-10-05', '2026-10-02', 'EFECTIVO',      'PAGADO'),
(4,   3,   1,    2026, 10, 84000.00,  36000.00, '2026-10-05', '2026-10-04', 'TARJETA',       'PAGADO'),
(5,   4,   NULL, 2026, 10, 90000.00,  0,        '2026-10-05', NULL,         NULL,            'PENDIENTE'),
(6,   5,   2,    2026, 10, 42500.00,  42500.00, '2026-10-05', '2026-10-01', 'TRANSFERENCIA', 'PAGADO'),
(7,   7,   NULL, 2026, 10, 65000.00,  0,        '2026-10-05', NULL,         NULL,            'PENDIENTE'),
(8,   4,   NULL, 2026, 9,  90000.00,  0,        '2026-09-05', '2026-09-04', 'EFECTIVO',      'PAGADO'),
(9,   6,   6,    2026, 4,  37500.00,  37500.00, '2026-04-05', NULL,         NULL,            'ANULADO'),
(10,  1,   4,    2026, 11, 68000.00,  12000.00, '2026-11-05', NULL,         NULL,            'PENDIENTE'),
(101, 101, NULL, 2026, 10, 120000.00, 0,        '2026-10-05', '2026-10-03', 'TRANSFERENCIA', 'PAGADO'),
(102, 102, NULL, 2026, 11, 80000.00,  0,        '2026-11-05', NULL,         NULL,            'PENDIENTE');

-- ---------------------------------------------------------------------
-- Entrenamientos y asistencia
-- ---------------------------------------------------------------------

INSERT INTO entrenamiento (id_entrenamiento, id_grupo, id_entrenador, id_escenario, fecha, hora_inicio, hora_finalizacion, estado, observaciones) VALUES
(1,   1, 1, 1, '2026-10-20', '16:00', '17:30', 'REALIZADO',  NULL),
(2,   1, 1, 1, '2026-10-22', '16:00', '17:30', 'REALIZADO',  NULL),
(3,   2, 2, 3, '2026-10-19', '15:00', '16:30', 'REALIZADO',  NULL),
(4,   3, 3, 3, '2026-10-21', '17:00', '18:30', 'REALIZADO',  NULL),
(5,   4, 4, 4, '2026-10-23', '15:30', '17:00', 'CANCELADO',  'Cancelado por lluvia.'),
(6,   5, 1, 1, '2026-10-20', '18:00', '19:30', 'REALIZADO',  NULL),
(7,   1, 2, 1, '2026-10-27', '16:00', '17:30', 'PROGRAMADO', 'Reemplaza al entrenador principal.'),
(101, 4, 4, 4, '2026-10-16', '15:30', '17:00', 'REALIZADO',  NULL);

INSERT INTO asistencia (id_asistencia, id_inscripcion, id_entrenamiento, estado_asistencia, fecha_registro) VALUES
(1,   1,   1,   'ASISTIO',     '2026-10-20 17:35:00'),
(2,   1,   2,   'FALTO',       '2026-10-22 17:35:00'),
(3,   2,   3,   'ASISTIO',     '2026-10-19 16:35:00'),
(4,   4,   4,   'ASISTIO',     '2026-10-21 18:35:00'),
(5,   5,   6,   'JUSTIFICADO', '2026-10-20 19:35:00'),
(101, 101, 101, 'ASISTIO',     '2026-10-16 17:05:00');

-- ---------------------------------------------------------------------
-- Salud
-- ---------------------------------------------------------------------

-- El certificado 5 está vencido (no anulado): queda como historial
INSERT INTO certificado_medico (id_certificado, id_estudiante, fecha_expedicion, fecha_vencimiento, concepto, restricciones, anulado) VALUES
(1,   21,  '2026-01-10', '2027-01-10', 'APTO',                   NULL,                             FALSE),
(2,   22,  '2026-01-10', '2027-01-10', 'APTO_CON_RESTRICCIONES', 'Evitar contacto físico fuerte.', FALSE),
(3,   23,  '2026-01-25', '2027-01-25', 'APTO',                   NULL,                             FALSE),
(4,   24,  '2026-01-25', '2027-01-25', 'APTO',                   NULL,                             FALSE),
(5,   25,  '2025-01-15', '2026-01-15', 'APTO',                   NULL,                             FALSE),
(6,   25,  '2026-01-18', '2027-01-18', 'APTO',                   NULL,                             FALSE),
(7,   27,  '2026-01-12', '2027-01-12', 'APTO',                   NULL,                             FALSE),
(101, 121, '2026-09-20', '2027-09-20', 'APTO',                   NULL,                             FALSE),
(102, 122, '2026-09-20', '2027-09-20', 'APTO',                   NULL,                             FALSE);

-- id_tipo_lesion: 1 Esguince, 2 Fractura, 3 Contusión, 4 Tendinitis, 5 Desgarro
-- fecha_alta NULL = en tratamiento
INSERT INTO lesion (id_lesion, id_estudiante, id_entrenamiento, id_tipo_lesion, fecha_lesion, gravedad, descripcion, fecha_alta) VALUES
(1, 21, 1,    1, '2026-10-20', 'LEVE',     'De tobillo. Reposo y hielo.',                       '2026-10-25'),
(2, 23, NULL, 4, '2026-09-12', 'MODERADA', 'De codo. Fisioterapia dos veces por semana.',       NULL),
(3, 24, 4,    3, '2026-10-21', 'LEVE',     'De rodilla.',                                       '2026-10-24'),
(4, 25, NULL, 2, '2026-05-03', 'GRAVE',    'De muñeca. Inmovilización por 6 semanas.',          '2026-06-20'),
(5, 26, NULL, 5, '2026-04-15', 'MODERADA', 'Rotura fibrilar en el muslo. Rehabilitación guiada.', '2026-05-30');

INSERT INTO evaluacion_fisica (id_evaluacion, id_estudiante, id_entrenador, fecha_evaluacion, peso_kg, estatura_cm, frecuencia_reposo, observaciones) VALUES
(1, 21, 1, '2026-03-10', 42.50, 152, 78, 'Buen estado general.'),
(2, 21, 1, '2026-09-10', 45.00, 156, 74, 'Mejora la resistencia.'),
(3, 22, 2, '2026-03-12', 32.00, 138, 80, NULL),
(4, 23, 4, '2026-03-15', 55.50, 166, 70, NULL),
(5, 24, 3, '2026-03-18', 58.00, 168, 68, 'Buena capacidad de salto.'),
(6, 25, 1, '2026-03-20', 68.20, 176, 62, NULL);

-- ---------------------------------------------------------------------
-- Torneos
-- ---------------------------------------------------------------------

INSERT INTO torneo (id_torneo, id_deporte, id_categoria, nombre, tipo_torneo, lugar, fecha_inicio, fecha_fin, estado) VALUES
(1, 1, 3, 'Copa Valledupar Sub-12',            'INTERNO',  NULL,                            '2026-09-05', '2026-09-27', 'FINALIZADO'),
(2, 2, 2, 'Torneo de Baloncesto Cesar Sub-10', 'EXTERNO',  'Coliseo Municipal, Valledupar', '2026-10-10', '2026-11-15', 'EN_CURSO'),
(3, 3, 5, 'Liga Departamental de Voleibol',    'EXTERNO',  'Coliseo de Santa Marta',        '2026-10-15', '2026-11-20', 'EN_CURSO'),
(4, 4, 4, 'Interclubes de Tenis Sub-14',       'AMISTOSO', NULL,                            '2026-12-05', '2026-12-06', 'PROGRAMADO'),
(5, 1, 6, 'Copa Caribe de Fútbol Sub-18',      'EXTERNO',  'Barranquilla',                  '2026-11-07', '2026-11-29', 'PROGRAMADO');

-- id_escenario con valor = partido de local; NULL = de visitante
INSERT INTO partido (id_partido, id_torneo, id_grupo, id_equipo_rival, id_escenario, fecha, hora_inicio, hora_finalizacion, puntos_favor, puntos_contra, estado) VALUES
(1, 1, 1, 1, 1,    '2026-09-12', '10:00', '11:30', 3,    1,    'JUGADO'),
(2, 1, 1, 2, 1,    '2026-09-19', '10:00', '11:30', 0,    2,    'JUGADO'),
(3, 2, 2, 3, NULL, '2026-10-17', '14:00', '15:30', 41,   38,   'JUGADO'),
(4, 3, 3, 4, 3,    '2026-10-24', '16:00', '17:30', 3,    2,    'JUGADO'),
(5, 3, 3, 5, NULL, '2026-11-07', '15:00', '16:30', NULL, NULL, 'PROGRAMADO'),
(6, 5, 5, 6, 1,    '2026-11-14', '10:00', '11:30', NULL, NULL, 'APLAZADO');

INSERT INTO convocatoria (id_convocatoria, id_partido, id_inscripcion, es_titular, minutos_jugados, observaciones) VALUES
(1, 1, 1, TRUE,  60,   'Anotó un gol.'),
(2, 2, 1, TRUE,  55,   NULL),
(3, 3, 2, TRUE,  30,   NULL),
(4, 4, 4, TRUE,  100,  NULL),
(5, 5, 4, FALSE, NULL, 'Convocada para el próximo partido.'),
(6, 6, 5, FALSE, NULL, 'Partido aplazado.');
