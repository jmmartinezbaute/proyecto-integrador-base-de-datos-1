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
