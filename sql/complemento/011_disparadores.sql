-- CLUB DEPORTIVO 300% - Complemento SQL
-- Ejecutar después de las migraciones y los datos semilla.

-- ================================================================
-- 011 - DISPARADORES
-- ================================================================

-- Validación propuesta: no superar el número de inscripciones activas
-- permitido por el cupo del grupo al insertar o cambiar una inscripción.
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

    -- Actualización sin cambio de valor: serializa las reservas de cupo
    -- del mismo grupo; una transacción con snapshot antiguo puede fallar
    -- con 40001 y debe reintentarse completa.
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

-- Validación propuesta: edad deportiva por año calendario de inscripción.
-- Se toma la edad que cumple el estudiante al 31 de diciembre de ese año.
-- Es una decisión adicional compatible con las categorías y las semillas.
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

-- RN-13: los pagos incorrectos se anulan, no se eliminan.
CREATE OR REPLACE FUNCTION fn_proteger_pago()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'No se puede eliminar el pago %. Debe anularse', OLD.id_pago;
    RETURN OLD;
END;
$$;

DROP TRIGGER IF EXISTS trg_proteger_pago ON pago;
CREATE TRIGGER trg_proteger_pago
BEFORE DELETE ON pago
FOR EACH ROW
EXECUTE FUNCTION fn_proteger_pago();
