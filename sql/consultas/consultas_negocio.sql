-- CLUB DEPORTIVO 300% - Banco de consultas de negocio (Entrega 2)
-- Ejecutar después de las migraciones y los datos semilla.

-- 1. ¿Qué deportistas tienen inscripciones activas y a qué deporte,
-- categoría y sección pertenecen?
SELECT i.id_inscripcion, p.nombres, p.apellidos, d.nombre AS deporte,
       c.nombre AS categoria, g.seccion
FROM inscripcion i
JOIN estudiante e ON e.id_estudiante = i.id_estudiante
JOIN persona p ON p.id_persona = e.id_estudiante
JOIN grupo g ON g.id_grupo = i.id_grupo
JOIN deporte d ON d.id_deporte = g.id_deporte
JOIN categoria c ON c.id_categoria = g.id_categoria
WHERE i.estado = 'ACTIVA'
ORDER BY d.nombre, c.nombre, g.seccion, p.apellidos, i.id_inscripcion;

-- 2. ¿Cuándo y dónde entrena cada grupo activo y quién es su entrenador principal?
SELECT g.id_grupo, d.nombre AS deporte, c.nombre AS categoria, g.seccion,
       p.nombres || ' ' || p.apellidos AS entrenador,
       h.dia_semana, h.hora_inicio, h.hora_finalizacion,
       es.nombre AS escenario, s.nombre AS sede
FROM grupo g
JOIN deporte d ON d.id_deporte = g.id_deporte
JOIN categoria c ON c.id_categoria = g.id_categoria
JOIN entrenador en ON en.id_entrenador = g.id_entrenador
JOIN persona p ON p.id_persona = en.id_entrenador
JOIN horario_grupo h ON h.id_grupo = g.id_grupo
JOIN escenario es ON es.id_escenario = h.id_escenario
JOIN sede s ON s.id_sede = es.id_sede
WHERE g.activo = TRUE
ORDER BY g.id_grupo, h.dia_semana, h.hora_inicio;

-- 3. ¿Qué estudiantes activos no tienen ningún certificado médico vigente?
-- Las condiciones de vigencia van en ON para conservar los que no tienen.
SELECT e.id_estudiante, p.nombres, p.apellidos
FROM estudiante e
JOIN persona p ON p.id_persona = e.id_estudiante
LEFT JOIN certificado_medico cm ON cm.id_estudiante = e.id_estudiante
    AND cm.anulado = FALSE
    AND cm.fecha_expedicion <= CURRENT_DATE
    AND cm.fecha_vencimiento >= CURRENT_DATE
WHERE e.activo = TRUE AND cm.id_certificado IS NULL
ORDER BY e.id_estudiante;

-- 4. ¿Qué grupos activos tienen al menos dos deportistas inscritos y cuántos
-- son? El umbral de dos permite comprobar HAVING con los datos semilla.
SELECT g.id_grupo, d.nombre AS deporte, c.nombre AS categoria, g.seccion,
       COUNT(DISTINCT i.id_estudiante) AS deportistas, g.cupo_maximo
FROM grupo g
JOIN deporte d ON d.id_deporte = g.id_deporte
JOIN categoria c ON c.id_categoria = g.id_categoria
JOIN inscripcion i ON i.id_grupo = g.id_grupo AND i.estado = 'ACTIVA'
WHERE g.activo = TRUE
GROUP BY g.id_grupo, d.nombre, c.nombre, g.seccion, g.cupo_maximo
HAVING COUNT(DISTINCT i.id_estudiante) >= 2
ORDER BY deportistas DESC, g.id_grupo;

-- 5. ¿Qué deportistas tienen al menos un cobro pendiente y vencido?
-- EXISTS evita repetir al deportista cuando debe varios períodos.
SELECT e.id_estudiante, p.nombres, p.apellidos
FROM estudiante e
JOIN persona p ON p.id_persona = e.id_estudiante
WHERE EXISTS (
    SELECT 1
    FROM inscripcion i
    JOIN pago pa ON pa.id_inscripcion = i.id_inscripcion
    WHERE i.id_estudiante = e.id_estudiante
      AND pa.estado = 'PENDIENTE'
      AND pa.fecha_vencimiento < CURRENT_DATE
)
ORDER BY e.id_estudiante;

-- 6. ¿Cuánto dinero se ha recaudado por mes real de pago?
-- valor ya es el importe neto, por lo que no se resta el descuento otra vez.
SELECT EXTRACT(YEAR FROM fecha_pago) AS anio,
       EXTRACT(MONTH FROM fecha_pago) AS mes,
       COUNT(*) AS pagos_recibidos, SUM(valor) AS total_recaudado,
       SUM(valor_descuento) AS descuentos_aplicados
FROM pago
WHERE estado = 'PAGADO'
GROUP BY EXTRACT(YEAR FROM fecha_pago), EXTRACT(MONTH FROM fecha_pago)
ORDER BY anio, mes;

-- 7. ¿Quiénes fueron convocados a cada partido y cuál fue su participación?
SELECT pa.id_partido, t.nombre AS torneo, r.nombre AS rival, pa.fecha,
       p.nombres, p.apellidos, co.es_titular, co.minutos_jugados,
       CASE WHEN pa.id_escenario IS NULL THEN 'VISITANTE' ELSE 'LOCAL' END AS condicion
FROM convocatoria co
JOIN partido pa ON pa.id_partido = co.id_partido
JOIN torneo t ON t.id_torneo = pa.id_torneo
JOIN equipo_rival r ON r.id_equipo_rival = pa.id_equipo_rival
JOIN inscripcion i ON i.id_inscripcion = co.id_inscripcion
JOIN estudiante e ON e.id_estudiante = i.id_estudiante
JOIN persona p ON p.id_persona = e.id_estudiante
ORDER BY pa.fecha, pa.id_partido, co.id_convocatoria;

-- 8. ¿Cuál es el resumen financiero de cada inscripción, incluyendo las
-- que no tienen pagos?
SELECT i.id_inscripcion, i.id_estudiante, i.estado AS estado_inscripcion,
       i.mensualidad_pactada,
       COUNT(pa.id_pago) AS cobros_registrados,
       COALESCE(SUM(CASE WHEN pa.estado = 'PAGADO' THEN pa.valor ELSE 0 END), 0) AS total_pagado,
       COALESCE(SUM(CASE WHEN pa.estado = 'PENDIENTE' THEN pa.valor ELSE 0 END), 0) AS total_pendiente,
       COALESCE(SUM(CASE WHEN pa.estado = 'PENDIENTE'
                        AND pa.fecha_vencimiento < CURRENT_DATE
                        THEN pa.valor ELSE 0 END), 0) AS total_vencido,
       COALESCE(SUM(CASE WHEN pa.estado = 'PAGADO' THEN pa.valor_descuento ELSE 0 END), 0) AS descuento_en_pagos
FROM inscripcion i
LEFT JOIN pago pa ON pa.id_inscripcion = i.id_inscripcion
GROUP BY i.id_inscripcion, i.id_estudiante, i.estado, i.mensualidad_pactada
ORDER BY i.id_inscripcion;
