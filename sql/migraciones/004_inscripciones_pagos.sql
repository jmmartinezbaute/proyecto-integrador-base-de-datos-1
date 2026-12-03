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
