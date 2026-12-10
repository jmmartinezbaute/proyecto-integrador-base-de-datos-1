-- =====================================================================
-- CLUB DEPORTIVO 300% - SCRIPT DE DEMOSTRACIÓN EN VIVO (USO LOCAL)
-- =====================================================================
-- Reúne en un solo archivo los scripts del repositorio, en el orden de
-- ejecución, más las pruebas en vivo de cada demostración.
-- Nota: Dependencias funcionales y normalización se explican aparte
-- en documentos/auditoria de normalizacion club deportivo.md.
--
-- CÓMO USARLO EN pgADMIN
--   - Antes de la sustentación: seleccionar desde el inicio hasta
--     "FIN DE LA PREPARACIÓN" y presionar F5 (crea las 28 tablas y
--     carga los datos semilla).
--   - Durante la sustentación: seleccionar cada bloque o cada línea y
--     presionar F5. NO ejecutar el archivo completo: las pruebas en
--     vivo fallan a propósito.
--   - Para empezar de cero: descomentar el bloque REINICIAR LA BASE,
--     ejecutarlo y volver a ejecutar la preparación.
--
-- Bloques para demostrar (seleccionar bloque + F5):
--   1. JOINS (consultas de negocio 1 a 8)
--   2. PROCEDIMIENTOS ALMACENADOS + pruebas en vivo (un procedimiento fallando)
--   3. DISPARADORES + pruebas en vivo (BEFORE rechazando y AFTER en la bitácora)
--   4. TRANSACCIONES Y NIVELES DE AISLAMIENTO (COMMIT, ROLLBACK, SAVEPOINT)
--      La parte A cambia los datos (paga los cobros 2 y 5): ejecutarla una
--      sola vez, al final.

-- #####################################################################
-- PREPARACIÓN PREVIA (EJECUTAR ANTES DE LA SUSTENTACIÓN)
-- #####################################################################
-- [OPCIONAL] Reiniciar BD desde cero (descomentar solo si necesitas limpiar)

-- -- =====================================================================
-- -- REINICIAR LA BASE
-- -- Borra todo lo que crea el proyecto, en orden inverso al de creación:
-- -- disparadores, funciones, procedimientos, la bitácora y las 28 tablas.
-- -- Solo para volver a empezar desde cero en un entorno de pruebas.
-- -- Se puede ejecutar también sobre una base vacía (IF EXISTS).
-- -- =====================================================================
--
-- -- 011 - Disparadores: primero el disparador y después su función
-- DROP TRIGGER IF EXISTS trg_bitacora_pago ON pago;
-- DROP TRIGGER IF EXISTS trg_proteger_pago ON pago;
-- DROP TRIGGER IF EXISTS trg_validar_edad ON inscripcion;
-- DROP TRIGGER IF EXISTS trg_validar_cupo ON inscripcion;
-- DROP FUNCTION IF EXISTS fn_registrar_bitacora_pago();
-- DROP FUNCTION IF EXISTS fn_proteger_pago();
-- DROP FUNCTION IF EXISTS fn_validar_edad();
-- DROP FUNCTION IF EXISTS fn_validar_cupo();
-- DROP TABLE IF EXISTS bitacora_pago;
--
-- -- 010 - Procedimientos: se borran con los tipos de sus parámetros
-- DROP PROCEDURE IF EXISTS cancelar_inscripcion(INTEGER, DATE);
-- DROP PROCEDURE IF EXISTS registrar_pago(INTEGER, DATE, VARCHAR);
-- DROP PROCEDURE IF EXISTS registrar_inscripcion(INTEGER, INTEGER, INTEGER, DATE, NUMERIC);
--
-- -- 007
-- DROP TABLE IF EXISTS convocatoria;
-- DROP TABLE IF EXISTS partido;
-- DROP TABLE IF EXISTS torneo;
-- -- 006
-- DROP TABLE IF EXISTS evaluacion_fisica;
-- DROP TABLE IF EXISTS lesion;
-- DROP TABLE IF EXISTS certificado_medico;
-- -- 005
-- DROP TABLE IF EXISTS asistencia;
-- DROP TABLE IF EXISTS entrenamiento;
-- -- 004
-- DROP TABLE IF EXISTS pago;
-- DROP TABLE IF EXISTS beca_inscripcion;
-- DROP TABLE IF EXISTS beca;
-- DROP TABLE IF EXISTS inscripcion;
-- -- 003
-- DROP TABLE IF EXISTS horario_grupo;
-- DROP TABLE IF EXISTS grupo;
-- DROP TABLE IF EXISTS escenario;
-- -- 002
-- DROP TABLE IF EXISTS estudiante_acudiente;
-- DROP TABLE IF EXISTS estudiante;
-- DROP TABLE IF EXISTS acudiente;
-- DROP TABLE IF EXISTS entrenador;
-- DROP TABLE IF EXISTS persona;
-- -- 001
-- DROP TABLE IF EXISTS equipo_rival;
-- DROP TABLE IF EXISTS eps;
-- DROP TABLE IF EXISTS tipo_lesion;
-- DROP TABLE IF EXISTS sede;
-- DROP TABLE IF EXISTS tipo_escenario;
-- DROP TABLE IF EXISTS parentesco;
-- DROP TABLE IF EXISTS categoria;
-- DROP TABLE IF EXISTS deporte;

-- PREPARACIÓN - MIGRACIÓN 001: CATÁLOGOS

-- =====================================================================
-- 001 - CATALOGOS
-- Listas de opciones que usan las demás tablas (desplegables).
-- Se crean primero porque otras tablas las referencian.
-- =====================================================================

CREATE TABLE deporte (
    id_deporte SMALLINT    NOT NULL,
    nombre     VARCHAR(50) NOT NULL,
    CONSTRAINT pk_deporte PRIMARY KEY (id_deporte),
    CONSTRAINT uq_deporte_nombre UNIQUE (nombre)
);

CREATE TABLE categoria (
    id_categoria SMALLINT    NOT NULL,
    nombre       VARCHAR(50) NOT NULL,
    edad_minima  SMALLINT    NOT NULL,
    edad_maxima  SMALLINT    NOT NULL,
    CONSTRAINT pk_categoria PRIMARY KEY (id_categoria),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre),
    -- RN-07: edades entre 6 y 20, mínima <= máxima
    CONSTRAINT ck_categoria_edades CHECK (
        edad_minima BETWEEN 6 AND 20
        AND edad_maxima BETWEEN 6 AND 20
        AND edad_minima <= edad_maxima)
);

-- Parentesco del acudiente con el estudiante (antes texto libre)
CREATE TABLE parentesco (
    id_parentesco SMALLINT    NOT NULL,
    nombre        VARCHAR(30) NOT NULL,
    activo        BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_parentesco PRIMARY KEY (id_parentesco),
    CONSTRAINT uq_parentesco_nombre UNIQUE (nombre)
);

-- Tipo de escenario (antes texto libre en escenario.tipo_escenario)
CREATE TABLE tipo_escenario (
    id_tipo_escenario SMALLINT    NOT NULL,
    nombre            VARCHAR(40) NOT NULL,
    activo            BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_tipo_escenario PRIMARY KEY (id_tipo_escenario),
    CONSTRAINT uq_tipo_escenario_nombre UNIQUE (nombre)
);

-- Sedes del club (antes texto libre en escenario.ubicacion)
CREATE TABLE sede (
    id_sede   SMALLINT     NOT NULL,
    nombre    VARCHAR(50)  NOT NULL,
    direccion VARCHAR(150) NOT NULL,
    activo    BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_sede PRIMARY KEY (id_sede),
    CONSTRAINT uq_sede_nombre UNIQUE (nombre)
);

-- Tipo de lesión (antes texto libre; el detalle va en lesion.descripcion)
CREATE TABLE tipo_lesion (
    id_tipo_lesion SMALLINT    NOT NULL,
    nombre         VARCHAR(40) NOT NULL,
    activo         BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_tipo_lesion PRIMARY KEY (id_tipo_lesion),
    CONSTRAINT uq_tipo_lesion_nombre UNIQUE (nombre)
);

-- EPS del deportista (antes texto libre en persona.eps)
CREATE TABLE eps (
    id_eps SMALLINT    NOT NULL,
    nombre VARCHAR(60) NOT NULL,
    activo BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_eps PRIMARY KEY (id_eps),
    CONSTRAINT uq_eps_nombre UNIQUE (nombre)
);

-- Equipos rivales (antes texto libre en partido.rival)
CREATE TABLE equipo_rival (
    id_equipo_rival SMALLINT     NOT NULL,
    nombre          VARCHAR(100) NOT NULL,
    activo          BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_equipo_rival PRIMARY KEY (id_equipo_rival),
    CONSTRAINT uq_equipo_rival_nombre UNIQUE (nombre)
);

-- PREPARACIÓN - MIGRACIÓN 002: PERSONAS Y ROLES

-- =====================================================================
-- 002 - PERSONAS Y ROLES
-- PERSONA guarda los datos comunes; ENTRENADOR, ACUDIENTE y ESTUDIANTE
-- son sus roles (especialización). Una persona puede tener varios roles.
-- =====================================================================

CREATE TABLE persona (
    id_persona       INTEGER      NOT NULL,
    tipo_documento   VARCHAR(5)   NOT NULL,
    num_documento    VARCHAR(20)  NOT NULL,
    nombres          VARCHAR(100) NOT NULL,
    apellidos        VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE         NOT NULL,
    genero           CHAR(1)      NOT NULL,
    telefono         VARCHAR(20),              -- opcional: el contacto de un menor es su acudiente
    correo           VARCHAR(100),
    direccion        VARCHAR(150) NOT NULL,
    fecha_registro   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_persona PRIMARY KEY (id_persona),
    -- RN-01: una persona no se registra dos veces
    CONSTRAINT uq_persona_documento UNIQUE (tipo_documento, num_documento),
    CONSTRAINT ck_persona_tipo_documento CHECK (tipo_documento IN ('RC', 'TI', 'CC', 'CE', 'PP')),
    CONSTRAINT ck_persona_genero CHECK (genero IN ('M', 'F', 'O'))
);

CREATE TABLE entrenador (
    id_entrenador       INTEGER       NOT NULL,
    nivel_certificacion SMALLINT      NOT NULL,
    salario             NUMERIC(12,2) NOT NULL,
    fecha_ingreso       DATE          NOT NULL,
    activo              BOOLEAN       NOT NULL DEFAULT TRUE,   -- RN-03: no se borra, se desactiva
    CONSTRAINT pk_entrenador PRIMARY KEY (id_entrenador),
    -- El rol no existe sin la persona
    CONSTRAINT fk_entrenador_persona FOREIGN KEY (id_entrenador)
        REFERENCES persona (id_persona) ON DELETE CASCADE,
    CONSTRAINT ck_entrenador_nivel CHECK (nivel_certificacion BETWEEN 1 AND 3),
    CONSTRAINT ck_entrenador_salario CHECK (salario > 0)
);

CREATE TABLE acudiente (
    id_acudiente     INTEGER     NOT NULL,
    telefono_alterno VARCHAR(20),              -- segundo contacto de emergencia
    CONSTRAINT pk_acudiente PRIMARY KEY (id_acudiente),
    CONSTRAINT fk_acudiente_persona FOREIGN KEY (id_acudiente)
        REFERENCES persona (id_persona) ON DELETE CASCADE
);

CREATE TABLE estudiante (
    id_estudiante INTEGER  NOT NULL,
    id_eps        SMALLINT,                    -- opcional
    activo        BOOLEAN  NOT NULL DEFAULT TRUE,   -- RN-03
    CONSTRAINT pk_estudiante PRIMARY KEY (id_estudiante),
    CONSTRAINT fk_estudiante_persona FOREIGN KEY (id_estudiante)
        REFERENCES persona (id_persona) ON DELETE CASCADE,
    CONSTRAINT fk_estudiante_eps FOREIGN KEY (id_eps)
        REFERENCES eps (id_eps) ON DELETE RESTRICT
);

-- Vínculo entre un deportista y su acudiente. El parentesco es de la relación,
-- no de la persona: alguien puede ser madre de un deportista y tía de otro.
-- Un deportista mayor de edad puede no tener vínculo.
CREATE TABLE estudiante_acudiente (
    id_estudiante INTEGER  NOT NULL,
    id_acudiente  INTEGER  NOT NULL,
    id_parentesco SMALLINT NOT NULL,
    CONSTRAINT pk_estudiante_acudiente PRIMARY KEY (id_estudiante, id_acudiente),
    -- RN-04: cada deportista tiene un solo acudiente principal
    CONSTRAINT uq_estudiante_acudiente UNIQUE (id_estudiante),
    -- Si se borra el deportista o el acudiente, el vínculo deja de existir
    CONSTRAINT fk_ea_estudiante FOREIGN KEY (id_estudiante)
        REFERENCES estudiante (id_estudiante) ON DELETE CASCADE,
    CONSTRAINT fk_ea_acudiente FOREIGN KEY (id_acudiente)
        REFERENCES acudiente (id_acudiente) ON DELETE CASCADE,
    CONSTRAINT fk_ea_parentesco FOREIGN KEY (id_parentesco)
        REFERENCES parentesco (id_parentesco) ON DELETE RESTRICT,
    -- RN-02: nadie es su propio acudiente
    CONSTRAINT ck_ea_distintos CHECK (id_estudiante <> id_acudiente)
);

-- PREPARACIÓN - MIGRACIÓN 003: OFERTA DEPORTIVA

-- =====================================================================
-- 003 - OFERTA DEPORTIVA
-- Escenarios, grupos de entrenamiento y su horario semanal.
-- =====================================================================

CREATE TABLE escenario (
    id_escenario      INTEGER      NOT NULL,
    id_tipo_escenario SMALLINT     NOT NULL,
    id_sede           SMALLINT     NOT NULL,
    nombre            VARCHAR(100) NOT NULL,
    activo            BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_escenario PRIMARY KEY (id_escenario),
    CONSTRAINT uq_escenario_nombre UNIQUE (nombre),
    CONSTRAINT fk_escenario_tipo FOREIGN KEY (id_tipo_escenario)
        REFERENCES tipo_escenario (id_tipo_escenario) ON DELETE RESTRICT,
    CONSTRAINT fk_escenario_sede FOREIGN KEY (id_sede)
        REFERENCES sede (id_sede) ON DELETE RESTRICT
);

CREATE TABLE grupo (
    id_grupo      INTEGER  NOT NULL,
    id_deporte    SMALLINT NOT NULL,
    id_categoria  SMALLINT NOT NULL,
    id_entrenador INTEGER  NOT NULL,
    seccion       CHAR(1)  NOT NULL,           -- A, B...; el nombre completo se arma en la consulta
    cupo_maximo   SMALLINT NOT NULL,
    activo        BOOLEAN  NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_grupo PRIMARY KEY (id_grupo),
    CONSTRAINT fk_grupo_deporte FOREIGN KEY (id_deporte)
        REFERENCES deporte (id_deporte) ON DELETE RESTRICT,
    CONSTRAINT fk_grupo_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria (id_categoria) ON DELETE RESTRICT,
    -- RN-06: un entrenador principal por grupo; RN-03: no se borra un entrenador con grupos a cargo
    CONSTRAINT fk_grupo_entrenador FOREIGN KEY (id_entrenador)
        REFERENCES entrenador (id_entrenador) ON DELETE RESTRICT,
    -- RN-05: no se repite la sección en la misma combinación deporte-categoría
    CONSTRAINT uq_grupo_seccion UNIQUE (id_deporte, id_categoria, seccion),
    CONSTRAINT ck_grupo_seccion CHECK (seccion BETWEEN 'A' AND 'Z'),
    CONSTRAINT ck_grupo_cupo CHECK (cupo_maximo > 0)
);

CREATE TABLE horario_grupo (
    id_horario        INTEGER  NOT NULL,
    id_grupo          INTEGER  NOT NULL,
    id_escenario      INTEGER  NOT NULL,
    dia_semana        SMALLINT NOT NULL,
    hora_inicio       TIME     NOT NULL,
    hora_finalizacion TIME     NOT NULL,
    CONSTRAINT pk_horario_grupo PRIMARY KEY (id_horario),
    -- El horario no tiene sentido sin su grupo
    CONSTRAINT fk_horario_grupo FOREIGN KEY (id_grupo)
        REFERENCES grupo (id_grupo) ON DELETE CASCADE,
    CONSTRAINT fk_horario_escenario FOREIGN KEY (id_escenario)
        REFERENCES escenario (id_escenario) ON DELETE RESTRICT,
    CONSTRAINT uq_horario_grupo_dia UNIQUE (id_grupo, dia_semana, hora_inicio),
    -- Dos grupos no empiezan a la misma hora en el mismo escenario
    CONSTRAINT uq_horario_escenario UNIQUE (id_escenario, dia_semana, hora_inicio),
    -- RN-15: 1 = lunes ... 7 = domingo
    CONSTRAINT ck_horario_dia CHECK (dia_semana BETWEEN 1 AND 7),
    -- RN-14
    CONSTRAINT ck_horario_horas CHECK (hora_finalizacion > hora_inicio)
);

-- PREPARACIÓN - MIGRACIÓN 004: INSCRIPCIONES, BECAS Y PAGOS

-- =====================================================================
-- 004 - INSCRIPCIONES, BECAS Y PAGOS
-- =====================================================================

CREATE TABLE inscripcion (
    id_inscripcion      INTEGER       NOT NULL,
    id_estudiante       INTEGER       NOT NULL,
    id_grupo            INTEGER       NOT NULL,
    fecha_inscripcion   DATE          NOT NULL,
    fecha_finalizacion  DATE,
    mensualidad_pactada NUMERIC(12,2) NOT NULL,
    estado              VARCHAR(15)   NOT NULL DEFAULT 'ACTIVA',
    CONSTRAINT pk_inscripcion PRIMARY KEY (id_inscripcion),
    CONSTRAINT fk_inscripcion_estudiante FOREIGN KEY (id_estudiante)
        REFERENCES estudiante (id_estudiante) ON DELETE RESTRICT,
    CONSTRAINT fk_inscripcion_grupo FOREIGN KEY (id_grupo)
        REFERENCES grupo (id_grupo) ON DELETE RESTRICT,
    CONSTRAINT ck_inscripcion_mensualidad CHECK (mensualidad_pactada > 0),
    CONSTRAINT ck_inscripcion_estado CHECK (estado IN ('ACTIVA', 'FINALIZADA', 'CANCELADA')),
    -- RN-08: fin no anterior al inicio; obligatoria si no está ACTIVA
    CONSTRAINT ck_inscripcion_fechas CHECK (
        (fecha_finalizacion IS NULL OR fecha_finalizacion >= fecha_inscripcion)
        AND (estado = 'ACTIVA' OR fecha_finalizacion IS NOT NULL))
);

CREATE TABLE beca (
    id_beca              INTEGER      NOT NULL,
    nombre               VARCHAR(80)  NOT NULL,
    tipo_beca            VARCHAR(15)  NOT NULL,
    porcentaje_descuento NUMERIC(5,2) NOT NULL,
    descripcion          VARCHAR(200),
    activa               BOOLEAN      NOT NULL DEFAULT TRUE,   -- RN-30: no se borra, se desactiva
    CONSTRAINT pk_beca PRIMARY KEY (id_beca),
    CONSTRAINT uq_beca_nombre UNIQUE (nombre),
    CONSTRAINT ck_beca_tipo CHECK (tipo_beca IN ('DEPORTIVA', 'SOCIOECONOMICA', 'HERMANOS', 'OTRA')),
    -- RN-27: mayor que 0 y no superior a 90
    CONSTRAINT ck_beca_porcentaje CHECK (porcentaje_descuento > 0 AND porcentaje_descuento <= 90)
);

-- Resuelve la relación muchos a muchos BECA - INSCRIPCION
CREATE TABLE beca_inscripcion (
    id_beca_inscripcion INTEGER      NOT NULL,
    id_inscripcion      INTEGER      NOT NULL,
    id_beca             INTEGER      NOT NULL,
    fecha_inicio        DATE         NOT NULL,
    fecha_fin           DATE,
    estado              VARCHAR(15)  NOT NULL DEFAULT 'VIGENTE',
    observaciones       VARCHAR(200),
    CONSTRAINT pk_beca_inscripcion PRIMARY KEY (id_beca_inscripcion),
    -- Si un pago ya usó esta beca, fk_pago_beca_inscripcion (RESTRICT) impide el borrado
    CONSTRAINT fk_beca_insc_inscripcion FOREIGN KEY (id_inscripcion)
        REFERENCES inscripcion (id_inscripcion) ON DELETE CASCADE,
    -- RN-30: no se borra una beca que ya se otorgó
    CONSTRAINT fk_beca_insc_beca FOREIGN KEY (id_beca)
        REFERENCES beca (id_beca) ON DELETE RESTRICT,
    CONSTRAINT ck_beca_insc_estado CHECK (estado IN ('VIGENTE', 'FINALIZADA', 'REVOCADA')),
    -- RN-28
    CONSTRAINT ck_beca_insc_fechas CHECK (
        (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
        AND (estado = 'VIGENTE' OR fecha_fin IS NOT NULL))
);

CREATE TABLE pago (
    id_pago             INTEGER       NOT NULL,
    id_inscripcion      INTEGER       NOT NULL,
    id_beca_inscripcion INTEGER,
    periodo_anio        SMALLINT      NOT NULL,
    periodo_mes         SMALLINT      NOT NULL,
    valor               NUMERIC(12,2) NOT NULL,
    valor_descuento     NUMERIC(12,2) NOT NULL DEFAULT 0,
    fecha_vencimiento   DATE          NOT NULL,
    fecha_pago          DATE,
    metodo_pago         VARCHAR(15),
    estado              VARCHAR(15)   NOT NULL DEFAULT 'PENDIENTE',
    CONSTRAINT pk_pago PRIMARY KEY (id_pago),
    -- RN-13: el historial financiero no se borra en cadena
    CONSTRAINT fk_pago_inscripcion FOREIGN KEY (id_inscripcion)
        REFERENCES inscripcion (id_inscripcion) ON DELETE RESTRICT,
    CONSTRAINT fk_pago_beca_inscripcion FOREIGN KEY (id_beca_inscripcion)
        REFERENCES beca_inscripcion (id_beca_inscripcion) ON DELETE RESTRICT,
    -- RN-09: no se cobra dos veces el mismo período
    CONSTRAINT uq_pago_periodo UNIQUE (id_inscripcion, periodo_anio, periodo_mes),
    CONSTRAINT ck_pago_anio CHECK (periodo_anio BETWEEN 2020 AND 2100),
    CONSTRAINT ck_pago_mes CHECK (periodo_mes BETWEEN 1 AND 12),
    -- RN-10
    CONSTRAINT ck_pago_valor CHECK (valor > 0),
    CONSTRAINT ck_pago_descuento CHECK (valor_descuento >= 0),
    CONSTRAINT ck_pago_metodo CHECK (metodo_pago IN ('EFECTIVO', 'TRANSFERENCIA', 'TARJETA')),
    -- El estado VENCIDO ya no se guarda: un pago PENDIENTE con fecha_vencimiento
    -- anterior a CURRENT_DATE está vencido (se calcula en la consulta)
    CONSTRAINT ck_pago_estado CHECK (estado IN ('PENDIENTE', 'PAGADO', 'ANULADO')),
    -- RN-29: con descuento hay beca aplicada
    CONSTRAINT ck_pago_beca CHECK (valor_descuento = 0 OR id_beca_inscripcion IS NOT NULL),
    -- RN-11: PAGADO exige fecha y método; PENDIENTE no los tiene; ANULADO conserva lo que tenía
    CONSTRAINT ck_pago_estado_datos CHECK (
        (estado = 'PAGADO' AND fecha_pago IS NOT NULL AND metodo_pago IS NOT NULL)
        OR (estado = 'PENDIENTE' AND fecha_pago IS NULL AND metodo_pago IS NULL)
        OR estado = 'ANULADO')
);

-- PREPARACIÓN - MIGRACIÓN 005: ENTRENAMIENTOS Y ASISTENCIA

-- =====================================================================
-- 005 - ENTRENAMIENTOS Y ASISTENCIA
-- =====================================================================

CREATE TABLE entrenamiento (
    id_entrenamiento  INTEGER      NOT NULL,
    id_grupo          INTEGER      NOT NULL,
    id_entrenador     INTEGER      NOT NULL,   -- puede ser un reemplazo del principal
    id_escenario      INTEGER      NOT NULL,
    fecha             DATE         NOT NULL,
    hora_inicio       TIME         NOT NULL,
    hora_finalizacion TIME         NOT NULL,
    estado            VARCHAR(15)  NOT NULL DEFAULT 'PROGRAMADO',
    observaciones     VARCHAR(200),
    CONSTRAINT pk_entrenamiento PRIMARY KEY (id_entrenamiento),
    CONSTRAINT fk_entren_grupo FOREIGN KEY (id_grupo)
        REFERENCES grupo (id_grupo) ON DELETE RESTRICT,
    CONSTRAINT fk_entren_entrenador FOREIGN KEY (id_entrenador)
        REFERENCES entrenador (id_entrenador) ON DELETE RESTRICT,
    CONSTRAINT fk_entren_escenario FOREIGN KEY (id_escenario)
        REFERENCES escenario (id_escenario) ON DELETE RESTRICT,
    -- Un grupo no tiene dos sesiones a la misma hora
    CONSTRAINT uq_entren_grupo_fecha UNIQUE (id_grupo, fecha, hora_inicio),
    CONSTRAINT ck_entren_horas CHECK (hora_finalizacion > hora_inicio),   -- RN-14
    CONSTRAINT ck_entren_estado CHECK (estado IN ('PROGRAMADO', 'REALIZADO', 'CANCELADO'))
);

CREATE TABLE asistencia (
    id_asistencia     INTEGER     NOT NULL,
    id_inscripcion    INTEGER     NOT NULL,
    id_entrenamiento  INTEGER     NOT NULL,
    estado_asistencia VARCHAR(15) NOT NULL,
    fecha_registro    TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_asistencia PRIMARY KEY (id_asistencia),
    -- La asistencia no tiene valor sin su inscripción ni su sesión
    CONSTRAINT fk_asist_inscripcion FOREIGN KEY (id_inscripcion)
        REFERENCES inscripcion (id_inscripcion) ON DELETE CASCADE,
    CONSTRAINT fk_asist_entrenamiento FOREIGN KEY (id_entrenamiento)
        REFERENCES entrenamiento (id_entrenamiento) ON DELETE CASCADE,
    -- RN-16
    CONSTRAINT uq_asistencia UNIQUE (id_inscripcion, id_entrenamiento),
    CONSTRAINT ck_asist_estado CHECK (estado_asistencia IN ('ASISTIO', 'FALTO', 'JUSTIFICADO'))
);

-- PREPARACIÓN - MIGRACIÓN 006: SALUD Y SEGUIMIENTO DEPORTIVO

-- =====================================================================
-- 006 - SALUD Y SEGUIMIENTO DEPORTIVO
-- Datos que dependen del deportista: si el estudiante se borra
-- (solo posible si no tiene inscripciones), se borran con él.
-- =====================================================================

CREATE TABLE certificado_medico (
    id_certificado    INTEGER      NOT NULL,
    id_estudiante     INTEGER      NOT NULL,
    fecha_expedicion  DATE         NOT NULL,
    fecha_vencimiento DATE         NOT NULL,
    concepto          VARCHAR(25)  NOT NULL,
    restricciones     VARCHAR(200),
    anulado           BOOLEAN      NOT NULL DEFAULT FALSE,
    -- La vigencia no se guarda: un certificado no anulado está vigente
    -- mientras fecha_vencimiento >= CURRENT_DATE (se calcula en la consulta)
    CONSTRAINT pk_certificado PRIMARY KEY (id_certificado),
    CONSTRAINT fk_cert_estudiante FOREIGN KEY (id_estudiante)
        REFERENCES estudiante (id_estudiante) ON DELETE CASCADE,
    -- El mismo certificado no se carga dos veces
    CONSTRAINT uq_cert_estudiante_fecha UNIQUE (id_estudiante, fecha_expedicion),
    CONSTRAINT ck_cert_concepto CHECK (concepto IN ('APTO', 'APTO_CON_RESTRICCIONES', 'NO_APTO')),
    -- RN-19
    CONSTRAINT ck_cert_fechas CHECK (fecha_vencimiento > fecha_expedicion),
    CONSTRAINT ck_cert_restricciones CHECK (
        concepto IN ('APTO', 'NO_APTO') OR restricciones IS NOT NULL)
);

CREATE TABLE lesion (
    id_lesion        INTEGER      NOT NULL,
    id_estudiante    INTEGER      NOT NULL,
    id_entrenamiento INTEGER,
    id_tipo_lesion   SMALLINT     NOT NULL,
    fecha_lesion     DATE         NOT NULL,
    gravedad         VARCHAR(15)  NOT NULL,
    descripcion      VARCHAR(250),             -- detalle: zona del cuerpo y tratamiento
    fecha_alta       DATE,                     -- NULL = en tratamiento; con fecha = recuperado
    CONSTRAINT pk_lesion PRIMARY KEY (id_lesion),
    CONSTRAINT fk_lesion_estudiante FOREIGN KEY (id_estudiante)
        REFERENCES estudiante (id_estudiante) ON DELETE CASCADE,
    -- Si se borra la sesión, la lesión sigue existiendo sin el vínculo
    CONSTRAINT fk_lesion_entrenamiento FOREIGN KEY (id_entrenamiento)
        REFERENCES entrenamiento (id_entrenamiento) ON DELETE SET NULL,
    CONSTRAINT fk_lesion_tipo FOREIGN KEY (id_tipo_lesion)
        REFERENCES tipo_lesion (id_tipo_lesion) ON DELETE RESTRICT,
    CONSTRAINT ck_lesion_gravedad CHECK (gravedad IN ('LEVE', 'MODERADA', 'GRAVE')),
    -- RN-20: el alta no es anterior a la lesión
    CONSTRAINT ck_lesion_alta CHECK (fecha_alta IS NULL OR fecha_alta >= fecha_lesion)
);

CREATE TABLE evaluacion_fisica (
    id_evaluacion     INTEGER      NOT NULL,
    id_estudiante     INTEGER      NOT NULL,
    id_entrenador     INTEGER      NOT NULL,
    fecha_evaluacion  DATE         NOT NULL,
    peso_kg           NUMERIC(5,2) NOT NULL,
    estatura_cm       SMALLINT     NOT NULL,
    frecuencia_reposo SMALLINT,
    observaciones     VARCHAR(250),
    CONSTRAINT pk_evaluacion PRIMARY KEY (id_evaluacion),
    CONSTRAINT fk_eval_estudiante FOREIGN KEY (id_estudiante)
        REFERENCES estudiante (id_estudiante) ON DELETE CASCADE,
    CONSTRAINT fk_eval_entrenador FOREIGN KEY (id_entrenador)
        REFERENCES entrenador (id_entrenador) ON DELETE RESTRICT,
    -- RN-21: una evaluación por deportista y fecha, con rangos válidos
    CONSTRAINT uq_eval_estudiante_fecha UNIQUE (id_estudiante, fecha_evaluacion),
    CONSTRAINT ck_eval_peso CHECK (peso_kg BETWEEN 10 AND 200),
    CONSTRAINT ck_eval_estatura CHECK (estatura_cm BETWEEN 80 AND 230),
    CONSTRAINT ck_eval_frecuencia CHECK (frecuencia_reposo BETWEEN 30 AND 220)
);

-- PREPARACIÓN - MIGRACIÓN 007: TORNEOS Y CONVOCATORIAS

-- =====================================================================
-- 007 - TORNEOS, PARTIDOS Y CONVOCATORIAS
-- =====================================================================

CREATE TABLE torneo (
    id_torneo    INTEGER      NOT NULL,
    id_deporte   SMALLINT     NOT NULL,
    id_categoria SMALLINT     NOT NULL,
    nombre       VARCHAR(100) NOT NULL,
    tipo_torneo  VARCHAR(15)  NOT NULL,
    lugar        VARCHAR(150),             -- lugar externo donde se juega, si no es en el club
    fecha_inicio DATE         NOT NULL,
    fecha_fin    DATE         NOT NULL,
    estado       VARCHAR(15)  NOT NULL DEFAULT 'PROGRAMADO',
    CONSTRAINT pk_torneo PRIMARY KEY (id_torneo),
    CONSTRAINT fk_torneo_deporte FOREIGN KEY (id_deporte)
        REFERENCES deporte (id_deporte) ON DELETE RESTRICT,
    CONSTRAINT fk_torneo_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria (id_categoria) ON DELETE RESTRICT,
    -- RN-22
    CONSTRAINT uq_torneo_nombre_inicio UNIQUE (nombre, fecha_inicio),
    CONSTRAINT ck_torneo_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT ck_torneo_tipo CHECK (tipo_torneo IN ('INTERNO', 'EXTERNO', 'AMISTOSO')),
    CONSTRAINT ck_torneo_estado CHECK (estado IN ('PROGRAMADO', 'EN_CURSO', 'FINALIZADO', 'CANCELADO'))
);

CREATE TABLE partido (
    id_partido        INTEGER     NOT NULL,
    id_torneo         INTEGER     NOT NULL,
    id_grupo          INTEGER     NOT NULL,
    id_equipo_rival   SMALLINT    NOT NULL,
    id_escenario      INTEGER,                 -- RN-23: con escenario = local; NULL = visitante
    fecha             DATE        NOT NULL,
    hora_inicio       TIME        NOT NULL,
    hora_finalizacion TIME        NOT NULL,
    puntos_favor      SMALLINT,
    puntos_contra     SMALLINT,
    estado            VARCHAR(15) NOT NULL DEFAULT 'PROGRAMADO',
    CONSTRAINT pk_partido PRIMARY KEY (id_partido),
    -- El partido es parte del torneo
    CONSTRAINT fk_partido_torneo FOREIGN KEY (id_torneo)
        REFERENCES torneo (id_torneo) ON DELETE CASCADE,
    CONSTRAINT fk_partido_grupo FOREIGN KEY (id_grupo)
        REFERENCES grupo (id_grupo) ON DELETE RESTRICT,
    CONSTRAINT fk_partido_rival FOREIGN KEY (id_equipo_rival)
        REFERENCES equipo_rival (id_equipo_rival) ON DELETE RESTRICT,
    CONSTRAINT fk_partido_escenario FOREIGN KEY (id_escenario)
        REFERENCES escenario (id_escenario) ON DELETE RESTRICT,
    -- El mismo partido no se registra dos veces
    CONSTRAINT uq_partido_grupo_fecha UNIQUE (id_grupo, fecha, hora_inicio),
    CONSTRAINT ck_partido_estado CHECK (estado IN ('PROGRAMADO', 'JUGADO', 'APLAZADO', 'CANCELADO')),
    CONSTRAINT ck_partido_puntos CHECK (puntos_favor >= 0 AND puntos_contra >= 0),
    CONSTRAINT ck_partido_horas CHECK (hora_finalizacion > hora_inicio),
    -- RN-24: JUGADO exige marcador; en otro estado el marcador es nulo
    CONSTRAINT ck_partido_marcador CHECK (
        (estado = 'JUGADO' AND puntos_favor IS NOT NULL AND puntos_contra IS NOT NULL)
        OR (estado IN ('PROGRAMADO', 'APLAZADO', 'CANCELADO')
            AND puntos_favor IS NULL AND puntos_contra IS NULL))
);

-- Resuelve la relación muchos a muchos PARTIDO - INSCRIPCION
CREATE TABLE convocatoria (
    id_convocatoria INTEGER      NOT NULL,
    id_partido      INTEGER      NOT NULL,
    id_inscripcion  INTEGER      NOT NULL,
    es_titular      BOOLEAN      NOT NULL DEFAULT FALSE,
    minutos_jugados SMALLINT,
    observaciones   VARCHAR(200),
    CONSTRAINT pk_convocatoria PRIMARY KEY (id_convocatoria),
    -- La convocatoria no tiene sentido sin su partido ni su inscripción
    CONSTRAINT fk_convoc_partido FOREIGN KEY (id_partido)
        REFERENCES partido (id_partido) ON DELETE CASCADE,
    CONSTRAINT fk_convoc_inscripcion FOREIGN KEY (id_inscripcion)
        REFERENCES inscripcion (id_inscripcion) ON DELETE CASCADE,
    -- RN-25
    CONSTRAINT uq_convocatoria UNIQUE (id_partido, id_inscripcion),
    -- RN-26
    CONSTRAINT ck_convoc_minutos CHECK (minutos_jugados BETWEEN 0 AND 120)
);

-- PREPARACIÓN - DATOS SEMILLA (ejecutar después de 001-007)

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

-- #####################################################################
-- FIN DE LA PREPARACIÓN
-- #####################################################################

-- #####################################################################
-- >>> DEMO 1: JOINS (CONSULTAS DE NEGOCIO 1 A 8) <<<
-- #####################################################################

-- CLUB DEPORTIVO 300% - Banco de consultas de negocio (Entrega 2)
-- Ejecutar después de las migraciones y los datos semilla.

-- 1. ¿Qué deportistas tienen inscripciones activas y a qué deporte,
-- categoría y sección pertenecen?
SELECT i.id_inscripcion, p.nombres, p.apellidos, d.nombre AS deporte,
       c.nombre AS categoria, g.seccion
FROM inscripcion i
JOIN estudiante e ON e.id_estudiante = i.id_estudiante
JOIN persona p ON p.id_persona = e.id_estudiante
JOIN grupo g ON g.id_grupo = i.id_grupo
JOIN deporte d ON d.id_deporte = g.id_deporte
JOIN categoria c ON c.id_categoria = g.id_categoria
WHERE i.estado = 'ACTIVA'
ORDER BY d.nombre, c.nombre, g.seccion, p.apellidos, i.id_inscripcion;

-- 2. ¿Cuándo y dónde entrena cada grupo activo y quién es su entrenador principal?
SELECT g.id_grupo, d.nombre AS deporte, c.nombre AS categoria, g.seccion,
       p.nombres || ' ' || p.apellidos AS entrenador,
       h.dia_semana, h.hora_inicio, h.hora_finalizacion,
       es.nombre AS escenario, s.nombre AS sede
FROM grupo g
JOIN deporte d ON d.id_deporte = g.id_deporte
JOIN categoria c ON c.id_categoria = g.id_categoria
JOIN entrenador en ON en.id_entrenador = g.id_entrenador
JOIN persona p ON p.id_persona = en.id_entrenador
JOIN horario_grupo h ON h.id_grupo = g.id_grupo
JOIN escenario es ON es.id_escenario = h.id_escenario
JOIN sede s ON s.id_sede = es.id_sede
WHERE g.activo = TRUE
ORDER BY g.id_grupo, h.dia_semana, h.hora_inicio;

-- 3. ¿Qué estudiantes activos no tienen ningún certificado médico vigente?
-- Las condiciones de vigencia van en ON para conservar los que no tienen.
SELECT e.id_estudiante, p.nombres, p.apellidos
FROM estudiante e
JOIN persona p ON p.id_persona = e.id_estudiante
LEFT JOIN certificado_medico cm ON cm.id_estudiante = e.id_estudiante
    AND cm.anulado = FALSE
    AND cm.fecha_expedicion <= CURRENT_DATE
    AND cm.fecha_vencimiento >= CURRENT_DATE
WHERE e.activo = TRUE AND cm.id_certificado IS NULL
ORDER BY e.id_estudiante;

-- 4. ¿Qué grupos activos tienen al menos dos deportistas inscritos y cuántos
-- son? El umbral de dos permite comprobar HAVING con los datos semilla.
SELECT g.id_grupo, d.nombre AS deporte, c.nombre AS categoria, g.seccion,
       COUNT(DISTINCT i.id_estudiante) AS deportistas, g.cupo_maximo
FROM grupo g
JOIN deporte d ON d.id_deporte = g.id_deporte
JOIN categoria c ON c.id_categoria = g.id_categoria
JOIN inscripcion i ON i.id_grupo = g.id_grupo AND i.estado = 'ACTIVA'
WHERE g.activo = TRUE
GROUP BY g.id_grupo, d.nombre, c.nombre, g.seccion, g.cupo_maximo
HAVING COUNT(DISTINCT i.id_estudiante) >= 2
ORDER BY deportistas DESC, g.id_grupo;

-- 5. ¿Qué deportistas tienen al menos un cobro pendiente y vencido?
-- EXISTS evita repetir al deportista cuando debe varios períodos.
SELECT e.id_estudiante, p.nombres, p.apellidos
FROM estudiante e
JOIN persona p ON p.id_persona = e.id_estudiante
WHERE EXISTS (
    SELECT 1
    FROM inscripcion i
    JOIN pago pa ON pa.id_inscripcion = i.id_inscripcion
    WHERE i.id_estudiante = e.id_estudiante
      AND pa.estado = 'PENDIENTE'
      AND pa.fecha_vencimiento < CURRENT_DATE
)
ORDER BY e.id_estudiante;

-- 6. ¿Cuánto dinero se ha recaudado por mes real de pago?
-- valor ya es el importe neto, por lo que no se resta el descuento otra vez.
SELECT EXTRACT(YEAR FROM fecha_pago) AS anio,
       EXTRACT(MONTH FROM fecha_pago) AS mes,
       COUNT(*) AS pagos_recibidos, SUM(valor) AS total_recaudado,
       SUM(valor_descuento) AS descuentos_aplicados
FROM pago
WHERE estado = 'PAGADO'
GROUP BY EXTRACT(YEAR FROM fecha_pago), EXTRACT(MONTH FROM fecha_pago)
ORDER BY anio, mes;

-- 7. ¿Quiénes fueron convocados a cada partido y cuál fue su participación?
SELECT pa.id_partido, t.nombre AS torneo, r.nombre AS rival, pa.fecha,
       p.nombres, p.apellidos, co.es_titular, co.minutos_jugados,
       CASE WHEN pa.id_escenario IS NULL THEN 'VISITANTE' ELSE 'LOCAL' END AS condicion
FROM convocatoria co
JOIN partido pa ON pa.id_partido = co.id_partido
JOIN torneo t ON t.id_torneo = pa.id_torneo
JOIN equipo_rival r ON r.id_equipo_rival = pa.id_equipo_rival
JOIN inscripcion i ON i.id_inscripcion = co.id_inscripcion
JOIN estudiante e ON e.id_estudiante = i.id_estudiante
JOIN persona p ON p.id_persona = e.id_estudiante
ORDER BY pa.fecha, pa.id_partido, co.id_convocatoria;

-- 8. ¿Cuál es el resumen financiero de cada inscripción, incluyendo las
-- que no tienen pagos?
SELECT i.id_inscripcion, i.id_estudiante, i.estado AS estado_inscripcion,
       i.mensualidad_pactada,
       COUNT(pa.id_pago) AS cobros_registrados,
       COALESCE(SUM(CASE WHEN pa.estado = 'PAGADO' THEN pa.valor ELSE 0 END), 0) AS total_pagado,
       COALESCE(SUM(CASE WHEN pa.estado = 'PENDIENTE' THEN pa.valor ELSE 0 END), 0) AS total_pendiente,
       COALESCE(SUM(CASE WHEN pa.estado = 'PENDIENTE'
                        AND pa.fecha_vencimiento < CURRENT_DATE
                        THEN pa.valor ELSE 0 END), 0) AS total_vencido,
       COALESCE(SUM(CASE WHEN pa.estado = 'PAGADO' THEN pa.valor_descuento ELSE 0 END), 0) AS descuento_en_pagos
FROM inscripcion i
LEFT JOIN pago pa ON pa.id_inscripcion = i.id_inscripcion
GROUP BY i.id_inscripcion, i.id_estudiante, i.estado, i.mensualidad_pactada
ORDER BY i.id_inscripcion;

-- #####################################################################
-- >>> DEMO 2: PROCEDIMIENTOS ALMACENADOS <<<
-- #####################################################################

-- CLUB DEPORTIVO 300% - Complemento SQL
-- Ejecutar después de las migraciones y los datos semilla.

-- ================================================================
-- 010 - PROCEDIMIENTOS ALMACENADOS
-- ================================================================
-- Cada procedimiento comprueba primero que exista lo que recibe y que
-- esté en el estado correcto. Si algo falla, se detiene con
-- RAISE EXCEPTION y un mensaje que dice qué dato falló.
--
-- Los parámetros empiezan con p_ para que ninguno se llame como una
-- columna (así p_id_pago no se confunde con pago.id_pago).
--
-- No llevan COMMIT adentro: quien los llama decide si confirma o
-- deshace. Así se pueden usar dentro de una transacción
-- (BEGIN ... COMMIT o ROLLBACK), como en 012_transacciones.sql.
-- Un COMMIT dentro de un procedimiento llamado dentro de un BEGIN
-- da error.

-- ----------------------------------------------------------------
-- registrar_inscripcion: inscribe a un estudiante en un grupo.
-- La inscripción queda ACTIVA. Los disparadores de 011 revisan
-- además el cupo del grupo y la edad de la categoría.
-- ----------------------------------------------------------------
CREATE OR REPLACE PROCEDURE registrar_inscripcion(
    IN p_id_inscripcion INTEGER,
    IN p_id_estudiante  INTEGER,
    IN p_id_grupo       INTEGER,
    IN p_fecha          DATE,
    IN p_mensualidad    NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_activo BOOLEAN;
BEGIN
    -- El id de la inscripción no puede estar usado
    IF EXISTS (SELECT 1 FROM inscripcion WHERE id_inscripcion = p_id_inscripcion) THEN
        RAISE EXCEPTION 'Ya existe la inscripción %', p_id_inscripcion;
    END IF;

    -- El estudiante debe existir y estar activo
    SELECT activo INTO v_activo
    FROM estudiante
    WHERE id_estudiante = p_id_estudiante;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El estudiante % no existe', p_id_estudiante;
    END IF;
    IF v_activo = FALSE THEN
        RAISE EXCEPTION 'El estudiante % está inactivo', p_id_estudiante;
    END IF;

    -- El grupo debe existir y estar activo
    SELECT activo INTO v_activo
    FROM grupo
    WHERE id_grupo = p_id_grupo;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El grupo % no existe', p_id_grupo;
    END IF;
    IF v_activo = FALSE THEN
        RAISE EXCEPTION 'El grupo % está inactivo', p_id_grupo;
    END IF;

    INSERT INTO inscripcion (id_inscripcion, id_estudiante, id_grupo,
                             fecha_inscripcion, mensualidad_pactada, estado)
    VALUES (p_id_inscripcion, p_id_estudiante, p_id_grupo,
            p_fecha, p_mensualidad, 'ACTIVA');
END;
$$;

-- ----------------------------------------------------------------
-- registrar_pago: registra el pago de un cobro que ya existe.
-- Solo se paga un cobro PENDIENTE (RN-11: queda PAGADO con fecha y
-- método). El disparador AFTER de 011 deja el cambio en la bitácora.
-- ----------------------------------------------------------------
CREATE OR REPLACE PROCEDURE registrar_pago(
    IN p_id_pago     INTEGER,
    IN p_fecha_pago  DATE,
    IN p_metodo_pago VARCHAR
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_estado VARCHAR(15);
BEGIN
    -- El cobro debe existir
    SELECT estado INTO v_estado
    FROM pago
    WHERE id_pago = p_id_pago;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El cobro % no existe', p_id_pago;
    END IF;

    -- Solo se paga un cobro PENDIENTE
    IF v_estado <> 'PENDIENTE' THEN
        RAISE EXCEPTION 'El cobro % está %; solo se puede pagar un cobro PENDIENTE',
                        p_id_pago, v_estado;
    END IF;

    -- La fecha y el método son obligatorios
    IF p_fecha_pago IS NULL THEN
        RAISE EXCEPTION 'La fecha de pago es obligatoria';
    END IF;
    IF p_metodo_pago IS NULL
       OR p_metodo_pago NOT IN ('EFECTIVO', 'TRANSFERENCIA', 'TARJETA') THEN
        RAISE EXCEPTION 'Método de pago % no válido (EFECTIVO, TRANSFERENCIA o TARJETA)',
                        p_metodo_pago;
    END IF;

    UPDATE pago
    SET estado = 'PAGADO', fecha_pago = p_fecha_pago, metodo_pago = p_metodo_pago
    WHERE id_pago = p_id_pago;
END;
$$;

-- ----------------------------------------------------------------
-- cancelar_inscripcion: cancela una inscripción ACTIVA.
-- No se borra: queda CANCELADA con su fecha de finalización, para
-- conservar el historial (pagos, asistencias, convocatorias).
-- ----------------------------------------------------------------
CREATE OR REPLACE PROCEDURE cancelar_inscripcion(
    IN p_id_inscripcion     INTEGER,
    IN p_fecha_finalizacion DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_estado VARCHAR(15);
    v_fecha_inscripcion DATE;
BEGIN
    -- La inscripción debe existir
    SELECT estado, fecha_inscripcion INTO v_estado, v_fecha_inscripcion
    FROM inscripcion
    WHERE id_inscripcion = p_id_inscripcion;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La inscripción % no existe', p_id_inscripcion;
    END IF;

    -- Solo se cancela una inscripción ACTIVA
    IF v_estado <> 'ACTIVA' THEN
        RAISE EXCEPTION 'La inscripción % ya está %', p_id_inscripcion, v_estado;
    END IF;

    -- La fecha es obligatoria y no puede ser anterior a la inscripción (RN-08)
    IF p_fecha_finalizacion IS NULL THEN
        RAISE EXCEPTION 'La fecha de finalización es obligatoria';
    END IF;
    IF p_fecha_finalizacion < v_fecha_inscripcion THEN
        RAISE EXCEPTION 'La fecha de finalización % es anterior a la inscripción (%)',
                        p_fecha_finalizacion, v_fecha_inscripcion;
    END IF;

    UPDATE inscripcion
    SET estado = 'CANCELADA', fecha_finalizacion = p_fecha_finalizacion
    WHERE id_inscripcion = p_id_inscripcion;
END;
$$;

-- ---------------------------------------------------------------------
-- PRUEBAS EN VIVO - PROCEDIMIENTOS
-- Primero ejecutar el bloque de arriba (crea los procedimientos).
-- Luego seleccionar cada CALL y presionar F5. Cada uno falla con su
-- mensaje y no cambia nada.
-- ---------------------------------------------------------------------

-- Fallan: lo que reciben no existe
CALL registrar_pago(999, DATE '2026-12-10', 'EFECTIVO');               -- El cobro 999 no existe
CALL registrar_inscripcion(9001, 999, 7, DATE '2026-12-10', 75000);    -- El estudiante 999 no existe
CALL cancelar_inscripcion(999, DATE '2026-12-10');                     -- La inscripción 999 no existe

-- Fallan: existe, pero no está en el estado correcto
CALL registrar_pago(9, DATE '2026-12-10', 'EFECTIVO');                 -- El cobro 9 está ANULADO
CALL registrar_pago(1, DATE '2026-12-10', 'EFECTIVO');                 -- El cobro 1 está PAGADO
CALL cancelar_inscripcion(8, DATE '2026-12-10');                       -- La inscripción 8 ya está CANCELADA
CALL registrar_inscripcion(1, 21, 1, DATE '2026-12-10', 80000);        -- Ya existe la inscripción 1

-- Fallan: datos inválidos
CALL registrar_pago(10, DATE '2026-12-10', 'CHEQUE');                  -- Método de pago CHEQUE no válido
CALL cancelar_inscripcion(7, DATE '2020-01-01');                       -- Fecha anterior a la inscripción

-- Funciona: se inscribe a la estudiante 26 en el grupo 7 y se deshace
-- (seleccionar las cuatro líneas juntas y F5)
BEGIN;
CALL registrar_inscripcion(9001, 26, 7, DATE '2026-12-10', 75000);
SELECT id_inscripcion, id_estudiante, id_grupo, estado FROM inscripcion WHERE id_inscripcion = 9001;
ROLLBACK;

-- #####################################################################
-- >>> DEMO 3: DISPARADORES (TRIGGERS) <<<
-- #####################################################################

-- CLUB DEPORTIVO 300% - Complemento SQL
-- Ejecutar después de las migraciones y los datos semilla.

-- ================================================================
-- 011 - DISPARADORES
-- ================================================================
-- Un disparador son dos piezas: una función que devuelve TRIGGER y un
-- CREATE TRIGGER que dice cuándo se ejecuta. Este archivo tiene cuatro:
--
--   Disparador          Tabla        Momento  Operación         Nivel
--   trg_validar_cupo    inscripcion  BEFORE   INSERT o UPDATE   por fila
--   trg_validar_edad    inscripcion  BEFORE   INSERT o UPDATE   por fila
--   trg_proteger_pago   pago         BEFORE   DELETE            por fila
--   trg_bitacora_pago   pago         AFTER    UPDATE de estado  por fila
--
-- Los tres BEFORE rechazan con RAISE EXCEPTION lo que viola una regla
-- del negocio, antes de que la fila se escriba. El AFTER no rechaza
-- nada: registra en la bitácora un cambio que ya quedó hecho.
--
-- Todos son por fila (FOR EACH ROW) porque cada uno revisa o registra
-- los datos de una fila concreta (NEW u OLD). Un disparador por
-- sentencia (FOR EACH STATEMENT) se ejecuta una sola vez aunque la
-- sentencia cambie muchas filas, y no tiene NEW ni OLD.
--
-- Ninguno se aplaza (CREATE CONSTRAINT TRIGGER ... DEFERRABLE INITIALLY
-- DEFERRED): cada uno puede decidir con la fila que llega y con lo que
-- ya está guardado. Aplazar hace falta cuando la regla depende de algo
-- que se inserta después dentro de la misma transacción; por ejemplo,
-- exigir que todo estudiante menor tenga acudiente, porque el
-- estudiante se inserta antes que su fila en estudiante_acudiente.

-- ----------------------------------------------------------------
-- 1. trg_validar_cupo: un grupo no puede tener más inscripciones
--    ACTIVAS que su cupo_maximo.
--    - BEFORE: debe rechazar antes de que la inscripción se guarde.
--    - INSERT o UPDATE OF id_grupo, estado: solo cuando llega una
--      inscripción nueva, cambia de grupo o vuelve a estar ACTIVA;
--      cambiar otra columna no altera el cupo.
--    - Por fila: cada inscripción tiene su propio grupo y estado.
--    - No se aplaza: se decide con la fila que llega.
-- ----------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_cupo()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_cupo INTEGER;
    v_ocupados INTEGER;
    v_id_anterior INTEGER;
BEGIN
    IF NEW.estado <> 'ACTIVA' THEN
        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        v_id_anterior := OLD.id_inscripcion;
    END IF;

    -- Dos usuarios a la vez: si dos personas inscriben al mismo tiempo
    -- en el último cupo, las dos contarían 19 de 20 y el grupo quedaría
    -- con 21. Este UPDATE no cambia el valor, pero bloquea la fila del
    -- grupo: la segunda transacción espera a que la primera termine y
    -- luego cuenta bien. Además trae el cupo en v_cupo.
    -- (En REPEATABLE READ o SERIALIZABLE la segunda puede fallar con el
    -- error 40001; en ese caso se repite la transacción completa.)
    UPDATE grupo SET cupo_maximo = cupo_maximo
    WHERE id_grupo = NEW.id_grupo
    RETURNING cupo_maximo INTO v_cupo;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El grupo no existe';
    END IF;

    SELECT COUNT(*) INTO v_ocupados
    FROM inscripcion
    WHERE id_grupo = NEW.id_grupo AND estado = 'ACTIVA'
      AND (v_id_anterior IS NULL OR id_inscripcion <> v_id_anterior);

    IF v_ocupados >= v_cupo THEN
        RAISE EXCEPTION 'El grupo % no tiene cupos disponibles', NEW.id_grupo;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validar_cupo ON inscripcion;
CREATE TRIGGER trg_validar_cupo
BEFORE INSERT OR UPDATE OF id_grupo, estado ON inscripcion
FOR EACH ROW
EXECUTE FUNCTION fn_validar_cupo();

-- ----------------------------------------------------------------
-- 2. trg_validar_edad: la edad del estudiante debe estar dentro de la
--    categoría del grupo. Se usa la edad deportiva: la que cumple en
--    el año de la inscripción (año de inscripción - año de nacimiento).
--    - BEFORE: debe rechazar antes de que la inscripción se guarde.
--    - INSERT o UPDATE OF id_estudiante, id_grupo, fecha_inscripcion,
--      estado: las columnas de las que depende la edad o la categoría.
--    - Por fila: cada inscripción es de un estudiante y un grupo.
--    - No se aplaza: el estudiante y el grupo ya existen cuando llega
--      la inscripción (las FK lo exigen).
-- ----------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_validar_edad()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_nacimiento DATE;
    v_edad INTEGER;
    v_minima INTEGER;
    v_maxima INTEGER;
BEGIN
    IF NEW.estado <> 'ACTIVA' THEN
        RETURN NEW;
    END IF;

    SELECT p.fecha_nacimiento, c.edad_minima, c.edad_maxima
    INTO v_nacimiento, v_minima, v_maxima
    FROM estudiante e
    JOIN persona p ON p.id_persona = e.id_estudiante
    JOIN grupo g ON g.id_grupo = NEW.id_grupo
    JOIN categoria c ON c.id_categoria = g.id_categoria
    WHERE e.id_estudiante = NEW.id_estudiante;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El estudiante o el grupo no existe';
    END IF;

    v_edad := EXTRACT(YEAR FROM NEW.fecha_inscripcion)::INTEGER
              - EXTRACT(YEAR FROM v_nacimiento)::INTEGER;

    IF NEW.fecha_inscripcion < v_nacimiento
       OR v_edad NOT BETWEEN v_minima AND v_maxima THEN
        RAISE EXCEPTION 'Edad deportiva % fuera de la categoría (% a %)',
                        v_edad, v_minima, v_maxima;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_validar_edad ON inscripcion;
CREATE TRIGGER trg_validar_edad
BEFORE INSERT OR UPDATE OF id_estudiante, id_grupo, fecha_inscripcion, estado
ON inscripcion
FOR EACH ROW
EXECUTE FUNCTION fn_validar_edad();

-- ----------------------------------------------------------------
-- 3. trg_proteger_pago (RN-13): los pagos no se eliminan; un pago
--    erróneo se marca ANULADO.
--    - BEFORE DELETE: debe impedir el borrado antes de que ocurra.
--    - Por fila: el mensaje dice qué pago se intentó borrar (OLD).
--    - No se aplaza: no depende de ninguna otra fila.
-- ----------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_proteger_pago()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'No se puede eliminar el pago %. Debe anularse', OLD.id_pago;
END;
$$;

DROP TRIGGER IF EXISTS trg_proteger_pago ON pago;
CREATE TRIGGER trg_proteger_pago
BEFORE DELETE ON pago
FOR EACH ROW
EXECUTE FUNCTION fn_proteger_pago();

-- ----------------------------------------------------------------
-- 4. trg_bitacora_pago: deja constancia de cada cambio de estado de
--    un pago (PENDIENTE -> PAGADO, PENDIENTE -> ANULADO...): qué pago,
--    cómo estaba, cómo quedó, cuándo y qué usuario de la base lo hizo.
--    - AFTER: se ejecuta cuando el cambio ya pasó todas las
--      validaciones (CHECK, FK y disparadores BEFORE). Así solo se
--      registra lo que de verdad quedó guardado.
--    - UPDATE OF estado: solo interesa el cambio de estado.
--    - Por fila: cada pago tiene su propio estado anterior (OLD) y
--      nuevo (NEW). Por sentencia no se tendría NEW ni OLD.
--    - No se aplaza: registra en el mismo momento del cambio. Si la
--      transacción se deshace con ROLLBACK, la fila de la bitácora
--      también se deshace, porque es parte de la misma transacción.
-- ----------------------------------------------------------------

-- Tabla auxiliar de la bitácora. No es parte del modelo del club: solo
-- la llena este disparador. El id lo genera la base (IDENTITY) porque
-- quien inserta es el disparador y nadie le pasa un id.
-- IF NOT EXISTS: este archivo se puede volver a ejecutar sin perder lo
-- que ya está registrado.
CREATE TABLE IF NOT EXISTS bitacora_pago (
    id_bitacora     INTEGER      GENERATED ALWAYS AS IDENTITY,
    id_pago         INTEGER      NOT NULL,
    estado_anterior VARCHAR(15)  NOT NULL,
    estado_nuevo    VARCHAR(15)  NOT NULL,
    fecha_cambio    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario         VARCHAR(63)  NOT NULL DEFAULT CURRENT_USER,
    CONSTRAINT pk_bitacora_pago PRIMARY KEY (id_bitacora),
    -- Los pagos no se borran (trg_proteger_pago), así que la bitácora
    -- nunca queda apuntando a un pago que no existe
    CONSTRAINT fk_bitacora_pago FOREIGN KEY (id_pago)
        REFERENCES pago (id_pago) ON DELETE RESTRICT
);

CREATE OR REPLACE FUNCTION fn_registrar_bitacora_pago()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Solo se registra si el estado cambió de verdad
    IF NEW.estado <> OLD.estado THEN
        INSERT INTO bitacora_pago (id_pago, estado_anterior, estado_nuevo)
        VALUES (NEW.id_pago, OLD.estado, NEW.estado);
    END IF;
    -- En un disparador AFTER el valor devuelto se ignora
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_bitacora_pago ON pago;
CREATE TRIGGER trg_bitacora_pago
AFTER UPDATE OF estado ON pago
FOR EACH ROW
EXECUTE FUNCTION fn_registrar_bitacora_pago();

-- ---------------------------------------------------------------------
-- PRUEBAS EN VIVO - DISPARADORES
-- Primero ejecutar el bloque de arriba (crea la bitácora y los cuatro
-- disparadores). Luego seleccionar cada prueba y presionar F5.
-- ---------------------------------------------------------------------

-- BEFORE que rechaza: no se puede borrar un pago (trg_proteger_pago)
DELETE FROM pago WHERE id_pago = 1;                                    -- No se puede eliminar el pago 1. Debe anularse

-- BEFORE que rechaza: edad fuera de la categoría (trg_validar_edad)
CALL registrar_inscripcion(9002, 21, 7, DATE '2026-12-10', 80000);     -- Edad deportiva 12 fuera de la categoría (19 a 20)

-- BEFORE que rechaza: grupo lleno (trg_validar_cupo)
-- El grupo 1 tiene 2 inscritos activos; se baja su cupo a 2 y se deshace
-- (seleccionar las cuatro líneas juntas y F5; luego ejecutar ROLLBACK aparte)
BEGIN;
UPDATE grupo SET cupo_maximo = 2 WHERE id_grupo = 1;
CALL registrar_inscripcion(9003, 26, 1, DATE '2026-12-10', 80000);     -- El grupo 1 no tiene cupos disponibles
ROLLBACK;

-- AFTER que registra: la bitácora (trg_bitacora_pago)
-- Se paga el cobro 7, se mira la bitácora y se deshace. Dentro de la
-- transacción aparece PENDIENTE -> PAGADO; después del ROLLBACK la fila
-- de la bitácora también desaparece, porque es parte de la transacción.
-- (seleccionar las cinco líneas juntas y F5)
BEGIN;
CALL registrar_pago(7, DATE '2026-12-10', 'EFECTIVO');
SELECT * FROM bitacora_pago;
ROLLBACK;
SELECT * FROM bitacora_pago;

-- #####################################################################
-- >>> DEMO 4: TRANSACCIONES Y NIVELES DE AISLAMIENTO <<<
-- #####################################################################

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
