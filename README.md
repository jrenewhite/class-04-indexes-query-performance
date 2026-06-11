# Clase 04 - Índices y performance de consultas

Repositorio student-facing de la cuarta sesión de **Sistemas Avanzados de Bases de Datos**.

## Objetivo de la clase

En esta sesión vamos a trabajar una idea muy importante:

**una consulta puede ser correcta y aun así ser ineficiente.**

La clase conecta:

- consultas críticas del negocio
- plan de ejecución
- `EXPLAIN` y `EXPLAIN ANALYZE`
- índices
- evidencia before / after
- tradeoffs

Usaremos un escenario común de **ventas y pedidos** con suficiente volumen para notar diferencias reales.

## Qué incluye este repo

- `slides/session.pdf`: material publicado para alumnos
- `demo/`: escenario, dataset y recorrido guiado
- `activities/`: dos actividades de clase y una actividad de casa
- `scripts/`: validación pública y utilidades del entorno
- `docs/evaluation-check.md`: cómo se conectan resultados, procedimiento y pregunta oral
- `diagrams/`: diagramas de apoyo

## Quick Start para Windows

La forma recomendada es usar **VS Code + Dev Containers + Docker Desktop**.

### Prerrequisitos

- Docker Desktop abierto
- VS Code
- extensión `Dev Containers`
- Git

### Flujo recomendado

1. Clona el repositorio.
2. Ábrelo en VS Code.
3. Ejecuta `Dev Containers: Reopen in Container`.
4. Espera a que arranquen `postgres`, `workspace` y `adminer`.
5. Abre una terminal dentro del devcontainer.
6. Si limpiaste la pantalla, corre `connection-info`.
7. Lee `demo/walkthrough.md`.
8. Completa en este orden:
   - `class-activity-01`
   - `class-activity-02`
   - `home-activity`
9. Valida con `check class-activity-01`, `check class-activity-02`, `check home-activity` o `check all`.

## Extensiones útiles dentro del devcontainer

El devcontainer instala:

- PostgreSQL Client
- Rainbow CSV
- PowerShell
- Markdown All in One
- Docker

## Comandos recomendados dentro del devcontainer

```bash
connection-info
check class-activity-01
check class-activity-02
check home-activity
check all
```

Dentro del devcontainer normalmente no necesitas `up`.

## Comandos útiles fuera del devcontainer

Bash:

```bash
./scripts/session.sh up
./scripts/session.sh reset
./scripts/session.sh seed
./scripts/session.sh psql
./scripts/session.sh test
./scripts/run-activity.sh class-activity-01
./scripts/run-activity.sh class-activity-02
./scripts/run-activity.sh home-activity
./scripts/run-all.sh
```

PowerShell:

```powershell
.\scripts\session.ps1 up
.\scripts\session.ps1 reset
.\scripts\session.ps1 seed
.\scripts\session.ps1 psql
.\scripts\session.ps1 test
.\scripts\run-activity.ps1 class-activity-01
.\scripts\run-activity.ps1 class-activity-02
.\scripts\run-activity.ps1 home-activity
.\scripts\run-all.ps1
```

## Datos de conexión

PostgreSQL corre con:

- usuario: `developer`
- password: `developer`
- base de datos: `advanced_databases`

Dentro del devcontainer:

- host: `postgres`
- port: `5432`

Desde Windows o desde cualquier cliente fuera del contenedor:

- host: `localhost`
- port: `5432`

## Cliente web opcional

Si la extensión de PostgreSQL no conecta, usa Adminer:

- URL: `http://localhost:8080`
- sistema: `PostgreSQL`
- servidor: `postgres`
- usuario: `developer`
- password: `developer`
- base de datos: `advanced_databases`

## Qué archivos debes editar

- `activities/class-activity-01/submission.sql`
- `activities/class-activity-01/REPORT.md`
- `activities/class-activity-02/submission.sql`
- `activities/class-activity-02/REPORT.md`
- `activities/home-activity/submission.sql`
- `activities/home-activity/REPORT.md`

## Qué entregar

Para cada actividad:

- `submission.sql`
- `REPORT.md`

La validación pública también genera evidencia en:

- `activities/class-activity-01/actual/output.txt`
- `activities/class-activity-02/actual/before.txt`
- `activities/class-activity-02/actual/after.txt`
- `activities/home-activity/actual/before.txt`
- `activities/home-activity/actual/after.txt`

## Cómo funciona la evaluación de actividades

Cada actividad evaluada usa:

- Resultados: 4 puntos
- Procedimiento: 2 puntos
- Pregunta oral: 2 puntos
- Total: 8 puntos

En Clase 04, **resultados** significa que tu entrega:

- existe
- corre dentro del entorno esperado
- genera evidencia before / after cuando aplica
- pasa la validación pública

## Qué valida el script

El script revisa cosas formales, por ejemplo:

- que exista `submission.sql`
- que exista `REPORT.md`
- que no estén vacíos
- que `submission.sql` incluya `EXPLAIN` cuando aplica
- que exista `CREATE INDEX` donde corresponde
- que se generen salidas before / after
- que el reporte mencione el cambio observado y el tradeoff

## Qué no valida el script

El script no decide si tu índice es la mejor decisión posible.

No valida automáticamente:

- si tu índice es el más elegante
- si había otra columna mejor
- si tu interpretación del plan es la más profunda

Eso lo revisa el instructor.

## Flujo recomendado de trabajo

1. Lee `slides/session.pdf`.
2. Lee `demo/walkthrough.md`.
3. Corre la demo guiada.
4. Completa `class-activity-01`.
5. Completa `class-activity-02`.
6. Completa `home-activity`.
7. Valida todo con `check all`.

## Proyecto final en esta clase

En Clase 04 conectaremos índices con los **5 casos asignados**:

- MercadoMax
- CaféNube
- FleetGo
- TaskHive
- Webflix

La idea no es resolverlos todavía, sino aprender qué tipo de consultas críticas podrían aparecer y por qué performance importa.

## Troubleshooting

### No veo datos de conexión en la terminal

Corre:

```bash
connection-info
```

### La extensión de PostgreSQL no conecta

Usa Adminer en `http://localhost:8080`.

### El script marca error en `CREATE INDEX`

Revisa que realmente exista un `CREATE INDEX` en `submission.sql`.

### El stack no arranca

- confirma que Docker Desktop esté abierto
- revisa si el puerto `5432` ya está ocupado por otro stack
- prueba `./scripts/session.sh reset`

## IA responsable

La IA puede ayudarte a pensar, ordenar ideas o revisar redacción.

Pero sigue siendo tu responsabilidad:

- decidir qué columna candidatear
- leer la evidencia del plan
- justificar por qué un índice ayuda o no ayuda
- nombrar el tradeoff
- responder preguntas orales
