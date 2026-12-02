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
