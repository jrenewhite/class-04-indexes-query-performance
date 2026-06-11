# Scripts

Estos scripts ayudan a levantar el entorno y validar actividades.

## Dentro del devcontainer

Lo normal es usar:

```bash
connection-info
check class-activity-01
check class-activity-02
check home-activity
check all
```

## Fuera del devcontainer

Bash:

```bash
./scripts/session.sh up
./scripts/session.sh reset
./scripts/session.sh seed
./scripts/session.sh psql
./scripts/session.sh test
```

PowerShell:

```powershell
.\scripts\session.ps1 up
.\scripts\session.ps1 reset
.\scripts\session.ps1 seed
.\scripts\session.ps1 psql
.\scripts\session.ps1 test
```

## Qué valida `run-activity`

### `class-activity-01`

- existe `submission.sql`
- existe `REPORT.md`
- `submission.sql` incluye `EXPLAIN`
- se genera `actual/output.txt`
- el reporte menciona plan, scan o costo

### `class-activity-02`

- existe `CREATE INDEX`
- existen `actual/before.txt` y `actual/after.txt`
- `REPORT.md` menciona cambio observado y tradeoff

### `home-activity`

- existe al menos un `CREATE INDEX`
- existen `actual/before.txt` y `actual/after.txt`
- `REPORT.md` menciona evidencia y tradeoff
