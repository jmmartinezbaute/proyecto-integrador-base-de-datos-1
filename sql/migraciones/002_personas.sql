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
    id_parentesco    SMALLINT    NOT NULL,     -- lista controlada (tabla parentesco); vive aquí, no en estudiante
    telefono_alterno VARCHAR(20),              -- segundo contacto de emergencia
    CONSTRAINT pk_acudiente PRIMARY KEY (id_acudiente),
    CONSTRAINT fk_acudiente_persona FOREIGN KEY (id_acudiente)
        REFERENCES persona (id_persona) ON DELETE CASCADE,
    CONSTRAINT fk_acudiente_parentesco FOREIGN KEY (id_parentesco)
        REFERENCES parentesco (id_parentesco) ON DELETE RESTRICT
);

CREATE TABLE estudiante (
    id_estudiante INTEGER  NOT NULL,
    id_acudiente  INTEGER,                     -- NULL = mayor de edad sin acudiente
    id_eps        SMALLINT,                    -- opcional
    activo        BOOLEAN  NOT NULL DEFAULT TRUE,   -- RN-03
    CONSTRAINT pk_estudiante PRIMARY KEY (id_estudiante),
    CONSTRAINT fk_estudiante_persona FOREIGN KEY (id_estudiante)
        REFERENCES persona (id_persona) ON DELETE CASCADE,
    -- RN-04: no se borra un acudiente con deportistas a cargo
    CONSTRAINT fk_estudiante_acudiente FOREIGN KEY (id_acudiente)
        REFERENCES acudiente (id_acudiente) ON DELETE RESTRICT,
    CONSTRAINT fk_estudiante_eps FOREIGN KEY (id_eps)
        REFERENCES eps (id_eps) ON DELETE RESTRICT,
    -- RN-02: nadie es su propio acudiente (el parentesco ahora depende del acudiente)
    CONSTRAINT ck_estudiante_acudiente CHECK (
        id_acudiente IS NULL OR id_acudiente <> id_estudiante)
);
