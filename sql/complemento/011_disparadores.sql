-- CLUB DEPORTIVO 300% - Complemento SQL
-- Ejecutar después de las migraciones y los datos semilla.

-- ================================================================
-- 011 - DISPARADORES
-- ================================================================
-- Un disparador son dos piezas: una función que devuelve TRIGGER y un
-- CREATE TRIGGER que dice cuándo se ejecuta. Este archivo tiene cuatro:
--
--   Disparador          Tabla        Momento  Operación         Nivel
--   trg_validar_cupo    inscripcion  BEFORE   INSERT o UPDATE   por fila
--   trg_validar_edad    inscripcion  BEFORE   INSERT o UPDATE   por fila
--   trg_proteger_pago   pago         BEFORE   DELETE            por fila
--   trg_bitacora_pago   pago         AFTER    UPDATE de estado  por fila
--
-- Los tres BEFORE rechazan con RAISE EXCEPTION lo que viola una regla
-- del negocio, antes de que la fila se escriba. El AFTER no rechaza
-- nada: registra en la bitácora un cambio que ya quedó hecho.
--
-- Todos son por fila (FOR EACH ROW) porque cada uno revisa o registra
-- los datos de una fila concreta (NEW u OLD). Un disparador por
-- sentencia (FOR EACH STATEMENT) se ejecuta una sola vez aunque la
-- sentencia cambie muchas filas, y no tiene NEW ni OLD.
--
-- Ninguno se aplaza (CREATE CONSTRAINT TRIGGER ... DEFERRABLE INITIALLY
-- DEFERRED): cada uno puede decidir con la fila que llega y con lo que
-- ya está guardado. Aplazar hace falta cuando la regla depende de algo
-- que se inserta después dentro de la misma transacción; por ejemplo,
-- exigir que todo estudiante menor tenga acudiente, porque el
-- estudiante se inserta antes que su fila en estudiante_acudiente.

-- ----------------------------------------------------------------
-- 1. trg_validar_cupo: un grupo no puede tener más inscripciones
--    ACTIVAS que su cupo_maximo.
--    - BEFORE: debe rechazar antes de que la inscripción se guarde.
--    - INSERT o UPDATE OF id_grupo, estado: solo cuando llega una
--      inscripción nueva, cambia de grupo o vuelve a estar ACTIVA;
--      cambiar otra columna no altera el cupo.
--    - Por fila: cada inscripción tiene su propio grupo y estado.
--    - No se aplaza: se decide con la fila que llega.
-- ----------------------------------------------------------------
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

    -- Dos usuarios a la vez: si dos personas inscriben al mismo tiempo
    -- en el último cupo, las dos contarían 19 de 20 y el grupo quedaría
    -- con 21. Este UPDATE no cambia el valor, pero bloquea la fila del
    -- grupo: la segunda transacción espera a que la primera termine y
    -- luego cuenta bien. Además trae el cupo en v_cupo.
    -- (En REPEATABLE READ o SERIALIZABLE la segunda puede fallar con el
    -- error 40001; en ese caso se repite la transacción completa.)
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

-- ----------------------------------------------------------------
-- 2. trg_validar_edad: la edad del estudiante debe estar dentro de la
--    categoría del grupo. Se usa la edad deportiva: la que cumple en
--    el año de la inscripción (año de inscripción - año de nacimiento).
--    - BEFORE: debe rechazar antes de que la inscripción se guarde.
--    - INSERT o UPDATE OF id_estudiante, id_grupo, fecha_inscripcion,
--      estado: las columnas de las que depende la edad o la categoría.
--    - Por fila: cada inscripción es de un estudiante y un grupo.
--    - No se aplaza: el estudiante y el grupo ya existen cuando llega
--      la inscripción (las FK lo exigen).
-- ----------------------------------------------------------------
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

-- ----------------------------------------------------------------
-- 3. trg_proteger_pago (RN-13): los pagos no se eliminan; un pago
--    erróneo se marca ANULADO.
--    - BEFORE DELETE: debe impedir el borrado antes de que ocurra.
--    - Por fila: el mensaje dice qué pago se intentó borrar (OLD).
--    - No se aplaza: no depende de ninguna otra fila.
-- ----------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_proteger_pago()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'No se puede eliminar el pago %. Debe anularse', OLD.id_pago;
END;
$$;

DROP TRIGGER IF EXISTS trg_proteger_pago ON pago;
CREATE TRIGGER trg_proteger_pago
BEFORE DELETE ON pago
FOR EACH ROW
EXECUTE FUNCTION fn_proteger_pago();

-- ----------------------------------------------------------------
-- 4. trg_bitacora_pago: deja constancia de cada cambio de estado de
--    un pago (PENDIENTE -> PAGADO, PENDIENTE -> ANULADO...): qué pago,
--    cómo estaba, cómo quedó, cuándo y qué usuario de la base lo hizo.
--    - AFTER: se ejecuta cuando el cambio ya pasó todas las
--      validaciones (CHECK, FK y disparadores BEFORE). Así solo se
--      registra lo que de verdad quedó guardado.
--    - UPDATE OF estado: solo interesa el cambio de estado.
--    - Por fila: cada pago tiene su propio estado anterior (OLD) y
--      nuevo (NEW). Por sentencia no se tendría NEW ni OLD.
--    - No se aplaza: registra en el mismo momento del cambio. Si la
--      transacción se deshace con ROLLBACK, la fila de la bitácora
--      también se deshace, porque es parte de la misma transacción.
-- ----------------------------------------------------------------

-- Tabla auxiliar de la bitácora. No es parte del modelo del club: solo
-- la llena este disparador. El id lo genera la base (IDENTITY) porque
-- quien inserta es el disparador y nadie le pasa un id.
-- IF NOT EXISTS: este archivo se puede volver a ejecutar sin perder lo
-- que ya está registrado.
CREATE TABLE IF NOT EXISTS bitacora_pago (
    id_bitacora     INTEGER      GENERATED ALWAYS AS IDENTITY,
    id_pago         INTEGER      NOT NULL,
    estado_anterior VARCHAR(15)  NOT NULL,
    estado_nuevo    VARCHAR(15)  NOT NULL,
    fecha_cambio    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario         VARCHAR(63)  NOT NULL DEFAULT CURRENT_USER,
    CONSTRAINT pk_bitacora_pago PRIMARY KEY (id_bitacora),
    -- Los pagos no se borran (trg_proteger_pago), así que la bitácora
    -- nunca queda apuntando a un pago que no existe
    CONSTRAINT fk_bitacora_pago FOREIGN KEY (id_pago)
        REFERENCES pago (id_pago) ON DELETE RESTRICT
);

CREATE OR REPLACE FUNCTION fn_registrar_bitacora_pago()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- Solo se registra si el estado cambió de verdad
    IF NEW.estado <> OLD.estado THEN
        INSERT INTO bitacora_pago (id_pago, estado_anterior, estado_nuevo)
        VALUES (NEW.id_pago, OLD.estado, NEW.estado);
    END IF;
    -- En un disparador AFTER el valor devuelto se ignora
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_bitacora_pago ON pago;
CREATE TRIGGER trg_bitacora_pago
AFTER UPDATE OF estado ON pago
FOR EACH ROW
EXECUTE FUNCTION fn_registrar_bitacora_pago();
