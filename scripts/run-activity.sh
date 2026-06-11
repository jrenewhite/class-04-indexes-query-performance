#!/usr/bin/env bash
set -euo pipefail

if [[ -n ${SCRIPT_PATH-} ]]; then
  script_source="$SCRIPT_PATH"
elif [[ -n ${BASH_SOURCE[0]-} ]]; then
  script_source="${BASH_SOURCE[0]}"
else
  script_source="$0"
fi
script_dir="$(cd "$(dirname "$script_source")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
compose_file="$repo_root/docker-compose.yml"
database_url="${DATABASE_URL:-postgresql://developer:developer@postgres:5432/advanced_databases}"

usage() {
  echo "Uso: $(basename "$0") <activity-name>" >&2
  exit 1
}

activity_name="${1:-}"
[[ -n "$activity_name" ]] || usage

activity_dir="$repo_root/activities/$activity_name"
submission_sql="$activity_dir/submission.sql"
report_md="$activity_dir/REPORT.md"
actual_dir="$activity_dir/actual"
output_txt="$actual_dir/output.txt"
before_txt="$actual_dir/before.txt"
after_txt="$actual_dir/after.txt"
reset_sql="$activity_dir/tests/public/reset.sql"
query_sql="$activity_dir/tests/public/query.sql"

if [[ ! -d "$activity_dir" ]]; then
  echo "ERROR: no existe la actividad '$activity_name'." >&2
  exit 1
fi

require_file() {
  local path="$1"
  if [[ ! -f "$path" ]]; then
    echo "ERROR: falta '$path'." >&2
    exit 1
  fi
}

require_nonempty() {
  local path="$1"
  if [[ ! -s "$path" ]]; then
    echo "ERROR: '$path' esta vacio." >&2
    exit 1
  fi
}

psql_stream() {
  local sql_file="$1"
  if command -v docker >/dev/null 2>&1; then
    docker compose -f "$compose_file" exec -T workspace psql -v ON_ERROR_STOP=1 -X -q "$database_url" < "$sql_file"
  else
    psql -v ON_ERROR_STOP=1 -X -q "$database_url" < "$sql_file"
  fi
}

mkdir -p "$actual_dir"
require_file "$submission_sql"
require_file "$report_md"
require_nonempty "$submission_sql"
require_nonempty "$report_md"

if [[ -f "$reset_sql" && -s "$reset_sql" ]]; then
  psql_stream "$reset_sql" > /dev/null
fi

case "$activity_name" in
  class-activity-01)
    require_file "$query_sql"
    if ! grep -Eqi '\bEXPLAIN\b' "$submission_sql"; then
      echo "ERROR: submission.sql debe incluir EXPLAIN o EXPLAIN ANALYZE." >&2
      exit 1
    fi
    psql_stream "$submission_sql" > "$output_txt"
    require_nonempty "$output_txt"
    if ! grep -Eqi 'Seq Scan|Index Scan|Bitmap|cost|scan' "$output_txt"; then
      echo "ERROR: actual/output.txt no parece contener un plan de ejecucion valido." >&2
      exit 1
    fi
    if ! grep -Eqi 'Seq Scan|Index Scan|cost|scan' "$report_md"; then
      echo "ERROR: REPORT.md debe mencionar scan, cost o una lectura equivalente del plan." >&2
      exit 1
    fi
    echo "OK: $activity_name -> $output_txt"
    ;;
  class-activity-02)
    require_file "$query_sql"
    if ! grep -Eqi '\bCREATE[[:space:]]+INDEX\b' "$submission_sql"; then
      echo "ERROR: submission.sql debe incluir CREATE INDEX." >&2
      exit 1
    fi
    psql_stream "$query_sql" > "$before_txt"
    psql_stream "$submission_sql" > /dev/null
    psql_stream "$query_sql" > "$after_txt"
    require_nonempty "$before_txt"
    require_nonempty "$after_txt"
    if ! grep -Eqi 'tradeoff|costo|escritura|mantenimiento' "$report_md"; then
      echo "ERROR: REPORT.md debe mencionar un tradeoff del indice." >&2
      exit 1
    fi
    echo "OK: $activity_name -> $before_txt | $after_txt"
    ;;
  home-activity)
    require_file "$query_sql"
    if ! grep -Eqi '\bCREATE[[:space:]]+INDEX\b' "$submission_sql"; then
      echo "ERROR: submission.sql debe incluir al menos un CREATE INDEX." >&2
      exit 1
    fi
    psql_stream "$query_sql" > "$before_txt"
    psql_stream "$submission_sql" > /dev/null
    psql_stream "$query_sql" > "$after_txt"
    require_nonempty "$before_txt"
    require_nonempty "$after_txt"
    if ! grep -Eqi 'tradeoff|costo|escritura|mantenimiento' "$report_md"; then
      echo "ERROR: REPORT.md debe mencionar un tradeoff del indice." >&2
      exit 1
    fi
    echo "OK: $activity_name -> $before_txt | $after_txt"
    ;;
  *)
    echo "ERROR: actividad no soportada '$activity_name'." >&2
    exit 1
    ;;
esac
