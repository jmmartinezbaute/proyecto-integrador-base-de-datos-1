# Esquema relacional — Sistema de Gestión Deportiva

**Club Deportivo 300%**

**Convenciones:** PK = clave primaria; FK = clave foránea; UQ = restricción de unicidad.
## Organización del esquema
| Migración | Módulo | Tablas |
|---|---|---:|
| 001 | Catálogos | 8 |
| 002 | Personas y roles | 5 |
| 003 | Oferta deportiva | 3 |
| 004 | Inscripciones, becas y pagos | 4 |
| 005 | Entrenamientos y asistencia | 2 |
| 006 | Salud y seguimiento deportivo | 3 |
| 007 | Torneos y convocatorias | 3 |

## Relaciones y restricciones
### 1. DEPORTE
Deportes ofrecidos por el club.
**DEPORTE** (`id_deporte` **PK**, `nombre`)
**Clave primaria:** `id_deporte`.

**Unicidad:**
- `uq_deporte_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 2. CATEGORIA
Categorías deportivas con límites de edad.
**CATEGORIA** (`id_categoria` **PK**, `nombre`, `edad_minima`, `edad_maxima`)
**Clave primaria:** `id_categoria`.

**Unicidad:**
- `uq_categoria_nombre`: `UNIQUE (nombre)`.

**Restricciones de dominio e integridad:**
- `ck_categoria_edades`: `CHECK ( edad_minima BETWEEN 6 AND 20 AND edad_maxima BETWEEN 6 AND 20 AND edad_minima <= edad_maxima)`.

**Atributos opcionales:** Ninguno.

### 3. PARENTESCO
Catálogo de parentescos entre deportistas y acudientes.
**PARENTESCO** (`id_parentesco` **PK**, `nombre`, `activo`)
**Clave primaria:** `id_parentesco`.

**Unicidad:**
- `uq_parentesco_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 4. TIPO_ESCENARIO
Catálogo de tipos de escenario deportivo.
**TIPO_ESCENARIO** (`id_tipo_escenario` **PK**, `nombre`, `activo`)
**Clave primaria:** `id_tipo_escenario`.

**Unicidad:**
- `uq_tipo_escenario_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 5. SEDE
Sedes físicas del club.
**SEDE** (`id_sede` **PK**, `nombre`, `direccion`, `activo`)
**Clave primaria:** `id_sede`.

**Unicidad:**
- `uq_sede_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 6. TIPO_LESION
Clasificación de las lesiones.
**TIPO_LESION** (`id_tipo_lesion` **PK**, `nombre`, `activo`)
**Clave primaria:** `id_tipo_lesion`.

**Unicidad:**
- `uq_tipo_lesion_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 7. EPS
Catálogo de entidades promotoras de salud.
**EPS** (`id_eps` **PK**, `nombre`, `activo`)
**Clave primaria:** `id_eps`.

**Unicidad:**
- `uq_eps_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 8. EQUIPO_RIVAL
Catálogo de equipos rivales.
**EQUIPO_RIVAL** (`id_equipo_rival` **PK**, `nombre`, `activo`)
**Clave primaria:** `id_equipo_rival`.

**Unicidad:**
- `uq_equipo_rival_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 9. PERSONA
Datos comunes de las personas registradas.
**PERSONA** (`id_persona` **PK**, `tipo_documento`, `num_documento`, `nombres`, `apellidos`, `fecha_nacimiento`, `genero`, `telefono`, `correo`, `direccion`, `fecha_registro`)
**Clave primaria:** `id_persona`.

**Unicidad:**
- `uq_persona_documento`: `UNIQUE (tipo_documento, num_documento)`.

**Restricciones de dominio e integridad:**
- `ck_persona_tipo_documento`: `CHECK (tipo_documento IN ('RC', 'TI', 'CC', 'CE', 'PP'))`.
- `ck_persona_genero`: `CHECK (genero IN ('M', 'F', 'O'))`.

**Atributos opcionales:** `telefono`, `correo`.

### 10. ENTRENADOR
Rol de entrenador y sus datos laborales.
**ENTRENADOR** (`id_entrenador` **PK/FK**, `nivel_certificacion`, `salario`, `fecha_ingreso`, `activo`)
**Clave primaria:** `id_entrenador`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_entrenador` | `persona(id_persona)` | `CASCADE` |

**Restricciones de dominio e integridad:**
- `ck_entrenador_nivel`: `CHECK (nivel_certificacion BETWEEN 1 AND 3)`.
- `ck_entrenador_salario`: `CHECK (salario > 0)`.

**Atributos opcionales:** Ninguno.

### 11. ACUDIENTE
Rol de acudiente y contacto alternativo.
**ACUDIENTE** (`id_acudiente` **PK/FK**, `telefono_alterno`)
**Clave primaria:** `id_acudiente`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_acudiente` | `persona(id_persona)` | `CASCADE` |

**Atributos opcionales:** `telefono_alterno`.

### 12. ESTUDIANTE
Rol de estudiante o deportista.
**ESTUDIANTE** (`id_estudiante` **PK/FK**, `id_eps` **FK**, `activo`)
**Clave primaria:** `id_estudiante`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_estudiante` | `persona(id_persona)` | `CASCADE` |
| `id_eps` | `eps(id_eps)` | `RESTRICT` |

**Atributos opcionales:** `id_eps`.

### 13. ESTUDIANTE_ACUDIENTE
Vínculo entre estudiante y acudiente; registra el parentesco de cada relación.
**ESTUDIANTE_ACUDIENTE** (`id_estudiante` **PK/FK**, `id_acudiente` **PK/FK**, `id_parentesco` **FK**)
**Clave primaria:** `id_estudiante`, `id_acudiente`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_estudiante` | `estudiante(id_estudiante)` | `CASCADE` |
| `id_acudiente` | `acudiente(id_acudiente)` | `CASCADE` |
| `id_parentesco` | `parentesco(id_parentesco)` | `RESTRICT` |

**Unicidad:**
- `uq_estudiante_acudiente`: `UNIQUE (id_estudiante)`.

**Restricciones de dominio e integridad:**
- `ck_ea_distintos`: `CHECK (id_estudiante <> id_acudiente)`.

**Atributos opcionales:** Ninguno.

### 14. ESCENARIO
Instalaciones deportivas del club.
**ESCENARIO** (`id_escenario` **PK**, `id_tipo_escenario` **FK**, `id_sede` **FK**, `nombre`, `activo`)
**Clave primaria:** `id_escenario`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_tipo_escenario` | `tipo_escenario(id_tipo_escenario)` | `RESTRICT` |
| `id_sede` | `sede(id_sede)` | `RESTRICT` |

**Unicidad:**
- `uq_escenario_nombre`: `UNIQUE (nombre)`.

**Atributos opcionales:** Ninguno.

### 15. GRUPO
Grupos por deporte, categoría y sección.
**GRUPO** (`id_grupo` **PK**, `id_deporte` **FK**, `id_categoria` **FK**, `id_entrenador` **FK**, `seccion`, `cupo_maximo`, `activo`)
**Clave primaria:** `id_grupo`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_deporte` | `deporte(id_deporte)` | `RESTRICT` |
| `id_categoria` | `categoria(id_categoria)` | `RESTRICT` |
| `id_entrenador` | `entrenador(id_entrenador)` | `RESTRICT` |

**Unicidad:**
- `uq_grupo_seccion`: `UNIQUE (id_deporte, id_categoria, seccion)`.

**Restricciones de dominio e integridad:**
- `ck_grupo_seccion`: `CHECK (seccion BETWEEN 'A' AND 'Z')`.
- `ck_grupo_cupo`: `CHECK (cupo_maximo > 0)`.

**Atributos opcionales:** Ninguno.

### 16. HORARIO_GRUPO
Horario semanal de los grupos.
**HORARIO_GRUPO** (`id_horario` **PK**, `id_grupo` **FK**, `id_escenario` **FK**, `dia_semana`, `hora_inicio`, `hora_finalizacion`)
**Clave primaria:** `id_horario`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_grupo` | `grupo(id_grupo)` | `CASCADE` |
| `id_escenario` | `escenario(id_escenario)` | `RESTRICT` |

**Unicidad:**
- `uq_horario_grupo_dia`: `UNIQUE (id_grupo, dia_semana, hora_inicio)`.
- `uq_horario_escenario`: `UNIQUE (id_escenario, dia_semana, hora_inicio)`.

**Restricciones de dominio e integridad:**
- `ck_horario_dia`: `CHECK (dia_semana BETWEEN 1 AND 7)`.
- `ck_horario_horas`: `CHECK (hora_finalizacion > hora_inicio)`.

**Atributos opcionales:** Ninguno.

### 17. INSCRIPCION
Inscripciones de estudiantes en grupos.
**INSCRIPCION** (`id_inscripcion` **PK**, `id_estudiante` **FK**, `id_grupo` **FK**, `fecha_inscripcion`, `fecha_finalizacion`, `mensualidad_pactada`, `estado`)
**Clave primaria:** `id_inscripcion`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_estudiante` | `estudiante(id_estudiante)` | `RESTRICT` |
| `id_grupo` | `grupo(id_grupo)` | `RESTRICT` |

**Restricciones de dominio e integridad:**
- `ck_inscripcion_mensualidad`: `CHECK (mensualidad_pactada > 0)`.
- `ck_inscripcion_estado`: `CHECK (estado IN ('ACTIVA', 'FINALIZADA', 'CANCELADA'))`.
- `ck_inscripcion_fechas`: `CHECK ( (fecha_finalizacion IS NULL OR fecha_finalizacion >= fecha_inscripcion) AND (estado = 'ACTIVA' OR fecha_finalizacion IS NOT NULL))`.

**Atributos opcionales:** `fecha_finalizacion`.

### 18. BECA
Becas y porcentajes de descuento ofrecidos.
**BECA** (`id_beca` **PK**, `nombre`, `tipo_beca`, `porcentaje_descuento`, `descripcion`, `activa`)
**Clave primaria:** `id_beca`.

**Unicidad:**
- `uq_beca_nombre`: `UNIQUE (nombre)`.

**Restricciones de dominio e integridad:**
- `ck_beca_tipo`: `CHECK (tipo_beca IN ('DEPORTIVA', 'SOCIOECONOMICA', 'HERMANOS', 'OTRA'))`.
- `ck_beca_porcentaje`: `CHECK (porcentaje_descuento > 0 AND porcentaje_descuento <= 90)`.

**Atributos opcionales:** `descripcion`.

### 19. BECA_INSCRIPCION
Asignaciones de becas a inscripciones.
**BECA_INSCRIPCION** (`id_beca_inscripcion` **PK**, `id_inscripcion` **FK**, `id_beca` **FK**, `fecha_inicio`, `fecha_fin`, `estado`, `observaciones`)
**Clave primaria:** `id_beca_inscripcion`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_inscripcion` | `inscripcion(id_inscripcion)` | `CASCADE` |
| `id_beca` | `beca(id_beca)` | `RESTRICT` |

**Restricciones de dominio e integridad:**
- `ck_beca_insc_estado`: `CHECK (estado IN ('VIGENTE', 'FINALIZADA', 'REVOCADA'))`.
- `ck_beca_insc_fechas`: `CHECK ( (fecha_fin IS NULL OR fecha_fin >= fecha_inicio) AND (estado = 'VIGENTE' OR fecha_fin IS NOT NULL))`.

**Atributos opcionales:** `fecha_fin`, `observaciones`.

### 20. PAGO
Pagos por períodos y descuentos aplicados.
**PAGO** (`id_pago` **PK**, `id_inscripcion` **FK**, `id_beca_inscripcion` **FK**, `periodo_anio`, `periodo_mes`, `valor`, `valor_descuento`, `fecha_vencimiento`, `fecha_pago`, `metodo_pago`, `estado`)
**Clave primaria:** `id_pago`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_inscripcion` | `inscripcion(id_inscripcion)` | `RESTRICT` |
| `id_beca_inscripcion` | `beca_inscripcion(id_beca_inscripcion)` | `RESTRICT` |

**Unicidad:**
- `uq_pago_periodo`: `UNIQUE (id_inscripcion, periodo_anio, periodo_mes)`.

**Restricciones de dominio e integridad:**
- `ck_pago_anio`: `CHECK (periodo_anio > 0)`.
- `ck_pago_mes`: `CHECK (periodo_mes BETWEEN 1 AND 12)`.
- `ck_pago_valor`: `CHECK (valor > 0)`.
- `ck_pago_descuento`: `CHECK (valor_descuento >= 0)`.
- `ck_pago_metodo`: `CHECK (metodo_pago IN ('EFECTIVO', 'TRANSFERENCIA', 'TARJETA'))`.
- `ck_pago_estado`: `CHECK (estado IN ('PENDIENTE', 'PAGADO', 'ANULADO'))`.
- `ck_pago_beca`: `CHECK (valor_descuento = 0 OR id_beca_inscripcion IS NOT NULL)`.
- `ck_pago_estado_datos`: `CHECK ( (estado = 'PAGADO' AND fecha_pago IS NOT NULL AND metodo_pago IS NOT NULL) OR (estado = 'PENDIENTE' AND fecha_pago IS NULL AND metodo_pago IS NULL) OR estado = 'ANULADO')`.

**Atributos opcionales:** `id_beca_inscripcion`, `fecha_pago`, `metodo_pago`.

### 21. ENTRENAMIENTO
Sesiones de entrenamiento de los grupos.
**ENTRENAMIENTO** (`id_entrenamiento` **PK**, `id_grupo` **FK**, `id_entrenador` **FK**, `id_escenario` **FK**, `fecha`, `hora_inicio`, `hora_finalizacion`, `estado`, `observaciones`)
**Clave primaria:** `id_entrenamiento`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_grupo` | `grupo(id_grupo)` | `RESTRICT` |
| `id_entrenador` | `entrenador(id_entrenador)` | `RESTRICT` |
| `id_escenario` | `escenario(id_escenario)` | `RESTRICT` |

**Unicidad:**
- `uq_entren_grupo_fecha`: `UNIQUE (id_grupo, fecha, hora_inicio)`.

**Restricciones de dominio e integridad:**
- `ck_entren_horas`: `CHECK (hora_finalizacion > hora_inicio)`.
- `ck_entren_estado`: `CHECK (estado IN ('PROGRAMADO', 'REALIZADO', 'CANCELADO'))`.

**Atributos opcionales:** `observaciones`.

### 22. ASISTENCIA
Asistencia de una inscripción a un entrenamiento.
**ASISTENCIA** (`id_asistencia` **PK**, `id_inscripcion` **FK**, `id_entrenamiento` **FK**, `estado_asistencia`, `fecha_registro`)
**Clave primaria:** `id_asistencia`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_inscripcion` | `inscripcion(id_inscripcion)` | `CASCADE` |
| `id_entrenamiento` | `entrenamiento(id_entrenamiento)` | `CASCADE` |

**Unicidad:**
- `uq_asistencia`: `UNIQUE (id_inscripcion, id_entrenamiento)`.

**Restricciones de dominio e integridad:**
- `ck_asist_estado`: `CHECK (estado_asistencia IN ('ASISTIO', 'FALTO', 'JUSTIFICADO'))`.

**Atributos opcionales:** Ninguno.

### 23. CERTIFICADO_MEDICO
Certificados médicos de estudiantes.
**CERTIFICADO_MEDICO** (`id_certificado` **PK**, `id_estudiante` **FK**, `fecha_expedicion`, `fecha_vencimiento`, `concepto`, `restricciones`, `anulado`)
**Clave primaria:** `id_certificado`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_estudiante` | `estudiante(id_estudiante)` | `CASCADE` |

**Unicidad:**
- `uq_cert_estudiante_fecha`: `UNIQUE (id_estudiante, fecha_expedicion)`.

**Restricciones de dominio e integridad:**
- `ck_cert_concepto`: `CHECK (concepto IN ('APTO', 'APTO_CON_RESTRICCIONES', 'NO_APTO'))`.
- `ck_cert_fechas`: `CHECK (fecha_vencimiento > fecha_expedicion)`.
- `ck_cert_restricciones`: `CHECK ( concepto IN ('APTO', 'NO_APTO') OR restricciones IS NOT NULL)`.

**Atributos opcionales:** `restricciones`.

### 24. LESION
Registro y seguimiento de lesiones.
**LESION** (`id_lesion` **PK**, `id_estudiante` **FK**, `id_entrenamiento` **FK**, `id_tipo_lesion` **FK**, `fecha_lesion`, `gravedad`, `descripcion`, `fecha_alta`)
**Clave primaria:** `id_lesion`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_estudiante` | `estudiante(id_estudiante)` | `CASCADE` |
| `id_entrenamiento` | `entrenamiento(id_entrenamiento)` | `SET NULL` |
| `id_tipo_lesion` | `tipo_lesion(id_tipo_lesion)` | `RESTRICT` |

**Restricciones de dominio e integridad:**
- `ck_lesion_gravedad`: `CHECK (gravedad IN ('LEVE', 'MODERADA', 'GRAVE'))`.
- `ck_lesion_alta`: `CHECK (fecha_alta IS NULL OR fecha_alta >= fecha_lesion)`.

**Atributos opcionales:** `id_entrenamiento`, `descripcion`, `fecha_alta`.

### 25. EVALUACION_FISICA
Evaluaciones físicas de estudiantes.
**EVALUACION_FISICA** (`id_evaluacion` **PK**, `id_estudiante` **FK**, `id_entrenador` **FK**, `fecha_evaluacion`, `peso_kg`, `estatura_cm`, `frecuencia_reposo`, `observaciones`)
**Clave primaria:** `id_evaluacion`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_estudiante` | `estudiante(id_estudiante)` | `CASCADE` |
| `id_entrenador` | `entrenador(id_entrenador)` | `RESTRICT` |

**Unicidad:**
- `uq_eval_estudiante_fecha`: `UNIQUE (id_estudiante, fecha_evaluacion)`.

**Restricciones de dominio e integridad:**
- `ck_eval_peso`: `CHECK (peso_kg BETWEEN 10 AND 200)`.
- `ck_eval_estatura`: `CHECK (estatura_cm BETWEEN 80 AND 230)`.
- `ck_eval_frecuencia`: `CHECK (frecuencia_reposo BETWEEN 30 AND 220)`.

**Atributos opcionales:** `frecuencia_reposo`, `observaciones`.

### 26. TORNEO
Competiciones deportivas.
**TORNEO** (`id_torneo` **PK**, `id_deporte` **FK**, `id_categoria` **FK**, `nombre`, `tipo_torneo`, `lugar`, `fecha_inicio`, `fecha_fin`, `estado`)
**Clave primaria:** `id_torneo`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_deporte` | `deporte(id_deporte)` | `RESTRICT` |
| `id_categoria` | `categoria(id_categoria)` | `RESTRICT` |

**Unicidad:**
- `uq_torneo_nombre_inicio`: `UNIQUE (nombre, fecha_inicio)`.

**Restricciones de dominio e integridad:**
- `ck_torneo_fechas`: `CHECK (fecha_fin >= fecha_inicio)`.
- `ck_torneo_tipo`: `CHECK (tipo_torneo IN ('INTERNO', 'EXTERNO', 'AMISTOSO'))`.
- `ck_torneo_estado`: `CHECK (estado IN ('PROGRAMADO', 'EN_CURSO', 'FINALIZADO', 'CANCELADO'))`.

**Atributos opcionales:** `lugar`.

### 27. PARTIDO
Encuentros de un grupo en un torneo.
**PARTIDO** (`id_partido` **PK**, `id_torneo` **FK**, `id_grupo` **FK**, `id_equipo_rival` **FK**, `id_escenario` **FK**, `fecha`, `hora_inicio`, `hora_finalizacion`, `puntos_favor`, `puntos_contra`, `estado`)
**Clave primaria:** `id_partido`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_torneo` | `torneo(id_torneo)` | `CASCADE` |
| `id_grupo` | `grupo(id_grupo)` | `RESTRICT` |
| `id_equipo_rival` | `equipo_rival(id_equipo_rival)` | `RESTRICT` |
| `id_escenario` | `escenario(id_escenario)` | `RESTRICT` |

**Unicidad:**
- `uq_partido_grupo_fecha`: `UNIQUE (id_grupo, fecha, hora_inicio)`.

**Restricciones de dominio e integridad:**
- `ck_partido_estado`: `CHECK (estado IN ('PROGRAMADO', 'JUGADO', 'APLAZADO', 'CANCELADO'))`.
- `ck_partido_puntos`: `CHECK (puntos_favor >= 0 AND puntos_contra >= 0)`.
- `ck_partido_horas`: `CHECK (hora_finalizacion > hora_inicio)`.
- `ck_partido_marcador`: `CHECK ( (estado = 'JUGADO' AND puntos_favor IS NOT NULL AND puntos_contra IS NOT NULL) OR (estado IN ('PROGRAMADO', 'APLAZADO', 'CANCELADO') AND puntos_favor IS NULL AND puntos_contra IS NULL))`.

**Atributos opcionales:** `id_escenario`, `puntos_favor`, `puntos_contra`.

### 28. CONVOCATORIA
Participación de inscripciones en partidos.
**CONVOCATORIA** (`id_convocatoria` **PK**, `id_partido` **FK**, `id_inscripcion` **FK**, `es_titular`, `minutos_jugados`, `observaciones`)
**Clave primaria:** `id_convocatoria`.

**Claves foráneas y políticas de borrado:**

| FK | Referencia | ON DELETE |
|---|---|---|
| `id_partido` | `partido(id_partido)` | `CASCADE` |
| `id_inscripcion` | `inscripcion(id_inscripcion)` | `CASCADE` |

**Unicidad:**
- `uq_convocatoria`: `UNIQUE (id_partido, id_inscripcion)`.

**Restricciones de dominio e integridad:**
- `ck_convoc_minutos`: `CHECK (minutos_jugados BETWEEN 0 AND 120)`.

**Atributos opcionales:** `minutos_jugados`, `observaciones`.
