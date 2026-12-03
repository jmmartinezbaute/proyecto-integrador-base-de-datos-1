-- CLUB DEPORTIVO 300% - Complemento SQL
-- Ejecutar después de las migraciones y los datos semilla.

-- ================================================================
-- 010 - PROCEDIMIENTOS ALMACENADOS
-- ================================================================

CREATE OR REPLACE PROCEDURE registrar_inscripcion(
    IN p_id_inscripcion INTEGER,
    IN p_id_estudiante INTEGER,
    IN p_id_grupo INTEGER,
    IN p_fecha DATE,
    IN p_mensualidad NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM estudiante
                   WHERE id_estudiante = p_id_estudiante AND activo = TRUE) THEN
        RAISE EXCEPTION 'El estudiante no existe o no está activo';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM grupo
                   WHERE id_grupo = p_id_grupo AND activo = TRUE) THEN
        RAISE EXCEPTION 'El grupo no existe o no está activo';
    END IF;

    INSERT INTO inscripcion (id_inscripcion, id_estudiante, id_grupo,
                            fecha_inscripcion, mensualidad_pactada, estado)
    VALUES (p_id_inscripcion, p_id_estudiante, p_id_grupo,
            p_fecha, p_mensualidad, 'ACTIVA');
END;
$$;

CREATE OR REPLACE PROCEDURE registrar_pago(
    IN p_id_pago INTEGER,
    IN p_fecha_pago DATE,
    IN p_metodo_pago VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Se registra el pago de un cobro que ya existe y está pendiente.
    IF p_fecha_pago IS NULL OR p_metodo_pago IS NULL
       OR p_metodo_pago NOT IN ('EFECTIVO', 'TRANSFERENCIA', 'TARJETA') THEN
        RAISE EXCEPTION 'Fecha o método de pago inválido';
    END IF;

    UPDATE pago
    SET estado = 'PAGADO', fecha_pago = p_fecha_pago,
        metodo_pago = p_metodo_pago
    WHERE id_pago = p_id_pago AND estado = 'PENDIENTE';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El cobro no existe o no está pendiente';
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE cancelar_inscripcion(
    IN p_id_inscripcion INTEGER,
    IN p_fecha_finalizacion DATE
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE inscripcion
    SET estado = 'CANCELADA', fecha_finalizacion = p_fecha_finalizacion
    WHERE id_inscripcion = p_id_inscripcion AND estado = 'ACTIVA';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La inscripción no existe o no está activa';
    END IF;
    -- CHECK de la tabla valida la fecha. No se elimina el historial.
END;
$$;
