# Documentación final — Sistema de Gestión Deportiva

**Club Deportivo 300%** · Base de Datos I · Universidad Popular del Cesar (Valledupar, Cesar) · Ingeniería de Sistemas · Docente: Yair Vargas · 2026 · Versión 2.1

**Integrantes:** Jesús Manuel Martínez Baute, Jahdiel David Torres Castro, Sergio Luis Rodríguez Galindo, Huber Daniel Herrera Mendoza, Omar David Agamez Perez y Samuel Angulo Meza.

**Repositorio:** https://github.com/jmmartinezbaute/proyecto-integrador-base-de-datos-1.git

Este documento reúne el planteamiento, el diagrama final, el esquema relacional, el diccionario de datos completo, las decisiones tomadas (con su porqué) y la declaración de uso de IA. Está escrito para que un lector técnico que no cursó la materia pueda entender y reconstruir el sistema solo con el repositorio.

## 1. Planteamiento del problema

### 1.1 Contexto del club

El Club Deportivo 300% es una institución dedicada a la formación integral y al desarrollo competitivo de niños y jóvenes de **6 a 20 años**.

| Dato | Valor |
| --- | --- |
| Población activa | Aproximadamente 300 deportistas |
| Deportes | 4: fútbol, baloncesto, voleibol y tenis |
| Categorías por edad | 7: Sub-8, Sub-10, Sub-12, Sub-14, Sub-16, Sub-18 y Sub-20 |
| Equipo técnico | 8 entrenadores certificados |
| Escenarios | 4 canchas o espacios de entrenamiento |
| Apoyo | Un área administrativa responsable del recaudo y la logística |

### 1.2 Problemática

El club guarda su información en carpetas físicas y registros manuales dispersos. Esto produce:

- Búsquedas lentas y pérdida frecuente de historial.
- Personas registradas varias veces con datos distintos (duplicidad).
- Mensualidades sin un registro único: no se sabe con certeza quién debe y cuánto.
- Ningún control de qué entrenador, grupo y escenario coinciden en un horario, lo que genera confusiones operativas.
- Datos inconsistentes para la toma de decisiones administrativas.

### 1.3 Objetivo general

Diseñar e implementar en **PostgreSQL 16** un modelo de datos relacional, normalizado y con reglas de negocio explícitas (restricciones del propio motor), que centralice la información deportiva, administrativa y financiera del club.

### 1.4 Objetivos específicos

1. Evitar la duplicidad de personas mediante claves únicas y un solo registro por documento.
2. Registrar cada inscripción, su mensualidad y sus pagos por período, incluidos los pendientes.
3. Organizar grupos, entrenadores, horarios y escenarios.
4. Conservar el historial de inscripciones, pagos y asistencia.
5. Registrar el estado de salud de cada deportista (certificado médico, lesiones y evaluaciones físicas).
6. Organizar los torneos en que participa el club: partidos, marcadores y deportistas convocados.
7. Registrar becas y descuentos y reflejarlos en el valor de cada pago sin perder el historial financiero.

### 1.5 Alcance por módulos

El sistema tiene **28 tablas** repartidas en siete módulos (una migración SQL por módulo):

| Migración | Módulo | Tablas | N.º |
| --- | --- | --- | --: |
| 001 | Catálogos | deporte, categoria, parentesco, tipo\_escenario, sede, tipo\_lesion, eps, equipo\_rival | 8 |
| 002 | Personas y roles | persona, entrenador, acudiente, estudiante, estudiante\_acudiente | 5 |
| 003 | Oferta deportiva | escenario, grupo, horario\_grupo | 3 |
| 004 | Inscripciones, becas y pagos | inscripcion, beca, beca\_inscripcion, pago | 4 |
| 005 | Entrenamientos y asistencia | entrenamiento, asistencia | 2 |
| 006 | Salud y seguimiento deportivo | certificado\_medico, lesion, evaluacion\_fisica | 3 |
| 007 | Torneos y convocatorias | torneo, partido, convocatoria | 3 |

El sistema debe permitir registrar y consultar deportistas, entrenadores y disciplinas; gestionar grupos, horarios y escenarios; registrar inscripciones y pagos; consultar pagos pendientes y estado de las inscripciones; llevar el seguimiento de salud; y gestionar torneos, partidos y convocatorias.

### 1.6 Interrogatorio al club

| # | Pregunta | Respuesta del club |
| --- | --- | --- |
| 1 | ¿Un deportista puede estar en más de una disciplina? | Sí. |
| 2 | ¿Puede pertenecer a varios grupos? | Sí, si no se cruzan los horarios. |
| 3 | ¿Un grupo puede tener varios entrenadores? | No: tiene un entrenador principal. |
| 4 | ¿Un entrenador puede tener varios grupos? | Sí, sin conflictos de horario. |
| 5 | ¿Qué tipos de persona maneja el club? | Entrenadores, estudiantes (deportistas) y acudientes. |
| 6 | ¿Un acudiente puede responder por varios deportistas? | Sí. |
| 7 | ¿Cómo se manejan los pagos? | Cada pago pertenece a una inscripción y registra fecha, valor, método y estado. |
| 8 | ¿Un deportista asiste a varios entrenamientos? | Sí, con un registro de asistencia por entrenamiento. |

### 1.7 Supuestos

- Cada deportista tiene un identificador único dentro del sistema.
- Cada grupo pertenece a un deporte y a una categoría, y tiene un entrenador principal.
- Cada pago corresponde a una inscripción y a un período (mes y año); no se aceptan abonos parciales.
- Un acudiente puede responder por varios deportistas; cada deportista tiene un solo acudiente principal.
- Un deportista puede tener varias inscripciones a lo largo del tiempo.
- El marcador usa dos números enteros (goles, puntos o sets, según el deporte), válidos para los cuatro deportes.
- Los partidos de local se juegan en un escenario del club; los de visitante no ocupan ninguno.
- Ninguna beca cubre el 100 % de la mensualidad: el descuento máximo es 90 % (supuesto a confirmar con el club).

## 2. Cómo reconstruir el sistema desde el repositorio

### 2.1 Estructura del repositorio

| Carpeta o archivo | Contenido |
| --- | --- |
| `README.md` | Descripción general, estructura e instrucciones de ejecución. |
| `sql/migraciones/` | Siete scripts numerados (001 a 007) que crean las 28 tablas. Es la versión vigente del esquema. |
| `sql/semillas/datos_semilla.sql` | Datos ficticios para probar el esquema. |
| `sql/pruebas/pruebas_errores.sql` | Pruebas de las restricciones: 28 sentencias que deben fallar y 5 que deben funcionar. |
| `sql/consultas/consultas_negocio.sql` | Banco de 8 consultas de negocio. |
| `sql/complemento/` | Procedimientos almacenados, disparadores y prácticas de transacciones (010 a 012). |
| `sql/reiniciar.sql` | Borra las 28 tablas en orden inverso para volver a empezar. |
| `documentos/` | Reglas de negocio, esquema relacional, diccionario de datos, auditoría de normalización y la entrega 1. |
| `diagramas/` | Diagrama entidad-relación en draw.io y PNG. |
| `entrega-2/` | Lo que se sustentó en la entrega 2 (PDF y script SQL), conservado sin cambios como historial. |

### 2.2 Pasos para reconstruirlo

Requisito: **PostgreSQL 16** y una base de datos vacía. Se ejecuta, en este orden:

1. `sql/migraciones/001_catalogos.sql` hasta `007_torneos.sql`, en orden numérico (cada una depende de las anteriores por las claves foráneas).
2. `sql/semillas/datos_semilla.sql`: carga datos ficticios coherentes con todas las restricciones.
3. `sql/pruebas/pruebas_errores.sql`, una prueba a la vez: las de la parte 1 deben fallar con el código de error indicado en cada una y las de la parte 2 deben funcionar (van dentro de `BEGIN` … `ROLLBACK`, así que no dejan cambios).
4. `sql/consultas/consultas_negocio.sql`: las 8 consultas de negocio.
5. `sql/complemento/010_procedimientos.sql`, `011_disparadores.sql` y `012_transacciones.sql`: procedimientos almacenados, disparadores y transacciones. Se cargan después de los datos semilla, porque los disparadores validan las inscripciones nuevas.

Para empezar de nuevo: `sql/reiniciar.sql`.

## 3. Diagrama final

![Diagrama entidad-relación del Club Deportivo 300%](../diagramas/diagrama_eer.png)

El modelo se organiza alrededor de cuatro ideas: **personas con roles** (una persona puede ser a la vez entrenador, deportista o acudiente), **oferta deportiva** (un grupo es un deporte más una categoría más una sección), **inscripción** (el hecho que une a un deportista con un grupo y del que cuelgan pagos, becas, asistencia y convocatorias) y **catálogos** (listas cerradas de valores que evitan texto libre repetido).

### 3.1 Relaciones principales y cardinalidad

| Relación | Cardinalidad | Lectura |
| --- | --- | --- |
| PERSONA – ENTRENADOR / ESTUDIANTE / ACUDIENTE | 1 a 0..1 en cada una | Una persona puede tener uno, dos o los tres roles. |
| ESTUDIANTE – ESTUDIANTE\_ACUDIENTE – ACUDIENTE | 1 a 1 por deportista; 1 a N por acudiente | Cada deportista tiene un acudiente principal; un acudiente responde por varios deportistas. El parentesco se guarda en el vínculo. |
| PARENTESCO – ESTUDIANTE\_ACUDIENTE | 1 a N | Cada vínculo registra su parentesco. |
| EPS – ESTUDIANTE | 1 a N (opcional) | Un deportista puede tener una EPS. |
| DEPORTE – GRUPO y CATEGORIA – GRUPO | 1 a N | Un grupo es un deporte más una categoría más una sección. |
| ENTRENADOR – GRUPO | 1 a N | Un entrenador es principal de varios grupos; cada grupo tiene uno. |
| GRUPO – HORARIO\_GRUPO | 1 a N | Un grupo entrena varios días a la semana. |
| ESCENARIO – HORARIO\_GRUPO / ENTRENAMIENTO | 1 a N | Un escenario se usa muchas veces. |
| TIPO\_ESCENARIO – ESCENARIO y SEDE – ESCENARIO | 1 a N | Cada escenario tiene un tipo y una sede. |
| ESTUDIANTE – INSCRIPCION – GRUPO | N a M, resuelta por INSCRIPCION | Un deportista tiene varias inscripciones; un grupo reúne varios deportistas. |
| INSCRIPCION – PAGO | 1 a N | Una inscripción genera un pago por mes. |
| BECA – BECA\_INSCRIPCION – INSCRIPCION | N a M, resuelta por BECA\_INSCRIPCION | Una beca se otorga a muchas inscripciones; una inscripción cambia de beca con el tiempo. |
| BECA\_INSCRIPCION – PAGO | 1 a 0..N | Un pago con descuento apunta a la beca aplicada. |
| GRUPO – ENTRENAMIENTO | 1 a N | Un grupo tiene muchas sesiones. |
| INSCRIPCION – ASISTENCIA – ENTRENAMIENTO | N a M, resuelta por ASISTENCIA | Un deportista asiste a muchas sesiones y a cada sesión asisten muchos. |
| ESTUDIANTE – CERTIFICADO\_MEDICO | 1 a N | Un deportista renueva su certificado con el tiempo. |
| ESTUDIANTE – LESION y TIPO\_LESION – LESION | 1 a N | Un deportista puede tener varias lesiones; cada una tiene un tipo. |
| ENTRENAMIENTO – LESION | 1 a 0..N | Una lesión puede haber ocurrido en una sesión (opcional). |
| ESTUDIANTE / ENTRENADOR – EVALUACION\_FISICA | 1 a N | Un deportista se evalúa varias veces; un entrenador realiza muchas evaluaciones. |
| DEPORTE / CATEGORIA – TORNEO | 1 a N | Un torneo es de un deporte y una categoría. |
| TORNEO – PARTIDO | 1 a N | Un torneo tiene varios partidos. |
| GRUPO – PARTIDO y EQUIPO\_RIVAL – PARTIDO | 1 a N | Un grupo juega muchos partidos contra rivales del catálogo. |
| ESCENARIO – PARTIDO | 1 a 0..N | Un escenario aloja los partidos de local; los de visitante no tienen escenario. |
| INSCRIPCION – CONVOCATORIA – PARTIDO | N a M, resuelta por CONVOCATORIA | Un deportista es convocado a muchos partidos y a cada partido se convoca a muchos. |

## 4. Esquema relacional

**Convenciones:** PK = clave primaria; FK = clave foránea; UQ = restricción de unicidad. Los atributos marcados «(nulo)» son opcionales.

### 4.1 Relaciones (28 tablas)

**001 · Catálogos**

- DEPORTE (id\_deporte PK, nombre UQ)
- CATEGORIA (id\_categoria PK, nombre UQ, edad\_minima, edad\_maxima)
- PARENTESCO (id\_parentesco PK, nombre UQ, activo)
- TIPO\_ESCENARIO (id\_tipo\_escenario PK, nombre UQ, activo)
- SEDE (id\_sede PK, nombre UQ, direccion, activo)
- TIPO\_LESION (id\_tipo\_lesion PK, nombre UQ, activo)
- EPS (id\_eps PK, nombre UQ, activo)
- EQUIPO\_RIVAL (id\_equipo\_rival PK, nombre UQ, activo)

**002 · Personas y roles**

- PERSONA (id\_persona PK, tipo\_documento, num\_documento, nombres, apellidos, fecha\_nacimiento, genero, telefono (nulo), correo (nulo), direccion, fecha\_registro) · UQ (tipo\_documento, num\_documento)
- ENTRENADOR (id\_entrenador PK/FK→PERSONA, nivel\_certificacion, salario, fecha\_ingreso, activo)
- ACUDIENTE (id\_acudiente PK/FK→PERSONA, telefono\_alterno (nulo))
- ESTUDIANTE (id\_estudiante PK/FK→PERSONA, id\_eps FK→EPS (nulo), activo)
- ESTUDIANTE\_ACUDIENTE (id\_estudiante PK/FK→ESTUDIANTE, id\_acudiente PK/FK→ACUDIENTE, id\_parentesco FK→PARENTESCO) · UQ (id\_estudiante)

**003 · Oferta deportiva**

- ESCENARIO (id\_escenario PK, id\_tipo\_escenario FK→TIPO\_ESCENARIO, id\_sede FK→SEDE, nombre UQ, activo)
- GRUPO (id\_grupo PK, id\_deporte FK→DEPORTE, id\_categoria FK→CATEGORIA, id\_entrenador FK→ENTRENADOR, seccion, cupo\_maximo, activo) · UQ (id\_deporte, id\_categoria, seccion)
- HORARIO\_GRUPO (id\_horario PK, id\_grupo FK→GRUPO, id\_escenario FK→ESCENARIO, dia\_semana, hora\_inicio, hora\_finalizacion) · UQ (id\_grupo, dia\_semana, hora\_inicio) · UQ (id\_escenario, dia\_semana, hora\_inicio)

**004 · Inscripciones, becas y pagos**

- INSCRIPCION (id\_inscripcion PK, id\_estudiante FK→ESTUDIANTE, id\_grupo FK→GRUPO, fecha\_inscripcion, fecha\_finalizacion (nulo), mensualidad\_pactada, estado)
- BECA (id\_beca PK, nombre UQ, tipo\_beca, porcentaje\_descuento, descripcion (nulo), activa)
- BECA\_INSCRIPCION (id\_beca\_inscripcion PK, id\_inscripcion FK→INSCRIPCION, id\_beca FK→BECA, fecha\_inicio, fecha\_fin (nulo), estado, observaciones (nulo))
- PAGO (id\_pago PK, id\_inscripcion FK→INSCRIPCION, id\_beca\_inscripcion FK→BECA\_INSCRIPCION (nulo), periodo\_anio, periodo\_mes, valor, valor\_descuento, fecha\_vencimiento, fecha\_pago (nulo), metodo\_pago (nulo), estado) · UQ (id\_inscripcion, periodo\_anio, periodo\_mes)

**005 · Entrenamientos y asistencia**

- ENTRENAMIENTO (id\_entrenamiento PK, id\_grupo FK→GRUPO, id\_entrenador FK→ENTRENADOR, id\_escenario FK→ESCENARIO, fecha, hora\_inicio, hora\_finalizacion, estado, observaciones (nulo)) · UQ (id\_grupo, fecha, hora\_inicio)
- ASISTENCIA (id\_asistencia PK, id\_inscripcion FK→INSCRIPCION, id\_entrenamiento FK→ENTRENAMIENTO, estado\_asistencia, fecha\_registro) · UQ (id\_inscripcion, id\_entrenamiento)

**006 · Salud y seguimiento deportivo**

- CERTIFICADO\_MEDICO (id\_certificado PK, id\_estudiante FK→ESTUDIANTE, fecha\_expedicion, fecha\_vencimiento, concepto, restricciones (nulo), anulado) · UQ (id\_estudiante, fecha\_expedicion)
- LESION (id\_lesion PK, id\_estudiante FK→ESTUDIANTE, id\_entrenamiento FK→ENTRENAMIENTO (nulo), id\_tipo\_lesion FK→TIPO\_LESION, fecha\_lesion, gravedad, descripcion (nulo), fecha\_alta (nulo))
- EVALUACION\_FISICA (id\_evaluacion PK, id\_estudiante FK→ESTUDIANTE, id\_entrenador FK→ENTRENADOR, fecha\_evaluacion, peso\_kg, estatura\_cm, frecuencia\_reposo (nulo), observaciones (nulo)) · UQ (id\_estudiante, fecha\_evaluacion)

**007 · Torneos y convocatorias**

- TORNEO (id\_torneo PK, id\_deporte FK→DEPORTE, id\_categoria FK→CATEGORIA, nombre, tipo\_torneo, lugar (nulo), fecha\_inicio, fecha\_fin, estado) · UQ (nombre, fecha\_inicio)
- PARTIDO (id\_partido PK, id\_torneo FK→TORNEO, id\_grupo FK→GRUPO, id\_equipo\_rival FK→EQUIPO\_RIVAL, id\_escenario FK→ESCENARIO (nulo), fecha, hora\_inicio, hora\_finalizacion, puntos\_favor (nulo), puntos\_contra (nulo), estado) · UQ (id\_grupo, fecha, hora\_inicio)
- CONVOCATORIA (id\_convocatoria PK, id\_partido FK→PARTIDO, id\_inscripcion FK→INSCRIPCION, es\_titular, minutos\_jugados (nulo), observaciones (nulo)) · UQ (id\_partido, id\_inscripcion)

### 4.2 Claves foráneas y política de borrado

El esquema tiene **39 claves foráneas**: 23 con `RESTRICT`, 15 con `CASCADE` y 1 con `SET NULL`. La regla general es `RESTRICT`: el motor rechaza borrar un registro que otro todavía usa, de modo que el historial no se pierde por accidente. `CASCADE` se usa solo cuando el hijo no tiene sentido sin su padre. `SET NULL` se usa una vez, para conservar la lesión aunque se borre la sesión en que ocurrió.

| Tabla.columna | Referencia | ON DELETE | Por qué |
| --- | --- | --- | --- |
| entrenador.id\_entrenador | persona | CASCADE | El rol no existe sin la persona. Si la persona tiene historial (grupos, entrenamientos), otras claves en `RESTRICT` frenan el borrado. |
| acudiente.id\_acudiente | persona | CASCADE | El rol no existe sin la persona. |
| estudiante.id\_estudiante | persona | CASCADE | Igual; si hay inscripciones, `RESTRICT` frena el borrado (RN-03). |
| estudiante.id\_eps | eps | RESTRICT | Un catálogo en uso no se borra, se desactiva (RN-31). |
| estudiante\_acudiente.id\_estudiante | estudiante | CASCADE | El vínculo no tiene sentido sin el deportista. |
| estudiante\_acudiente.id\_acudiente | acudiente | CASCADE | Si se borra el acudiente, se borran solo sus vínculos. |
| estudiante\_acudiente.id\_parentesco | parentesco | RESTRICT | Catálogo en uso. |
| escenario.id\_tipo\_escenario | tipo\_escenario | RESTRICT | Catálogo en uso. |
| escenario.id\_sede | sede | RESTRICT | Catálogo en uso. |
| grupo.id\_deporte | deporte | RESTRICT | No se borra un deporte con grupos. |
| grupo.id\_categoria | categoria | RESTRICT | No se borra una categoría con grupos. |
| grupo.id\_entrenador | entrenador | RESTRICT | Un grupo siempre tiene entrenador principal; se reasigna antes de retirarlo. |
| horario\_grupo.id\_grupo | grupo | CASCADE | El horario semanal no tiene sentido sin su grupo. |
| horario\_grupo.id\_escenario | escenario | RESTRICT | No se borra un escenario con horarios. |
| inscripcion.id\_estudiante | estudiante | RESTRICT | Conserva el historial del deportista. |
| inscripcion.id\_grupo | grupo | RESTRICT | No se borra un grupo con inscripciones. |
| beca\_inscripcion.id\_inscripcion | inscripcion | CASCADE | La asignación de beca depende de la inscripción. |
| beca\_inscripcion.id\_beca | beca | RESTRICT | No se borra una beca ya otorgada (RN-30). |
| pago.id\_inscripcion | inscripcion | RESTRICT | El historial financiero nunca se borra en cadena (RN-13). |
| pago.id\_beca\_inscripcion | beca\_inscripcion | RESTRICT | Conserva con qué beca se calculó el descuento. |
| entrenamiento.id\_grupo | grupo | RESTRICT | Conserva qué grupo entrenó. |
| entrenamiento.id\_entrenador | entrenador | RESTRICT | Conserva quién dirigió la sesión. |
| entrenamiento.id\_escenario | escenario | RESTRICT | Conserva dónde se realizó. |
| asistencia.id\_inscripcion | inscripcion | CASCADE | La asistencia depende de la inscripción. |
| asistencia.id\_entrenamiento | entrenamiento | CASCADE | La asistencia depende de la sesión. |
| certificado\_medico.id\_estudiante | estudiante | CASCADE | Datos de salud que dependen del deportista. |
| lesion.id\_estudiante | estudiante | CASCADE | Igual. |
| lesion.id\_entrenamiento | entrenamiento | SET NULL | La lesión se conserva aunque se borre la sesión; el vínculo es opcional. |
| lesion.id\_tipo\_lesion | tipo\_lesion | RESTRICT | Catálogo en uso. |
| evaluacion\_fisica.id\_estudiante | estudiante | CASCADE | Datos de salud que dependen del deportista. |
| evaluacion\_fisica.id\_entrenador | entrenador | RESTRICT | Conserva quién hizo la evaluación. |
| torneo.id\_deporte | deporte | RESTRICT | No se borra un deporte con torneos. |
| torneo.id\_categoria | categoria | RESTRICT | No se borra una categoría con torneos. |
| partido.id\_torneo | torneo | CASCADE | Los partidos no tienen sentido sin su torneo. |
| partido.id\_grupo | grupo | RESTRICT | Conserva qué grupo jugó. |
| partido.id\_equipo\_rival | equipo\_rival | RESTRICT | Catálogo en uso. |
| partido.id\_escenario | escenario | RESTRICT | Conserva dónde se jugó; nulo si fue de visitante. |
| convocatoria.id\_partido | partido | CASCADE | La convocatoria no tiene sentido sin su partido. |
| convocatoria.id\_inscripcion | inscripcion | CASCADE | La convocatoria depende de la inscripción. |

## 5. Diccionario de datos

El diccionario completo está en [`documentos/Diccionario de datos club deportivo.docx`](Diccionario%20de%20datos%20club%20deportivo.docx). Describe las 28 tablas, en el mismo orden de las migraciones (001 a 007), y para cada una incluye:

- **Columnas:** nombre, tipo de dato, nulabilidad, valor por defecto y significado de negocio.
- **Restricciones:** clave primaria, claves foráneas con su política de borrado, UNIQUE y CHECK, con el nombre que tienen en el SQL.

No se copia en este documento para que exista una sola versión: si el esquema cambia, se actualiza en un único lugar.

## 6. Dónde está cada pieza del proyecto

| Pieza | Qué contiene | Archivo |
| --- | --- | --- |
| Reglas de negocio | 34 reglas vigentes (RN-01 a RN-35; la RN-12 quedó eliminada), con la restricción del SQL que cumple cada una y qué cambió respecto a la entrega 2 | `documentos/Reglas_de_negocio.md` |
| Esquema relacional | Las 28 relaciones con sus claves y la política de borrado de cada clave foránea | `documentos/Esquema relacional club deportivo.md` |
| Diccionario de datos | Columnas, tipos, nulabilidad, restricciones y significado de las 28 tablas | `documentos/Diccionario de datos club deportivo.docx` |
| Dependencias funcionales y normalización | Las dependencias funcionales de cada tabla y la verificación de 1FN, 2FN, 3FN y BCNF, con la excepción justificada del pago | `documentos/auditoria de normalizacion club deportivo.md` |
| Diagrama entidad-relación | Notación de Chen, en draw.io y PNG | `diagramas/diagrama_eer.drawio`, `diagramas/diagrama_eer.png` |
| Migraciones | Creación de las 28 tablas, en siete scripts numerados | `sql/migraciones/001_catalogos.sql` a `007_torneos.sql` |
| Datos semilla | Datos ficticios coherentes con todas las restricciones | `sql/semillas/datos_semilla.sql` |
| Pruebas | 28 sentencias que deben fallar y 5 que deben funcionar | `sql/pruebas/pruebas_errores.sql` |
| Consultas de negocio | 8 consultas con JOIN, reunión externa, GROUP BY y HAVING, y subconsulta | `sql/consultas/consultas_negocio.sql` |
| Procedimientos almacenados | `registrar_inscripcion`, `registrar_pago` y `cancelar_inscripcion` | `sql/complemento/010_procedimientos.sql` |
| Disparadores | Validación del cupo del grupo, de la edad según la categoría y protección de los pagos contra el borrado | `sql/complemento/011_disparadores.sql` |
| Transacciones | Operaciones todo o nada y prácticas de los cuatro niveles de aislamiento | `sql/complemento/012_transacciones.sql` |

## 7. Decisiones tomadas y su porqué

### 7.1 Correcciones del profesor (sustentación de la entrega 2, 29 de octubre de 2026)

En la sustentación de la entrega 2, el profesor señaló cinco puntos. Los aplicamos a todo el esquema, no solo a la columna que dio como ejemplo.

| Observación | Cómo estaba | Qué hicimos | Por qué |
| --- | --- | --- | --- |
| Activo/inactivo debe ser BOOLEAN | Columnas de texto con CHECK: 'ACTIVO'/'INACTIVO', 'ACTIVA'/'INACTIVA', 'VIGENTE'/'ANULADO' | `activo BOOLEAN` en entrenador, estudiante, escenario, grupo y catálogos; `activa` en beca; `anulado` en certificado médico. Se quitó el estado de persona | Un estado de dos valores es un sí o un no. En persona sobraba porque el estado es de cada rol: alguien puede dejar de ser entrenador y seguir siendo acudiente. En el certificado guardamos si está **anulado** y no si está **vigente**, porque la vigencia depende de la fecha de vencimiento: una columna "vigente" seguiría diciendo que sí el día después de vencer |
| Algunos RESTRICT deberían ser CASCADE | 28 de 32 claves foráneas en RESTRICT | 15 claves en CASCADE, 1 en SET NULL y 23 en RESTRICT (sección 4.2) | CASCADE donde el registro hijo no tiene sentido sin su padre (los roles sin la persona, el horario sin el grupo, la asistencia sin la inscripción). El historial sigue protegido: un CASCADE se detiene en el primer RESTRICT que encuentra, y el borrado completo se cancela |
| Los atributos de texto libre deben ser listas | Texto libre en parentesco, tipo de escenario, ubicación, tipo de lesión, EPS y rival | 6 tablas catálogo: parentesco, tipo_escenario, sede, tipo_lesion, eps y equipo_rival | El ejemplo del profesor: si la ocupación es texto libre, un usuario escribe "profe", otro "docente" y otro "profe de escuela". Con un catálogo el usuario elige de una lista, la clave foránea rechaza valores que no existen y se puede contar y filtrar sin errores. Las opciones en uso no se borran; se desactivan |
| Género de un solo carácter | `VARCHAR(10)` con 'MASCULINO', 'FEMENINO' y 'OTRO' | `CHAR(1)` con CHECK: 'M', 'F' u 'O' | Pedido por el profesor. Conservamos 'O' para que el registro quede completo. Va con CHECK y no con catálogo porque es una lista fija que no va a crecer |
| No guardar datos innecesarios | Columnas que ninguna consulta ni regla usaba, y otras que se podían calcular | Se quitaron `ocupacion`, `rh` y la entidad emisora del certificado. Se quitaron los datos calculables: estado de la lesión, estado VENCIDO del pago, fecha de ingreso al club y condición local/visitante. El nombre del grupo pasó a ser una sección | Un dato que no se usa no aporta y es un dato personal más que proteger. Un dato que se puede calcular termina contradiciendo al original: en los datos de la entrega 2 había un certificado marcado como vigente que ya estaba vencido, y un estudiante con fecha de ingreso posterior a su primera inscripción |

Otros ajustes en la misma línea:

- **EPS:** pasó de persona a estudiante (y a catálogo). Sirve para una emergencia del deportista; a entrenadores y acudientes no les hace falta.
- **Teléfono opcional:** los menores tenían copiado el teléfono de su acudiente solo porque el campo era obligatorio. Ese no era su teléfono; el contacto de un menor es su acudiente.

### 7.2 El acudiente y el parentesco: por qué existe la tabla estudiante_acudiente

Esta fue la decisión más discutida del proyecto.

1. **Entrega 2.** El parentesco era texto libre en `estudiante` (`parentesco_acudiente`), junto a la clave foránea del acudiente.
2. **Primera corrección.** Se convirtió en catálogo (tabla `parentesco`), todavía en `estudiante`.
3. **Segunda corrección.** Un integrante movió el parentesco a la tabla `acudiente`, según recordaba de la sustentación. Al revisarlo encontramos un problema: en ese modelo cada acudiente tiene **un solo** parentesco para todos sus deportistas. En los datos semilla, Sandra era madre de Isabella y tía de Emilio, y el modelo no podía representarlo. Para que los datos cuadraran, hubo que cambiarle el acudiente a Emilio, lo que mostró que el modelo no reflejaba la realidad.
4. **Decisión final.** El parentesco no es un dato del acudiente ni del estudiante: es un dato de **la relación entre los dos**. Por eso creamos la tabla intermedia `estudiante_acudiente`, que guarda cada vínculo con su propio parentesco. Así Sandra puede ser madre de una deportista y tía de otro.

Reglas de la tabla:

- **Un solo acudiente por deportista** (`UNIQUE (id_estudiante)`), porque así lo dice la RN-04. Si el club quiere registrar más de uno en el futuro, basta con quitar esa restricción.
- **Nadie es su propio acudiente** (CHECK) y **todo vínculo registra su parentesco** (NOT NULL).
- **CASCADE al borrar al acudiente:** se borran solo sus vínculos; los deportistas siguen registrados con todo su historial. Elegimos CASCADE y no RESTRICT porque un acudiente no tiene historial propio en la base (ni pagos ni inscripciones a su nombre), así que no hay nada que proteger. Si un deportista ya no necesita acudiente, se borra solo el vínculo.

### 7.3 Otras decisiones del grupo

| Decisión | Alternativas consideradas | Por qué elegimos esta |
| --- | --- | --- |
| Nivel de certificación como número (1, 2 o 3) con CHECK | Un catálogo de niveles, o códigos de texto como 'NIVEL_1' | Se escribe solo el número y se muestra como "Nivel 1" en las consultas. No justifica una tabla para tres valores fijos, y al ser número se puede comparar (por ejemplo, entrenadores de nivel 2 o más) |
| Conservar `equipo_rival` como catálogo | Dejar el rival como texto libre | Con texto libre, "Voley Caribe" y "Voleibol Caribe" serían dos rivales distintos. El catálogo permite consultar el historial contra cada rival |
| Conservar el salario del entrenador | Quitarlo, como la ocupación | La nómina (registrar cada pago de salario) está fuera del alcance, pero el salario base sirve para comparar el costo de los entrenadores con lo que se recauda en mensualidades |
| Guardar `valor` y `valor_descuento` en cada pago | Calcularlos desde la mensualidad y la beca | Es un hecho histórico deliberado: lo que se cobró ese mes no debe cambiar si después cambia la beca o la tarifa. Es la excepción documentada en la auditoría de normalización |
| Grupo identificado por deporte, categoría y sección | Guardar el nombre completo ("Fútbol Sub-12 A") | El nombre repetía el deporte y la categoría que ya están en sus claves foráneas, y nada impedía llamar "Sub-12" a un grupo de Sub-14 |
| Restricciones UNIQUE nuevas (RN-32 a RN-35) | Dejar que la aplicación lo controle | Evitan duplicados que antes se podían guardar sin error: dos sesiones del mismo grupo a la misma hora, dos grupos a la misma hora en la misma cancha, el mismo partido o el mismo certificado registrados dos veces |

### 7.4 Decisiones sobre la organización del SQL

- **Migraciones numeradas por módulo (001 a 007).** La entrega 2 tenía un solo archivo con la creación, los datos, las pruebas y las consultas mezclados; ejecutarlo completo terminaba con errores por las pruebas que fallan a propósito. Ahora el esquema, los datos semilla, las pruebas y las consultas están separados, y las migraciones reconstruyen la base desde cero.
- **La versión sustentada se conserva sin cambios** en `entrega-2/`, como historial de lo que se entregó.
- **Las pruebas que deben funcionar van entre `BEGIN` y `ROLLBACK`**, para mostrar el resultado sin modificar los datos semilla.
- **Datos semilla corregidos:** se quitó el deporte "Atletismo" (el club tiene cuatro deportes) y se corrigió una inscripción que ponía a un estudiante de 11 años en un grupo Sub-10.

## 8. Declaración de uso de inteligencia artificial

### 8.1 Cómo la usamos

Usamos un asistente de IA (Claude, de Anthropic) como un compañero con más experiencia técnica que nos ayudaba a llevar a cabo lo que el grupo decidía. La forma de trabajo fue siempre la misma:

1. **Le planteábamos el problema** con nuestro contexto: las observaciones del profesor, la guía del proyecto, el repositorio y lo que queríamos lograr.
2. **Le pedíamos opciones**, no una respuesta única. Por ejemplo, para el parentesco nos propuso dejarlo en estudiante, moverlo a acudiente o crear una tabla intermedia, con las ventajas y problemas de cada una.
3. **Discutíamos las opciones en el grupo y decidíamos.** Varias propuestas se cambiaron o se rechazaron (ver 8.3).
4. **Le indicábamos cómo implementar** lo que decidimos.
5. **Verificábamos el resultado** antes de subirlo al repositorio (ver 8.4).

### 8.2 En qué partes del proyecto

| Parte | Para qué se usó |
| --- | --- |
| Análisis de las correcciones | Revisar el esquema de la entrega 2 frente a las observaciones del profesor y encontrar otros casos del mismo tipo (estados, texto libre, datos calculables) |
| Propuesta de mejora | Organizar los cambios en un documento para que el grupo los discutiera y aprobara uno por uno |
| Migraciones, datos semilla y pruebas | Redactar el SQL de los cambios aprobados y las pruebas de cada restricción |
| Tabla `estudiante_acudiente` | Analizar el problema del parentesco y explicar por qué es un dato de la relación |
| Reglas de negocio y README | Redactar el texto actualizado de las reglas y la explicación del repositorio |
| Revisión del repositorio | Comparar lo entregado con la guía y detectar lo que faltaba |
| Uso de Git | Explicar cómo trabajar con ramas, commits y pull requests |

### 8.3 Decisiones del grupo sobre las propuestas

La IA proponía y el grupo decidía. Algunos ejemplos de propuestas que cambiamos o rechazamos:

- Propuso el nivel de certificación con códigos de texto ('NIVEL_1'); el grupo prefirió escribir solo el número.
- Recomendó no crear la tabla `equipo_rival`; el grupo decidió conservarla.
- Propuso dejar la entidad emisora del certificado como catálogo o quitarla; el grupo la quitó.
- Para borrar un acudiente con deportistas a cargo propuso RESTRICT; el grupo prefirió que se pudiera borrar sin pasos previos, y se usó CASCADE solo sobre los vínculos.
- Incluyó en las reglas de negocio una lista de reglas para triggers y una regla general sobre los borrados en cascada; el grupo quitó ambas: la primera no correspondía a lo visto en clase y la segunda no describía una regla del club.
- Varios temas que propuso (índices, vistas, roles de seguridad, respaldos) se dejaron por fuera porque no hacen parte de los temas vistos en el curso.

### 8.4 Cómo verificamos el resultado

- **Ejecución real:** todo el SQL se probó en PostgreSQL 16 sobre una base vacía, en el orden de las migraciones, antes de subirlo al repositorio. Se comprobó que se crean las 28 tablas, que los datos semilla cargan sin errores, que cada prueba de la parte 1 falla con la restricción esperada y que las de la parte 2 dan el resultado indicado.
- **Revisión en grupo:** ningún cambio al modelo se subió sin que el grupo lo aprobara.
- **Errores detectados:** la IA también se equivocó, y lo corregimos. Por ejemplo, citó en un comentario del SQL una regla de negocio con el número equivocado (RN-04) y dio un conteo incorrecto de claves foráneas en un documento. Por eso todo lo que entregamos lo revisamos contra el código.
- **Datos:** no se le entregaron datos personales reales. Todos los datos del proyecto son ficticios.

### 8.5 Responsabilidad

El grupo entiende y puede explicar cada parte entregada. La IA fue una herramienta de apoyo; las decisiones de diseño y la responsabilidad sobre el resultado son del grupo.
