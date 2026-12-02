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
