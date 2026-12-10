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
