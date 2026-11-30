# SanArte — Ecosistema Digital de Salud

<p align="center">
  <strong>Plataforma de gestión de antecedentes clínicos, aprendizaje y supervisión profesional</strong>
</p>

<p align="center">
  Proyecto MVP desarrollado con Python, FastAPI y PostgreSQL.
</p>

---

## 📑 Índice

- [1. Descripción del proyecto](#1-descripción-del-proyecto)
- [2. Objetivo](#2-objetivo)
- [3. Alcance del MVP](#3-alcance-del-mvp)
- [4. Roles del sistema](#4-roles-del-sistema)
- [5. Flujo general del expediente](#5-flujo-general-del-expediente)
- [6. Vinculaciones y supervisión](#6-vinculaciones-y-supervisión)
- [7. Privacidad y seguridad](#7-privacidad-y-seguridad)
- [8. Stack tecnológico](#8-stack-tecnológico)
- [9. Arquitectura](#9-arquitectura)
- [10. Modelo de datos](#10-modelo-de-datos)
- [11. Estructura del proyecto](#11-estructura-del-proyecto)
- [12. Documentación del proyecto](#12-documentación-del-proyecto)
- [13. Instalación del entorno de desarrollo](#13-instalación-del-entorno-de-desarrollo)
- [14. Configuración de la aplicación](#14-configuración-de-la-aplicación)
- [15. Roadmap de implementación](#15-roadmap-de-implementación)
- [16. Control de versiones](#16-control-de-versiones)
- [17. Criterios generales de calidad](#17-criterios-generales-de-calidad)
- [18. Consideraciones de uso](#18-consideraciones-de-uso)
- [19. Autor](#19-autor)




## 1. Descripción del proyecto

**SanArte** es un proyecto de desarrollo de un ecosistema digital orientado a la recopilación, organización y supervisión de antecedentes clínicos, integrando un modelo de aprendizaje clínico supervisado y un flujo estructurado de gestión de información de salud.

El proyecto busca establecer una plataforma donde estudiantes, profesionales de la salud y pacientes puedan participar de forma organizada en el proceso de recopilación, revisión y confirmación de antecedentes, respetando las responsabilidades de cada usuario y los controles de acceso definidos por el sistema.

SanArte se desarrolla como un **MVP (Minimum Viable Product)**, priorizando la implementación progresiva de su arquitectura, reglas de negocio, persistencia de datos, autenticación, vinculación de usuarios y gestión de expedientes.

---

## 2. Objetivo

Construir una API REST que permita:

- Gestionar usuarios según sus roles.
- Establecer vinculaciones y relaciones de supervisión.
- Facilitar la recopilación estructurada de antecedentes clínicos.
- Permitir la revisión profesional de la información recopilada.
- Facilitar que el paciente revise y confirme sus antecedentes.
- Mantener trazabilidad de las acciones y cambios relevantes.
- Aplicar mecanismos de privacidad, autorización e integridad de datos.

El sistema se desarrollará con una arquitectura modular que permita ampliar progresivamente sus funcionalidades.

---

## 3. Alcance del MVP

El alcance inicial contempla los siguientes módulos:

| Módulo | Descripción |
|---|---|
| Usuarios y roles | Registro, autenticación, identificación y gestión de usuarios. |
| Administración | Gestión administrativa de cuentas y validación de profesionales. |
| Vinculaciones | Solicitudes y relaciones permanentes entre profesionales, estudiantes y pacientes. |
| Supervisión | Organización de estudiantes bajo profesionales y pacientes asociados a estudiantes. |
| Expedientes | Creación y gestión de expedientes de antecedentes clínicos. |
| Antecedentes clínicos | Recopilación estructurada de información personal, familiar y médica. |
| Revisión | Revisión y corrección de la información por el profesional responsable. |
| Confirmación | Revisión y confirmación final de antecedentes por parte del paciente. |
| Trazabilidad | Registro de eventos relevantes y transiciones del expediente. |

---

## 4. Roles del sistema

SanArte contempla cuatro roles principales:

| Rol | Responsabilidad |
|---|---|
| **ADMINISTRADOR** | Gestión administrativa de usuarios, validación de profesionales y control del estado administrativo del sistema. |
| **PROFESIONAL** | Supervisión de estudiantes vinculados y revisión de expedientes relacionados con su ámbito de supervisión. |
| **ESTUDIANTE** | Recopilación de antecedentes de pacientes vinculados bajo supervisión profesional. |
| **PACIENTE** | Proporcionar, revisar, corregir y confirmar sus propios antecedentes clínicos. |

### Principio de acceso

Cada usuario podrá acceder únicamente a las funcionalidades y datos autorizados para su rol y sus vinculaciones dentro del sistema.

El administrador no tendrá acceso al contenido clínico de los antecedentes ni podrá aprobar, corregir o confirmar expedientes en sustitución del profesional o del paciente.

---

## 5. Flujo general del expediente

El expediente de antecedentes contempla una máquina de estados de cinco fases:

```mermaid
flowchart TD
    A["vacío"] --> B["en_progreso"]
    B --> C["en_revision"]
    C --> D["aprobado"]
    D --> E["confirmado"]

    C --> F["Correcciones"]
    F --> B

    D --> F
```

| Estado | Descripción |
|---|---|
| `vacio` | Expediente creado, aún no iniciado por el estudiante. |
| `en_progreso` | Recopilación o modificación de antecedentes (el estudiante inicia el expediente de forma manual). |
| `en_revision` | Información enviada para revisión profesional. |
| `aprobado` | Antecedentes revisados y aprobados por el profesional. |
| `confirmado` | Información revisada y confirmada por el paciente. |

Las transiciones estarán restringidas por las reglas de negocio y las responsabilidades de cada rol.

Las correcciones solicitadas provocarán el retorno del expediente a `en_progreso`, requiriendo nuevamente el proceso de revisión y aprobación antes de la confirmación final del paciente.

---

## 6. Vinculaciones y supervisión

El modelo contempla relaciones explícitas entre usuarios:

```mermaid
flowchart TD
    P["PROFESIONAL"] --> E1["ESTUDIANTE"]
    E1 --> PA1["PACIENTE"]
    E1 --> PA2["PACIENTE"]
    E2["ESTUDIANTE"] --> PA3["PACIENTE"]
    P --> E2
```

Las vinculaciones permitirán:

- Relacionar profesionales con estudiantes.
- Relacionar estudiantes con pacientes.
- Gestionar solicitudes de vinculación.
- Controlar las relaciones activas.
- Restringir el acceso a pacientes según las asignaciones.
- Aplicar reglas de inactivación y reactivación de cuentas.

Los identificadores SanArte funcionarán como mecanismos para iniciar solicitudes de vinculación, pero no sustituirán los mecanismos de autorización del sistema.

---

## 7. Privacidad y seguridad

La privacidad de la información constituye uno de los principios centrales del proyecto.

SanArte contempla:

- Autenticación de usuarios.
- Autorización basada en roles.
- Control de acceso basado en vinculaciones.
- Protección de información personal y clínica.
- Hashing de contraseñas.
- Autenticación mediante tokens JWT.
- Variables de entorno para configuración y secretos.
- Registro de acciones relevantes.
- Inactivación lógica de cuentas.
- Restricciones para impedir accesos no autorizados.
- Separación entre gestión administrativa y acceso clínico.

La implementación de estos controles se realizará progresivamente y deberá verificarse mediante pruebas.

---

## 8. Stack tecnológico

### Backend

| Tecnología | Función |
|---|---|
| Python 3.12+ | Lenguaje de programación. |
| FastAPI | Framework para el desarrollo de la API REST. |
| Uvicorn | Servidor ASGI. |
| SQLAlchemy 2 | ORM y gestión de modelos relacionales. |
| Alembic | Control de versiones y migraciones de base de datos. |
| Pydantic v2 | Validación y serialización de datos. |
| Pydantic Settings | Configuración mediante variables de entorno. |
| Passlib + bcrypt | Hash y verificación de contraseñas. |
| PyJWT | Emisión y verificación de tokens JWT. |

### Base de datos

| Tecnología | Función |
|---|---|
| PostgreSQL 16+ | Sistema gestor de base de datos relacional. |
| asyncpg | Driver asíncrono de PostgreSQL para SQLAlchemy. |
| Alembic | Migraciones y control del esquema. |
| psql | Administración y verificación desde terminal. |

### Frontend — integración prevista

| Tecnología | Función |
|---|---|
| React 18+ | Construcción de la interfaz de usuario. |
| Vite | Servidor de desarrollo y herramienta de construcción. |

### Pruebas y calidad

| Tecnología | Función |
|---|---|
| pytest | Pruebas automatizadas. |
| HTTPX | Pruebas y solicitudes HTTP. |
| Ruff | Análisis y calidad de código Python. |

### Herramientas de desarrollo

- Git
- GitHub
- Visual Studio Code
- Linux
- Entorno virtual Python (`venv`)

---

## 9. Arquitectura

SanArte adopta una arquitectura modular organizada por responsabilidades.

```mermaid
flowchart TD
    U["Cliente / Interfaz Web"] --> API["API REST · FastAPI"]

    API --> AUTH["Autenticación y autorización"]
    API --> USERS["Usuarios y roles"]
    API --> LINK["Vinculaciones"]
    API --> EXP["Expedientes"]
    API --> ANT["Antecedentes"]

    AUTH --> CORE["Core y configuración"]
    USERS --> SERVICES["Servicios de aplicación"]
    LINK --> SERVICES
    EXP --> SERVICES
    ANT --> SERVICES

    SERVICES --> ORM["SQLAlchemy"]
    ORM --> DB["PostgreSQL"]

    MIG["Alembic"] --> DB
```

### Principales responsabilidades

- **API:** recepción y procesamiento de solicitudes HTTP.
- **Core:** configuración, seguridad y componentes centrales.
- **Schemas:** validación y estructura de datos de entrada y salida.
- **Services:** lógica de negocio.
- **Models:** representación de entidades persistentes.
- **Database:** conexión, sesiones y acceso a datos.
- **Migrations:** evolución controlada de la estructura de la base de datos.
- **Tests:** verificación de comportamiento y criterios de aceptación.

La arquitectura busca mantener separadas las responsabilidades para facilitar el mantenimiento, las pruebas y la evolución del proyecto.

---

## 10. Modelo de datos

El modelo relacional de SanArte se encuentra documentado y contempla **22 tablas**, diseñadas para representar usuarios, perfiles, vinculaciones, expedientes y antecedentes clínicos.

El diseño contempla:

- Claves primarias UUID.
- Claves foráneas.
- Integridad referencial.
- Restricciones de unicidad.
- Índices.
- Restricciones de dominio.
- Relaciones uno a uno, uno a muchos y muchos a muchos cuando corresponda.
- Normalización de listas y registros dependientes.

### Convenciones de nomenclatura

| Elemento | Convención | Ejemplo |
|---|---|---|
| Entidades | PascalCase singular | `Paciente` |
| Tablas | snake_case plural | `usuarios` |
| Columnas | snake_case en español | `primer_nombre` |
| Claves primarias | `id` | `id` |
| Claves foráneas | Entidad referenciada + `_id` | `usuario_id` |

La documentación del modelo de datos se encuentra en la carpeta `src/Docu/`.

---

## 11. Estructura del proyecto

```text
SanArte/
│
├── .env
├── .env.example
├── .gitignore
├── requirements.txt
│
└── src/
    │
    ├── Docu/
    │   ├── 00.0_stack-tecnologico.md
    │   ├── 01.0_requerimientos-funcionales.md
    │   ├── 02.0_reglas de negocio.md
    │   ├── 03.0_entidades y atributos.md
    │   ├── 03.1_formulario-antecedentes.md
    │   ├── 04.0_diagrama-entidad-relacion.md
    │   ├── 05.0_modelo relacional.md
    │   ├── 06.0_normalizacion.md
    │   ├── 07.0_arquitectura-sistema.md
    │   ├── 08.0_implementacion.md
    │   └── 09.0_auditoria.md
    │
    └── backend/
        └── app/
            ├── __init__.py
            └── core/
                ├── __init__.py
                └── config.py
```

> La estructura mostrada representa el estado inicial de la implementación y evolucionará conforme se desarrollen los módulos.

---

## 12. Documentación del proyecto

La documentación técnica y funcional se encuentra en `src/Docu/`.

| Documento | Descripción |
|---|---|
| `00.0_stack-tecnologico.md` | Tecnologías seleccionadas y configuración del entorno. |
| `01.0_requerimientos-funcionales.md` | Requerimientos y alcance funcional. |
| `02.0_reglas de negocio.md` | Reglas que determinan el comportamiento del sistema. |
| `03.0_entidades y atributos.md` | Entidades y estructura de datos. |
| `03.1_formulario-antecedentes.md` | Diseño del formulario clínico de antecedentes. |
| `04.0_diagrama-entidad-relacion.md` | Relaciones y cardinalidades del modelo conceptual. |
| `05.0_modelo relacional.md` | Tablas, claves, atributos y restricciones. |
| `06.0_normalizacion.md` | Análisis de normalización. |
| `07.0_arquitectura-sistema.md` | Arquitectura, componentes y responsabilidades. |
| `08.0_implementacion.md` | Guía progresiva de implementación. |
| `09.0_auditoria.md` | Control y seguimiento del avance. |

---

## 13. Instalación del entorno de desarrollo

### Requisitos previos

- Python 3.12+
- Git
- PostgreSQL 16+ (para las etapas de persistencia)
- Linux, macOS o Windows con un entorno compatible

### 1. Clonar el repositorio

```bash
git clone https://github.com/DocGus/4Geeks_MVP_Eco-Salud.git
```

### 2. Acceder al proyecto

```bash
cd 4Geeks_MVP_Eco-Salud
```

### 3. Crear un entorno virtual

```bash
python3 -m venv .venv
```

### 4. Activar el entorno virtual

En Linux o macOS:

```bash
source .venv/bin/activate
```

### 5. Instalar dependencias

```bash
python -m pip install -r requirements.txt
```

### 6. Configurar variables de entorno

Crear el archivo `.env` a partir de la plantilla:

```bash
cp .env.example .env
```

Editar `.env` y configurar los valores locales correspondientes.

Ejemplo de estructura:

```dotenv
DATABASE_URL=postgresql://usuario:contraseña@localhost:5432/sanarte_dev

SECRET_KEY=replace_with_a_secure_secret_key

ALGORITHM=HS256
```

> El archivo `.env` contiene información local y no debe subirse al repositorio. Utilizar `.env.example` como plantilla de configuración.

---

## 14. Configuración de la aplicación

SanArte utiliza Pydantic Settings para centralizar y validar la configuración mediante variables de entorno.

Actualmente, la configuración contempla:

| Variable | Descripción |
|---|---|
| `DATABASE_URL` | Dirección de conexión a PostgreSQL; debe usar el esquema `postgresql+asyncpg://`. |
| `SECRET_KEY` | Clave secreta propia para firmar tokens; no puede estar vacía ni ser el valor de ejemplo. |
| `ALGORITHM` | Algoritmo de firma del token (`HS256`). |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Vigencia del token de acceso en minutos (120). |

La configuración se encuentra en:

```text
src/backend/app/core/config.py
```

El archivo `.env` se localiza en la raíz del proyecto, sin importar el directorio de ejecución. Para verificar la carga de la configuración sin imprimir credenciales:

```bash
PYTHONPATH=src/backend python -c "from app.core.config import settings; print('Configuración cargada correctamente'); print('ACCESS_TOKEN_EXPIRE_MINUTES:', settings.ACCESS_TOKEN_EXPIRE_MINUTES); print('ALGORITHM:', settings.ALGORITHM)"
```

Para ejecutar las pruebas de la configuración, desde `src/backend`:

```bash
python -m pytest -q
```

Esta comprobación valida la carga de la configuración sin imprimir credenciales.

> La API se encuentra en fase de implementación. Los comandos de ejecución del servidor y los endpoints estarán disponibles conforme se completen sus respectivas etapas.

---

## 15. Roadmap de implementación

El desarrollo se organiza en ocho etapas progresivas.

| Etapa | Módulo | Estado |
|:---:|---|---|
| 1 | Entorno Python, configuración y dependencias | ✅ Completada |
| 2 | Modelos ORM, Alembic y PostgreSQL | ⚪ Pendiente |
| 3 | Servidor FastAPI, middleware y errores | ⚪ Pendiente |
| 4 | Autenticación JWT, usuarios y administrador | ⚪ Pendiente |
| 5 | Vinculaciones jerárquicas permanentes | ⚪ Pendiente |
| 6 | Expediente clínico y máquina de estados | ⚪ Pendiente |
| 7 | Formulario clínico de antecedentes | ⚪ Pendiente |
| 8 | Pruebas automatizadas, integración y entrega | ⚪ Pendiente |

El progreso se registra en el documento:

```text
src/Docu/09.0_auditoria.md
```

Cada tarea se distingue entre:

- **Implementado:** el código o configuración correspondiente existe.
- **Verificado:** el comportamiento ha sido comprobado mediante comandos o pruebas.
- **Pendiente:** la actividad todavía no se ha completado.

---

## 16. Control de versiones

SanArte utiliza Git para registrar la evolución del proyecto.

### Ramas principales

| Rama | Propósito |
|---|---|
| `main` | Rama principal y versión estable. |
| `feature/*` | Desarrollo de funcionalidades y cambios específicos. |

### Flujo de trabajo

```mermaid
flowchart TD
    A["main"] --> B["Crear feature"]
    B --> C["Desarrollar"]
    C --> D["git add"]
    D --> E["git commit"]
    E --> F["git push"]
    F --> G["Pull Request"]
    G --> H["Revisión"]
    H --> I["Merge a main"]
```

### Conventional Commits

Se utilizará una convención de mensajes de commit:

| Tipo | Uso |
|---|---|
| `feat:` | Nueva funcionalidad. |
| `fix:` | Corrección de errores. |
| `docs:` | Documentación. |
| `refactor:` | Reestructuración de código. |
| `test:` | Pruebas. |
| `chore:` | Mantenimiento. |
| `style:` | Formato y estilo. |
| `perf:` | Optimización de rendimiento. |
| `build:` | Dependencias y construcción. |
| `ci:` | Automatización e integración continua. |

Los mensajes se redactarán en español, de forma breve, descriptiva y en presente.

Ejemplo:

```bash
git commit -m "feat: implementa modelo de usuarios"
```

---

## 17. Criterios generales de calidad

Durante el desarrollo se buscará:

- Mantener coherencia entre requerimientos, reglas de negocio y código.
- Utilizar nombres descriptivos en español.
- Separar responsabilidades entre módulos.
- Evitar lógica de negocio dentro de los endpoints.
- Mantener la integridad de los datos.
- Validar entradas y salidas.
- Aplicar controles de acceso.
- Utilizar migraciones para los cambios de base de datos.
- Documentar decisiones técnicas.
- Probar las funcionalidades antes de considerarlas verificadas.
- Diferenciar funcionalidades planificadas de funcionalidades implementadas.
- Mantener actualizada la documentación conforme evoluciona el sistema.

---

## 18. Consideraciones de uso

SanArte es un proyecto en desarrollo con fines de construcción, aprendizaje, organización y gestión estructurada de antecedentes clínicos.

El MVP no debe considerarse un sistema clínico de producción ni sustituye la valoración, diagnóstico, tratamiento o criterio de un profesional de la salud.

Las funcionalidades, mecanismos de seguridad y controles de privacidad descritos en la documentación se implementarán y verificarán progresivamente. Su presencia en el diseño no implica que todos se encuentren actualmente operativos.

---

## 19. Autor

**Gustavo Andrés Santoyo Benavides**

Proyecto de desarrollo Full Stack.

---

<p align="center">
  <strong>SanArte — Tecnología, aprendizaje y organización de la información en salud.</strong>
</p>
