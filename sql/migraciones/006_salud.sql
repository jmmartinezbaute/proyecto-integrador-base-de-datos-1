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
