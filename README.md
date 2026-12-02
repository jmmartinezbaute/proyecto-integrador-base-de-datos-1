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
| `sql/` | **Versión vigente del SQL** (28 tablas, con las correcciones de la entrega 2), separada en migraciones numeradas. Ver [`sql/README.md`](sql/README.md) |
| `documentos/` | Documentación del proyecto: reglas de negocio, esquema relacional, diccionario de datos y la entrega 1 |
| `diagramas/` | Diagrama entidad-relación extendido (EER), en draw.io y PNG |
| `entrega-2/` | Lo que se sustentó en la entrega 2 (PDF y script SQL). Se conserva sin cambios como historial |

---

## ▶️ Cómo Ejecutar el SQL

Requisito: **PostgreSQL 16**. Sobre una base de datos vacía, ejecutar en este orden:

1. `sql/migraciones/001_catalogos.sql` a `sql/migraciones/007_torneos.sql`, en orden numérico.
2. `sql/semillas/datos_semilla.sql` (datos ficticios para probar).
3. `sql/pruebas/pruebas_errores.sql`, una prueba a la vez: las de la parte 1 deben fallar y las de la parte 2 deben funcionar.

Para volver a empezar desde cero se ejecuta `sql/reiniciar.sql`, que borra todas las tablas.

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

