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
