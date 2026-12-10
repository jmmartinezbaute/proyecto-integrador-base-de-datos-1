# Auditoría de normalización – Club Deportivo 300%

## Alcance y método

El análisis corresponde a las 28 tablas de las migraciones 001–007 de la versión corregida y a la tabla auxiliar `bitacora_pago`, que crea `sql/complemento/011_disparadores.sql` para el disparador AFTER. Se emplean las dependencias funcionales (DF) que se desprenden de las claves, las reglas de negocio y el significado de los atributos; no se infieren DF por coincidencias en los datos semilla. Una clave candidata es una superclave mínima. La notación X → Y indica que dos filas que coinciden en X deben coincidir en Y.

- 1FN: atributos con valores escalares, sin grupos repetitivos; el parentesco y los horarios se registran en relaciones independientes.
- 2FN: 1FN y ausencia de dependencias parciales de atributos no primos respecto de cualquier clave candidata.
- 3FN: para cada DF no trivial, el determinante es superclave o el atributo dependiente es primo (pertenece a alguna clave candidata).
- BCNF: para cada DF no trivial, el determinante es superclave.

## Verificación tabla por tabla

Se enumeran las claves candidatas mínimas y una cobertura de DF por clave hacia los restantes atributos; las DF triviales y las deducibles por transitividad no se repiten. La conclusión de BCNF está condicionada a las DF del dominio documentado, no a supuestos adicionales no validados.

### 1. `deporte`

**Clave primaria declarada:** `id_deporte`.  
**Claves candidatas:** `(id_deporte)`; `(nombre)`.

**DF relevantes:**

- `id_deporte → nombre`.
- `nombre → id_deporte`.

El nombre identifica un deporte; no se repiten nombres.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 2. `categoria`

**Clave primaria declarada:** `id_categoria`.  
**Claves candidatas:** `(id_categoria)`; `(nombre)`.

**DF relevantes:**

- `id_categoria → nombre, edad_minima, edad_maxima`.
- `nombre → id_categoria, edad_minima, edad_maxima`.

El nombre identifica la categoría y sus límites; un límite por sí solo no determina el otro según el DDL.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 3. `parentesco`

**Clave primaria declarada:** `id_parentesco`.  
**Claves candidatas:** `(id_parentesco)`; `(nombre)`.

**DF relevantes:**

- `id_parentesco → nombre, activo`.
- `nombre → id_parentesco, activo`.

El nombre identifica el tipo de vínculo, no la persona vinculada.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 4. `tipo_escenario`

**Clave primaria declarada:** `id_tipo_escenario`.  
**Claves candidatas:** `(id_tipo_escenario)`; `(nombre)`.

**DF relevantes:**

- `id_tipo_escenario → nombre, activo`.
- `nombre → id_tipo_escenario, activo`.

El tipo no almacena los datos de una instalación concreta.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 5. `sede`

**Clave primaria declarada:** `id_sede`.  
**Claves candidatas:** `(id_sede)`; `(nombre)`.

**DF relevantes:**

- `id_sede → nombre, direccion, activo`.
- `nombre → id_sede, direccion, activo`.

La dirección describe la sede; no se repite en escenario.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 6. `tipo_lesion`

**Clave primaria declarada:** `id_tipo_lesion`.  
**Claves candidatas:** `(id_tipo_lesion)`; `(nombre)`.

**DF relevantes:**

- `id_tipo_lesion → nombre, activo`.
- `nombre → id_tipo_lesion, activo`.

La descripción particular se conserva en lesion, no en el catálogo.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 7. `eps`

**Clave primaria declarada:** `id_eps`.  
**Claves candidatas:** `(id_eps)`; `(nombre)`.

**DF relevantes:**

- `id_eps → nombre, activo`.
- `nombre → id_eps, activo`.

La EPS se registra una vez; el estudiante solo referencia su identificador.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 8. `equipo_rival`

**Clave primaria declarada:** `id_equipo_rival`.  
**Claves candidatas:** `(id_equipo_rival)`; `(nombre)`.

**DF relevantes:**

- `id_equipo_rival → nombre, activo`.
- `nombre → id_equipo_rival, activo`.

El rival se identifica por ID o nombre; partido solo guarda su FK.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 9. `persona`

**Clave primaria declarada:** `id_persona`.  
**Claves candidatas:** `(id_persona)`; `(tipo_documento, num_documento)`.

**DF relevantes:**

- `id_persona → tipo_documento, num_documento, nombres, apellidos, fecha_nacimiento, genero, telefono, correo, direccion, fecha_registro`.
- `tipo_documento, num_documento → id_persona, nombres, apellidos, fecha_nacimiento, genero, telefono, correo, direccion, fecha_registro`.

La identificación documental completa es alternativa al ID; el número aislado no es clave. No se duplican atributos personales por rol.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 10. `entrenador`

**Clave primaria declarada:** `id_entrenador`.  
**Claves candidatas:** `(id_entrenador)`.

**DF relevantes:**

- `id_entrenador → nivel_certificacion, salario, fecha_ingreso, activo`.

El ID del rol determina sus datos laborales; los datos comunes quedan en persona.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 11. `acudiente`

**Clave primaria declarada:** `id_acudiente`.  
**Claves candidatas:** `(id_acudiente)`.

**DF relevantes:**

- `id_acudiente → telefono_alterno`.

El teléfono alterno depende de la persona en su rol de acudiente.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 12. `estudiante`

**Clave primaria declarada:** `id_estudiante`.  
**Claves candidatas:** `(id_estudiante)`.

**DF relevantes:**

- `id_estudiante → id_eps, activo`.

La EPS y el estado del rol dependen del estudiante; los datos de la EPS quedan en su catálogo.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 13. `estudiante_acudiente`

**Clave primaria declarada:** `id_estudiante, id_acudiente`.  
**Claves candidatas:** `(id_estudiante)`.

**DF relevantes:**

- `id_estudiante → id_acudiente, id_parentesco`.

UNIQUE(id_estudiante) hace que id_estudiante sea clave candidata. La PK declarada (id_estudiante, id_acudiente) es superclave no mínima; el acudiente puede estar asociado a varios estudiantes. El parentesco depende del vínculo y no del acudiente por sí solo.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 14. `escenario`

**Clave primaria declarada:** `id_escenario`.  
**Claves candidatas:** `(id_escenario)`; `(nombre)`.

**DF relevantes:**

- `id_escenario → id_tipo_escenario, id_sede, nombre, activo`.
- `nombre → id_escenario, id_tipo_escenario, id_sede, activo`.

El ID o nombre determina tipo, sede y estado. No se almacenan dirección ni nombre de sede.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 15. `grupo`

**Clave primaria declarada:** `id_grupo`.  
**Claves candidatas:** `(id_grupo)`; `(id_deporte, id_categoria, seccion)`.

**DF relevantes:**

- `id_grupo → id_deporte, id_categoria, id_entrenador, seccion, cupo_maximo, activo`.
- `id_deporte, id_categoria, seccion → id_grupo, id_entrenador, cupo_maximo, activo`.

La combinación deporte, categoría y sección identifica un grupo; ninguna parte aislada determina entrenador, cupo o estado. El nombre completo se calcula.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 16. `horario_grupo`

**Clave primaria declarada:** `id_horario`.  
**Claves candidatas:** `(id_horario)`; `(id_escenario, dia_semana, hora_inicio)`; `(id_grupo, dia_semana, hora_inicio)`.

**DF relevantes:**

- `id_horario → id_grupo, id_escenario, dia_semana, hora_inicio, hora_finalizacion`.
- `id_escenario, dia_semana, hora_inicio → id_horario, id_grupo, hora_finalizacion`.
- `id_grupo, dia_semana, hora_inicio → id_horario, id_escenario, hora_finalizacion`.

Las dos combinaciones UNIQUE son claves candidatas; grupo/día o escenario/día solos no determinan la hora ni el resto.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 17. `inscripcion`

**Clave primaria declarada:** `id_inscripcion`.  
**Claves candidatas:** `(id_inscripcion)`.

**DF relevantes:**

- `id_inscripcion → id_estudiante, id_grupo, fecha_inscripcion, fecha_finalizacion, mensualidad_pactada, estado`.

El ID identifica cada inscripción histórica. Estudiante y grupo pueden repetirse en distintos períodos; la mensualidad pactada pertenece a esa inscripción.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 18. `beca`

**Clave primaria declarada:** `id_beca`.  
**Claves candidatas:** `(id_beca)`; `(nombre)`.

**DF relevantes:**

- `id_beca → nombre, tipo_beca, porcentaje_descuento, descripcion, activa`.
- `nombre → id_beca, tipo_beca, porcentaje_descuento, descripcion, activa`.

El nombre o ID identifica la definición de beca; el tipo no determina el porcentaje.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 19. `beca_inscripcion`

**Clave primaria declarada:** `id_beca_inscripcion`.  
**Claves candidatas:** `(id_beca_inscripcion)`.

**DF relevantes:**

- `id_beca_inscripcion → id_inscripcion, id_beca, fecha_inicio, fecha_fin, estado, observaciones`.

El ID identifica cada otorgamiento; una beca puede aplicarse en distintos momentos. No se supone una combinación alternativa única no declarada.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 20. `pago`

**Clave primaria declarada:** `id_pago`.  
**Claves candidatas:** `(id_pago)`; `(id_inscripcion, periodo_anio, periodo_mes)`.

**DF relevantes:**

- `id_pago → id_inscripcion, id_beca_inscripcion, periodo_anio, periodo_mes, valor, valor_descuento, fecha_vencimiento, fecha_pago, metodo_pago, estado`.
- `id_inscripcion, periodo_anio, periodo_mes → id_pago, id_beca_inscripcion, valor, valor_descuento, fecha_vencimiento, fecha_pago, metodo_pago, estado`.

- `id_beca_inscripcion → id_inscripcion` (en los pagos con beca: la beca aplicada es de una sola inscripción, la que figura en `beca_inscripcion`).

El período junto con la inscripción identifica el cobro. El valor es el importe neto histórico y valor_descuento es el descuento aplicado; no se recalculan desde tarifas actuales.

**Verificación:** 1FN; 2FN, porque ningún atributo no primo depende de una parte de la clave compuesta. **Cumple 3FN pero no BCNF**, por la DF `id_beca_inscripcion → id_inscripcion`:

- **3FN sí:** el determinante `id_beca_inscripcion` no es superclave, pero el atributo dependiente `id_inscripcion` es primo (forma parte de la clave candidata `(id_inscripcion, periodo_anio, periodo_mes)`), que es la condición que admite la 3FN.
- **BCNF no:** la BCNF exige que todo determinante sea superclave, y `id_beca_inscripcion` no lo es (varios cobros de distintos meses usan la misma beca).

Por qué se deja así, en la sección siguiente.

### 21. `entrenamiento`

**Clave primaria declarada:** `id_entrenamiento`.  
**Claves candidatas:** `(id_entrenamiento)`; `(id_grupo, fecha, hora_inicio)`.

**DF relevantes:**

- `id_entrenamiento → id_grupo, id_entrenador, id_escenario, fecha, hora_inicio, hora_finalizacion, estado, observaciones`.
- `id_grupo, fecha, hora_inicio → id_entrenamiento, id_entrenador, id_escenario, hora_finalizacion, estado, observaciones`.

La combinación grupo, fecha y hora identifica la sesión. El entrenador efectivo puede ser un reemplazo, por lo que id_grupo no determina id_entrenador en esta tabla.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 22. `asistencia`

**Clave primaria declarada:** `id_asistencia`.  
**Claves candidatas:** `(id_asistencia)`; `(id_inscripcion, id_entrenamiento)`.

**DF relevantes:**

- `id_asistencia → id_inscripcion, id_entrenamiento, estado_asistencia, fecha_registro`.
- `id_inscripcion, id_entrenamiento → id_asistencia, estado_asistencia, fecha_registro`.

La combinación inscripción y entrenamiento determina el registro de asistencia. Ninguno de ellos por separado determina el estado.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 23. `certificado_medico`

**Clave primaria declarada:** `id_certificado`.  
**Claves candidatas:** `(id_certificado)`; `(id_estudiante, fecha_expedicion)`.

**DF relevantes:**

- `id_certificado → id_estudiante, fecha_expedicion, fecha_vencimiento, concepto, restricciones, anulado`.
- `id_estudiante, fecha_expedicion → id_certificado, fecha_vencimiento, concepto, restricciones, anulado`.

Estudiante y fecha de expedición identifican un certificado; la vigencia se calcula a partir de las fechas y anulación.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 24. `lesion`

**Clave primaria declarada:** `id_lesion`.  
**Claves candidatas:** `(id_lesion)`.

**DF relevantes:**

- `id_lesion → id_estudiante, id_entrenamiento, id_tipo_lesion, fecha_lesion, gravedad, descripcion, fecha_alta`.

El ID identifica el evento. No se supone que entrenamiento determine estudiante o tipo; el estado se calcula por la fecha de alta.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 25. `evaluacion_fisica`

**Clave primaria declarada:** `id_evaluacion`.  
**Claves candidatas:** `(id_evaluacion)`; `(id_estudiante, fecha_evaluacion)`.

**DF relevantes:**

- `id_evaluacion → id_estudiante, id_entrenador, fecha_evaluacion, peso_kg, estatura_cm, frecuencia_reposo, observaciones`.
- `id_estudiante, fecha_evaluacion → id_evaluacion, id_entrenador, peso_kg, estatura_cm, frecuencia_reposo, observaciones`.

Estudiante y fecha identifican una evaluación; no se almacenan indicadores derivados de las mediciones.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 26. `torneo`

**Clave primaria declarada:** `id_torneo`.  
**Claves candidatas:** `(id_torneo)`; `(nombre, fecha_inicio)`.

**DF relevantes:**

- `id_torneo → id_deporte, id_categoria, nombre, tipo_torneo, lugar, fecha_inicio, fecha_fin, estado`.
- `nombre, fecha_inicio → id_torneo, id_deporte, id_categoria, tipo_torneo, lugar, fecha_fin, estado`.

Nombre y fecha de inicio identifican el torneo; deporte y categoría no identifican uno por sí solos.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 27. `partido`

**Clave primaria declarada:** `id_partido`.  
**Claves candidatas:** `(id_partido)`; `(id_grupo, fecha, hora_inicio)`.

**DF relevantes:**

- `id_partido → id_torneo, id_grupo, id_equipo_rival, id_escenario, fecha, hora_inicio, hora_finalizacion, puntos_favor, puntos_contra, estado`.
- `id_grupo, fecha, hora_inicio → id_partido, id_torneo, id_equipo_rival, id_escenario, hora_finalizacion, puntos_favor, puntos_contra, estado`.

Grupo, fecha y hora identifican el partido. La condición local/visitante se deriva del escenario; no se replica como atributo.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 28. `convocatoria`

**Clave primaria declarada:** `id_convocatoria`.  
**Claves candidatas:** `(id_convocatoria)`; `(id_partido, id_inscripcion)`.

**DF relevantes:**

- `id_convocatoria → id_partido, id_inscripcion, es_titular, minutos_jugados, observaciones`.
- `id_partido, id_inscripcion → id_convocatoria, es_titular, minutos_jugados, observaciones`.

Partido e inscripción identifican una convocatoria; ni partido ni inscripción por separado determinan titularidad o minutos.

**Verificación:** 1FN; sin dependencias parciales de atributos no primos (2FN); las DF no triviales documentadas tienen determinantes que son claves candidatas, por lo que cumple 3FN y BCNF bajo dichas DF.

### 29. `bitacora_pago` (tabla auxiliar del disparador AFTER)

**Clave primaria declarada:** `id_bitacora` (la genera la base con IDENTITY).  
**Claves candidatas:** `(id_bitacora)`.

**DF relevantes:**

- `id_bitacora → id_pago, estado_anterior, estado_nuevo, fecha_cambio, usuario`.

Cada fila es un cambio de estado de un pago. Un mismo pago puede cambiar varias veces (por ejemplo, PENDIENTE → PAGADO y luego PAGADO → ANULADO), así que `id_pago` no es clave; tampoco se supone que `(id_pago, fecha_cambio)` sea única. No se copian datos del pago (valor, inscripción): se consultan con un JOIN por `id_pago`.

**Verificación:** 1FN; sin dependencias parciales (la clave es simple); la única DF no trivial tiene como determinante la clave, por lo que cumple 3FN y BCNF.

## Por qué `pago` se deja en 3FN y no en BCNF

Para llevar `pago` a BCNF habría que sacar `id_beca_inscripcion` a una tabla aparte, por ejemplo `pago_beca(id_pago, id_beca_inscripcion)`. Se decidió no hacerlo por estas razones:

1. **Todo cobro necesita su inscripción, tenga beca o no.** `id_inscripcion` no se puede quitar de `pago`: la mayoría de los cobros no tiene beca y solo se pueden ligar a la inscripción por esa columna. Además, `(id_inscripcion, periodo_anio, periodo_mes)` es la clave que impide cobrar dos veces el mismo mes (RN-09).
2. **La redundancia es pequeña y controlada.** Solo se repite la inscripción en los pagos con beca, y el valor y el descuento se guardan a propósito como hechos históricos del cobro (RN-29 y RN-30): si mañana cambia el porcentaje de una beca, los cobros ya emitidos no cambian.
3. **La descomposición no resolvería la regla.** Con la tabla aparte, la regla "la beca aplicada debe ser de la misma inscripción del cobro" seguiría involucrando dos tablas, y cada consulta de pagos con descuento necesitaría un JOIN más.
4. **La 3FN es el nivel exigido** y la conserva: no hay dependencias parciales ni transitivas hacia atributos no primos.

Lo que las dos FK no garantizan es que un pago use una beca otorgada a otra inscripción. Esa coherencia se debe validar en la aplicación o, si se decide reforzarla, con un disparador BEFORE en `pago`.

## Decisiones de diseño

- Los seis catálogos nuevos eliminan valores repetidos de texto libre y centralizan sus atributos.
- Los datos comunes de persona no se repiten en los roles.
- Se evita guardar atributos calculados: nombre del grupo, vigencia médica, estado de tratamiento, vencimiento del cobro y condición local/visitante.
- Las tablas asociativas separan los hechos de cada vínculo de los datos de las entidades que relacionan.
- La normalización no sustituye restricciones entre tablas: cupos, solapamientos horarios, concordancia de grupo en asistencia/convocatoria y pertenencia de la beca se deben validar según las reglas vigentes.

## Conclusión

Las 28 tablas del modelo tienen atributos escalares y claves explícitas. 27 cumplen BCNF respecto de las dependencias documentadas; `pago` cumple 3FN pero no BCNF, por la dependencia `id_beca_inscripcion → id_inscripcion`, y se dejó así por las razones explicadas arriba. La tabla auxiliar `bitacora_pago` cumple BCNF. No se identifican otras dependencias parciales o transitivas con determinante no clave en el alcance analizado. La verificación se realiza contra el esquema y las reglas de negocio, no exclusivamente contra una muestra de registros.
