# proyecto-integrador-base-de-datos-1
# Sistema de Gestión Deportiva - Club Deportivo 300%

##  Descripción del Proyecto
Este repositorio contiene el diseño, modelado, reglas de negocio y documentación del esquema relacional de base de datos en **PostgreSQL 16** para la gestión administrativa, operacional, de salud y deportiva del **Club Deportivo 300%**.

La institución está enfocada en la formación integral y el desarrollo competitivo de niños y jóvenes entre los **6 y 20 años**. Actualmente, administra una población activa de aproximadamente **300 deportistas** distribuidos en **7 categorías** (desde Sub-8 hasta Sub-20) a través de **4 disciplinas deportivas** (Fútbol, Básquetbol, Voleibol y Tenis).

El sistema centraliza:
- La información general de personas (estudiantes, entrenadores y acudientes) sin duplicidad de datos.
- La programación semanal de grupos en los **4 escenarios/canchas de entrenamiento** y el control de sesiones a cargo de **8 entrenadores certificados**.
- El control de recaudos, mensualidades, inscripciones, **becas y descuentos** gestionados por el área administrativa.
- **Seguimiento de salud deportiva:** Certificados médicos, lesiones y evaluaciones físicas periódicas.
- **Gestión de torneos:** Partidos, marcadores, localía/visitante y convocatorias.

---

## 🗂️ Estructura del Repositorio

| Carpeta / archivo | Contenido |
|-------------------|-----------|
| `sql/` | **Versión vigente del SQL** (28 tablas, con las correcciones de la entrega 2), separada en migraciones numeradas, más las consultas, los procedimientos, los disparadores, las transacciones y el script de sustentación. Ver [`sql/README.md`](sql/README.md) |
| `documentos/` | Documentación del proyecto: documentación final en formato IEEE (PDF), reglas de negocio, esquema relacional, diccionario de datos, auditoría de normalización y la entrega 1 |
| `diagramas/` | Diagrama entidad-relación extendido (EER), en draw.io y PNG |
| `entrega-2/` | Lo que se sustentó en la entrega 2 (PDF y script SQL). Se conserva sin cambios como historial |

---

## ▶️ Cómo Ejecutar el SQL

Requisito: **PostgreSQL 16**. Sobre una base de datos vacía, ejecutar en este orden:

1. `sql/migraciones/001_catalogos.sql` a `sql/migraciones/007_torneos.sql`, en orden numérico.
2. `sql/semillas/datos_semilla.sql` (datos ficticios para probar).
3. `sql/pruebas/pruebas_errores.sql`, una prueba a la vez: las de la parte 1 deben fallar y las de la parte 2 deben funcionar.
4. `sql/consultas/consultas_negocio.sql` (8 consultas de negocio con JOIN).
5. `sql/complemento/010_procedimientos.sql` y `sql/complemento/011_disparadores.sql` (crea también la tabla auxiliar `bitacora_pago`).
6. `sql/complemento/012_transacciones.sql`: la parte A (tres transacciones) corre completa y cambia los datos semilla, así que se ejecuta una sola vez; las partes B, C y D están comentadas y se ejecutan bloque por bloque.

Para la demostración en vivo, `sql/sustentacion.sql` reúne todo lo anterior en un solo archivo, con las pruebas de cada tema.

Para volver a empezar desde cero se ejecuta `sql/reiniciar.sql`, que borra todo lo que crea el proyecto: disparadores, procedimientos, la bitácora y las 28 tablas.

---

## 📌 Entrega Final: Dónde Está Cada Punto

| Tema | Archivo |
|------|---------|
| Consultas con JOIN | [`sql/consultas/consultas_negocio.sql`](sql/consultas/consultas_negocio.sql): 8 consultas con su pregunta del negocio (de varias tablas, externas con LEFT JOIN y con condición en el `ON`) |
| Dependencias funcionales y normalización | [`documentos/auditoria de normalizacion club deportivo.md`](documentos/auditoria%20de%20normalizacion%20club%20deportivo.md): clave y DF de cada tabla; 27 en BCNF y `pago` en 3FN, con el porqué |
| Procedimientos almacenados | [`sql/complemento/010_procedimientos.sql`](sql/complemento/010_procedimientos.sql): `registrar_inscripcion`, `registrar_pago` y `cancelar_inscripcion` |
| Disparadores | [`sql/complemento/011_disparadores.sql`](sql/complemento/011_disparadores.sql): tres BEFORE (cupo, edad y protección de pagos) y un AFTER (bitácora de pagos), con su justificación |
| Transacciones y niveles de aislamiento | [`sql/complemento/012_transacciones.sql`](sql/complemento/012_transacciones.sql): COMMIT, ROLLBACK, ROLLBACK TO SAVEPOINT, qué pasa si una sentencia falla y los cuatro niveles de aislamiento |
| Demostración | [`sql/sustentacion.sql`](sql/sustentacion.sql) |
| Documentación y declaración de IA | [`documentos/Documentacion_final_IEEE.pdf`](documentos/Documentacion_final_IEEE.pdf) |

---

## 📋 Reglas de Negocio

Las reglas de negocio vigentes, con la restricción del SQL que cumple cada una y lo que cambió respecto a la entrega 2, están en [`documentos/Reglas_de_negocio.md`](documentos/Reglas_de_negocio.md).

---

## 🔗 Enlace al Repositorio
- **GitHub:** [https://github.com/jmmartinezbaute/proyecto-integrador-base-de-datos-1.git](https://github.com/jmmartinezbaute/proyecto-integrador-base-de-datos-1.git)

---

## 👥 Integrantes del Proyecto

| Nombre Completo |
|-----------------|
| Jesús Manuel Martínez Baute |
| Jahdiel David Torres Castro |
| Sergio Luis Rodríguez Galindo |
| Huber Daniel Herrera Mendoza |
| Omar David Agamez Perez |
| Samuel Angulo Meza |

---

## 🎓 Información Académica

- **Institución:** Universidad Popular del Cesar (Valledupar, Cesar)
- **Programa:** Ingeniería de Sistemas
- **Asignatura:** Base de Datos I
- **Docente:** Yair Vargas
- **Año:** 2026 | **Versión:** 2.1 (Entrega II ampliación con salud, torneos y becas)

---

