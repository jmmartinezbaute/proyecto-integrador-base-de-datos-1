# Reglas de negocio — Versión 2 (corregida)

Reglas de negocio del sistema del Club Deportivo 300% después de las correcciones de la entrega 2. Cada regla indica las tablas que afecta y la restricción del SQL que la cumple (carpeta `sql/migraciones/`).

La columna **Cambio** compara con la versión sustentada en la entrega 2 (`entrega-2/Proyecto_Integrador_Entrega_2.pdf`):

- **Sin cambio:** la regla y su implementación siguen igual.
- **Actualizada:** cambia el texto o la forma de cumplirla.
- **Eliminada:** la regla ya no aplica.
- **Nueva:** regla agregada en la versión 2.

## Personas y acudientes

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-01 | Una persona se identifica por tipo y número de documento; no puede registrarse dos veces. | PERSONA | `uq_persona_documento`: UNIQUE (tipo_documento, num_documento) | Sin cambio |
| RN-02 | Todo vínculo entre un deportista y su acudiente registra el parentesco; nadie puede ser su propio acudiente. | ESTUDIANTE_ACUDIENTE | `id_parentesco` NOT NULL + `fk_ea_parentesco` + `ck_ea_distintos`: CHECK (id_estudiante <> id_acudiente) | Actualizada: el parentesco pasa de ESTUDIANTE a la tabla intermedia, porque es un dato de la relación (una persona puede ser madre de un deportista y tía de otro) |
| RN-03 | Las personas con historial no se eliminan: su rol se desactiva (`activo = FALSE`). | ESTUDIANTE, ENTRENADOR | Columna `activo` BOOLEAN + ON DELETE RESTRICT en las tablas que guardan su historial (`fk_inscripcion_estudiante`, `fk_grupo_entrenador`, entre otras) | Actualizada: el estado pasa de 'ACTIVO'/'INACTIVO' a BOOLEAN; PERSONA ya no tiene estado, porque el estado es de cada rol |
| RN-04 | Un acudiente puede responder por varios deportistas; cada deportista tiene un solo acudiente principal. | ESTUDIANTE_ACUDIENTE | `pk_estudiante_acudiente` (id_estudiante, id_acudiente) + `uq_estudiante_acudiente`: UNIQUE (id_estudiante) | Actualizada: la relación pasa de una FK en ESTUDIANTE a la tabla intermedia |

## Grupos y categorías

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-05 | Cada grupo pertenece a un deporte y a una categoría; no puede repetirse la misma sección en la misma combinación. | GRUPO | FK + `uq_grupo_seccion`: UNIQUE (id_deporte, id_categoria, seccion) | Actualizada: el nombre del grupo pasa a ser una sección (A, B…); el nombre completo se arma con el deporte y la categoría |
| RN-06 | Cada grupo tiene exactamente un entrenador principal. | GRUPO | `fk_grupo_entrenador` + NOT NULL | Sin cambio |
| RN-07 | Una categoría tiene edad mínima y máxima entre 6 y 20 años, con mínima menor o igual que máxima; los nombres de deporte y categoría son únicos. | CATEGORIA, DEPORTE | `ck_categoria_edades` + UNIQUE | Sin cambio |

## Inscripciones y pagos

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-08 | La fecha de finalización no es anterior a la de inscripción, y es obligatoria si la inscripción está FINALIZADA o CANCELADA. | INSCRIPCION | `ck_inscripcion_fechas` | Sin cambio |
| RN-09 | Cada pago corresponde a una inscripción y a un período (mes y año); no se cobra dos veces el mismo período. | PAGO | FK + `uq_pago_periodo`: UNIQUE (id_inscripcion, periodo_anio, periodo_mes) | Sin cambio |
| RN-10 | El valor de un pago es mayor que cero y su descuento no es negativo. | PAGO | `ck_pago_valor`, `ck_pago_descuento` | Sin cambio |
| RN-11 | Un pago PAGADO exige fecha de pago y método (efectivo, transferencia o tarjeta); un pago PENDIENTE no los tiene, y uno ANULADO conserva lo que tenía. | PAGO | `ck_pago_estado_datos` | Actualizada: se quita el estado VENCIDO |
| ~~RN-12~~ | ~~Un pago PENDIENTE cuya fecha de vencimiento ya pasó se marca VENCIDO.~~ | — | — | Eliminada: el vencimiento se calcula al consultar (estado PENDIENTE y fecha_vencimiento < CURRENT_DATE), así que no se guarda ni necesita un UPDATE periódico |
| RN-13 | Los pagos no se eliminan; un pago erróneo se marca ANULADO. | PAGO | `fk_pago_inscripcion` ON DELETE RESTRICT + estado | Sin cambio |

## Entrenamientos

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-14 | La hora de finalización es posterior a la hora de inicio. | HORARIO_GRUPO, ENTRENAMIENTO | `ck_horario_horas`, `ck_entren_horas` | Sin cambio |
| RN-15 | Todo entrenamiento pertenece a un grupo, y el día de la semana va de 1 (lunes) a 7 (domingo). | ENTRENAMIENTO, HORARIO_GRUPO | FK + NOT NULL + `ck_horario_dia` | Sin cambio |
| RN-16 | Hay un solo registro de asistencia por inscripción y entrenamiento. | ASISTENCIA | `uq_asistencia`: UNIQUE (id_inscripcion, id_entrenamiento) | Sin cambio |

## Valores permitidos

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-17 | El tipo de documento, el género (M, F, O), el nivel de certificación (1 a 3), los estados de texto, el método de pago y el estado de asistencia solo admiten los valores del diccionario de datos. Los estados de dos valores son BOOLEAN. | Todas | CHECK con IN / BETWEEN | Actualizada: sale el RH (se eliminó); el género pasa a un carácter; se agrega el nivel de certificación |
| RN-18 | Los campos de estado, concepto, gravedad, tipo de torneo y tipo de beca de los módulos de salud, torneos y becas solo admiten los valores del diccionario de datos. | Tablas de esos módulos | CHECK con IN | Actualizada: sale "condición" del partido (se eliminó) |

## Salud

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-19 | La fecha de vencimiento del certificado es posterior a la de expedición; si el concepto es APTO_CON_RESTRICCIONES, las restricciones son obligatorias. | CERTIFICADO_MEDICO | `ck_cert_fechas`, `ck_cert_restricciones` | Sin cambio |
| RN-20 | La fecha de alta de una lesión no es anterior a la fecha de la lesión. Mientras no tenga fecha de alta, la lesión está en tratamiento. | LESION | `ck_lesion_alta` | Actualizada: se quita la columna estado; el estado se deduce de la fecha de alta |
| RN-21 | Un deportista tiene, a lo sumo, una evaluación física por fecha; el peso y la estatura son positivos y están en rangos válidos. | EVALUACION_FISICA | `uq_eval_estudiante_fecha` + CHECK | Sin cambio |

## Torneos

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-22 | Un torneo pertenece a un deporte y a una categoría; su fecha de fin no es anterior a la de inicio y no se repite el mismo nombre con la misma fecha de inicio. | TORNEO | FK + `ck_torneo_fechas` + `uq_torneo_nombre_inicio` | Sin cambio |
| RN-23 | Un partido de local se juega en un escenario del club; uno de visitante no tiene escenario. La hora de finalización es posterior a la de inicio. | PARTIDO, ESCENARIO | `id_escenario` opcional (con valor = local; NULL = visitante) + `ck_partido_horas` | Actualizada: se quita la columna condición (LOCAL/VISITANTE), porque se deduce del escenario |
| RN-24 | Un partido JUGADO exige los puntos a favor y en contra; en cualquier otro estado ambos son nulos. | PARTIDO | `ck_partido_marcador` | Sin cambio |
| RN-25 | Un deportista se convoca una sola vez por partido. | CONVOCATORIA | `uq_convocatoria`: UNIQUE (id_partido, id_inscripcion) | Sin cambio |
| RN-26 | Los minutos jugados van de 0 a 120. | CONVOCATORIA | `ck_convoc_minutos` | Sin cambio |

## Becas

| RN | Regla | Tablas | Implementación | Cambio |
|----|-------|--------|----------------|--------|
| RN-27 | Una beca tiene nombre único y un porcentaje de descuento mayor que 0 y no superior a 90 (supuesto a confirmar con el club). | BECA | `uq_beca_nombre` + `ck_beca_porcentaje` | Sin cambio |
| RN-28 | La fecha de finalización de una beca no es anterior a la de inicio y es obligatoria si no está VIGENTE. | BECA_INSCRIPCION | `ck_beca_insc_fechas` | Sin cambio |
| RN-29 | (Amplía RN-10) Un pago con descuento mayor que 0 guarda la beca aplicada (id_beca_inscripcion); un pago sin beca tiene descuento 0. | PAGO, BECA_INSCRIPCION | FK + `ck_pago_beca` | Sin cambio |
| RN-30 | Las becas no se eliminan: se desactivan (`activa = FALSE`), y sus asignaciones se cierran (FINALIZADA o REVOCADA); los pagos ya creados conservan su descuento. | BECA, BECA_INSCRIPCION, PAGO | `fk_beca_insc_beca` ON DELETE RESTRICT + columna `activa` BOOLEAN + estado de la asignación | Actualizada: el estado de la beca pasa de 'ACTIVA'/'INACTIVA' a BOOLEAN |

## Reglas nuevas

| RN    | Regla                                                                                                                                                                                                   | Tablas                                                           | Implementación                                                         | Cambio |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- | ---------------------------------------------------------------------- | ------ |
| RN-31 | Las listas de opciones (parentesco, tipo de escenario, sede, tipo de lesión, EPS y equipo rival) solo admiten valores de su catálogo; una opción en uso no se elimina, se desactiva (`activo = FALSE`). | PARENTESCO, TIPO_ESCENARIO, SEDE, TIPO_LESION, EPS, EQUIPO_RIVAL | FK hacia cada catálogo con ON DELETE RESTRICT + columna `activo`       | Nueva  |
| RN-32 | Un grupo no tiene dos entrenamientos con la misma fecha y hora de inicio.                                                                                                                               | ENTRENAMIENTO                                                    | `uq_entren_grupo_fecha`: UNIQUE (id_grupo, fecha, hora_inicio)         | Nueva  |
| RN-33 | Dos grupos no empiezan a la misma hora, el mismo día, en el mismo escenario.                                                                                                                            | HORARIO_GRUPO                                                    | `uq_horario_escenario`: UNIQUE (id_escenario, dia_semana, hora_inicio) | Nueva  |
| RN-34 | Un partido de un grupo no se registra dos veces con la misma fecha y hora de inicio.                                                                                                                    | PARTIDO                                                          | `uq_partido_grupo_fecha`: UNIQUE (id_grupo, fecha, hora_inicio)        | Nueva  |
| RN-35 | Un certificado médico no se registra dos veces para el mismo deportista y fecha de expedición.                                                                                                          | CERTIFICADO_MEDICO                                               | `uq_cert_estudiante_fecha`: UNIQUE (id_estudiante, fecha_expedicion)   | Nueva  |

