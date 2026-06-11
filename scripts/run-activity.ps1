Param(
  [Parameter(Position = 0)]
  [string]$ActivityName
)

function Show-Usage {
  Write-Host "Uso: .\scripts\run-activity.ps1 <activity-name>" -ForegroundColor Red
  exit 1
}

if (-not $ActivityName) {
  Show-Usage
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Resolve-Path (Join-Path $ScriptDir '..')
$ComposeFile = Join-Path $RepoRoot 'docker-compose.yml'
$DatabaseUrl = if ($env:DATABASE_URL) {
  $env:DATABASE_URL
} else {
  'postgresql://developer:developer@postgres:5432/advanced_databases'
}

$ActivityDir = Join-Path $RepoRoot "activities/$ActivityName"
$SubmissionSql = Join-Path $ActivityDir 'submission.sql'
$ReportMd = Join-Path $ActivityDir 'REPORT.md'
$ActualDir = Join-Path $ActivityDir 'actual'
$OutputTxt = Join-Path $ActualDir 'output.txt'
$BeforeTxt = Join-Path $ActualDir 'before.txt'
$AfterTxt = Join-Path $ActualDir 'after.txt'
$ResetSql = Join-Path $ActivityDir 'tests/public/reset.sql'
$QuerySql = Join-Path $ActivityDir 'tests/public/query.sql'

function Require-File {
  param([string]$Path)
  if (-not (Test-Path $Path -PathType Leaf)) {
    Write-Host "ERROR: falta '$Path'." -ForegroundColor Red
    exit 1
  }
}

function Require-NonEmpty {
  param([string]$Path)
  if (-not ((Get-Item $Path).Length -gt 0)) {
    Write-Host "ERROR: '$Path' esta vacio." -ForegroundColor Red
    exit 1
  }
}

function Invoke-PsqlStream {
  param(
    [string]$SqlFile,
    [string]$OutFile
  )

  if (Get-Command docker -ErrorAction SilentlyContinue) {
    if ($OutFile) {
      Get-Content $SqlFile | & docker compose -f $ComposeFile exec -T workspace psql -v ON_ERROR_STOP=1 -X -q $DatabaseUrl | Set-Content -Encoding UTF8 $OutFile
    } else {
      Get-Content $SqlFile | & docker compose -f $ComposeFile exec -T workspace psql -v ON_ERROR_STOP=1 -X -q $DatabaseUrl | Out-Null
    }
  } else {
    if ($OutFile) {
      Get-Content $SqlFile | & psql -v ON_ERROR_STOP=1 -X -q $DatabaseUrl | Set-Content -Encoding UTF8 $OutFile
    } else {
      Get-Content $SqlFile | & psql -v ON_ERROR_STOP=1 -X -q $DatabaseUrl | Out-Null
    }
  }
  if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
  }
}

if (-not (Test-Path $ActivityDir -PathType Container)) {
  Write-Host "ERROR: no existe la actividad '$ActivityName'." -ForegroundColor Red
  exit 1
}

New-Item -ItemType Directory -Force -Path $ActualDir | Out-Null
Require-File $SubmissionSql
Require-File $ReportMd
Require-NonEmpty $SubmissionSql
Require-NonEmpty $ReportMd

if ((Test-Path $ResetSql -PathType Leaf) -and ((Get-Item $ResetSql).Length -gt 0)) {
  Invoke-PsqlStream $ResetSql $null
}

switch ($ActivityName) {
  'class-activity-01' {
    Require-File $QuerySql
    if (-not (Select-String -Path $SubmissionSql -Pattern '\bEXPLAIN\b' -Quiet)) {
      Write-Host "ERROR: submission.sql debe incluir EXPLAIN o EXPLAIN ANALYZE." -ForegroundColor Red
      exit 1
    }
    Invoke-PsqlStream $SubmissionSql $OutputTxt
    Require-NonEmpty $OutputTxt
    if (-not (Select-String -Path $OutputTxt -Pattern 'Seq Scan|Index Scan|Bitmap|cost|scan' -Quiet)) {
      Write-Host "ERROR: actual/output.txt no parece contener un plan de ejecucion valido." -ForegroundColor Red
      exit 1
    }
    if (-not (Select-String -Path $ReportMd -Pattern 'Seq Scan|Index Scan|cost|scan' -Quiet)) {
      Write-Host "ERROR: REPORT.md debe mencionar scan, cost o una lectura equivalente del plan." -ForegroundColor Red
      exit 1
    }
    Write-Host "OK: $ActivityName -> $OutputTxt"
  }
  'class-activity-02' {
    Require-File $QuerySql
    if (-not (Select-String -Path $SubmissionSql -Pattern '\bCREATE\s+INDEX\b' -Quiet)) {
      Write-Host "ERROR: submission.sql debe incluir CREATE INDEX." -ForegroundColor Red
      exit 1
    }
    Invoke-PsqlStream $QuerySql $BeforeTxt
    Invoke-PsqlStream $SubmissionSql $null
    Invoke-PsqlStream $QuerySql $AfterTxt
    Require-NonEmpty $BeforeTxt
    Require-NonEmpty $AfterTxt
    if (-not (Select-String -Path $ReportMd -Pattern 'tradeoff|costo|escritura|mantenimiento' -Quiet)) {
      Write-Host "ERROR: REPORT.md debe mencionar un tradeoff del indice." -ForegroundColor Red
      exit 1
    }
    Write-Host "OK: $ActivityName -> $BeforeTxt | $AfterTxt"
  }
  'home-activity' {
    Require-File $QuerySql
    if (-not (Select-String -Path $SubmissionSql -Pattern '\bCREATE\s+INDEX\b' -Quiet)) {
      Write-Host "ERROR: submission.sql debe incluir al menos un CREATE INDEX." -ForegroundColor Red
      exit 1
    }
    Invoke-PsqlStream $QuerySql $BeforeTxt
    Invoke-PsqlStream $SubmissionSql $null
    Invoke-PsqlStream $QuerySql $AfterTxt
    Require-NonEmpty $BeforeTxt
    Require-NonEmpty $AfterTxt
    if (-not (Select-String -Path $ReportMd -Pattern 'tradeoff|costo|escritura|mantenimiento' -Quiet)) {
      Write-Host "ERROR: REPORT.md debe mencionar un tradeoff del indice." -ForegroundColor Red
      exit 1
    }
    Write-Host "OK: $ActivityName -> $BeforeTxt | $AfterTxt"
  }
  default {
    Write-Host "ERROR: actividad no soportada '$ActivityName'." -ForegroundColor Red
    exit 1
  }
}
