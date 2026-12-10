# SQL – Versión 2 (corregida)

Esquema del Club Deportivo 300% con las correcciones de la entrega 2: 28 tablas (21 originales + 6 catálogos + estudiante_acudiente), más la tabla auxiliar `bitacora_pago` del disparador AFTER. Todo se probó en PostgreSQL 16 sobre una base vacía, en el orden de abajo.

La versión que se sustentó en la entrega 2 se conserva sin cambios en `entrega-2/proyecto_integrador_entrega2.sql`.

## Orden de ejecución

Sobre una base vacía, en este orden:

| # | Archivo | Contenido |
|---|---------|-----------|
| 1 | `migraciones/001_catalogos.sql` | deporte, categoria, parentesco, tipo_escenario, sede, tipo_lesion, eps, equipo_rival |
| 2 | `migraciones/002_personas.sql` | persona, entrenador, acudiente, estudiante, estudiante_acudiente |
| 3 | `migraciones/003_oferta_deportiva.sql` | escenario, grupo, horario_grupo |
| 4 | `migraciones/004_inscripciones_pagos.sql` | inscripcion, beca, beca_inscripcion, pago |
| 5 | `migraciones/005_entrenamientos.sql` | entrenamiento, asistencia |
| 6 | `migraciones/006_salud.sql` | certificado_medico, lesion, evaluacion_fisica |
| 7 | `migraciones/007_torneos.sql` | torneo, partido, convocatoria |
| 8 | `semillas/datos_semilla.sql` | Datos ficticios para probar |
| 9 | `pruebas/pruebas_errores.sql` | Pruebas de las restricciones: 28 deben fallar (ejecutar una por una) y 5 deben funcionar |
| 10 | `consultas/consultas_negocio.sql` | Banco de 8 consultas de negocio con JOIN |
| 11 | `complemento/010_procedimientos.sql` | Procedimientos almacenados (`registrar_inscripcion`, `registrar_pago`, `cancelar_inscripcion`) |
| 12 | `complemento/011_disparadores.sql` | Disparadores BEFORE de cupo, edad deportiva y protección de pagos; disparador AFTER que llena la tabla auxiliar `bitacora_pago` |
| 13 | `complemento/012_transacciones.sql` | Parte A: tres transacciones (COMMIT, ROLLBACK y ROLLBACK TO SAVEPOINT); corre completa y cambia los datos semilla, así que se ejecuta una sola vez. Partes B a D (comentadas): qué pasa si una sentencia falla, errores de procedimientos y disparadores, y niveles de aislamiento con dos sesiones |

`sustentacion.sql` reúne los pasos 1 a 13 en un solo archivo para la demostración en pgAdmin, con pruebas en vivo de procedimientos y disparadores. Las instrucciones de uso están al inicio del archivo.

Para volver a empezar desde cero: `reiniciar.sql`. Borra, en orden inverso, todo lo que crea el proyecto: disparadores y sus funciones, procedimientos, `bitacora_pago` y las 28 tablas. Se puede ejecutar también sobre una base vacía.

## Principales cambios respecto a la entrega 2

- Estados de dos valores como `BOOLEAN` (`activo`, `activa`, `anulado`).
- Algunas claves foráneas pasan de `RESTRICT` a `CASCADE`, y `lesion → entrenamiento` a `SET NULL`.
- Texto libre reemplazado por 6 tablas catálogo: parentesco, tipo de escenario, sede, tipo de lesión, EPS y equipo rival.
- El vínculo deportista–acudiente pasa a la tabla `estudiante_acudiente`, que guarda el parentesco de cada vínculo (una persona puede ser madre de un deportista y tía de otro). Cada deportista tiene un solo acudiente principal (RN-04); si se borra el acudiente, se borran solo sus vínculos.
- Género en un carácter (`M`, `F`, `O`); nivel de certificación como número del 1 al 3.
- Se quitan datos que no se usan (estado de persona, RH, ocupación, entidad emisora) y los que se pueden calcular (estado de la lesión, pago vencido, fecha de ingreso al club, condición local/visitante, nombre del grupo).
- Nuevas restricciones `UNIQUE` contra registros duplicados.
- `CHECK` escritos con `IN` y `BETWEEN`.
