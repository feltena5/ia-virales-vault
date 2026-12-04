# Lanzador del boletin IA Virales. Lo ejecuta la tarea programada (o tu a mano con -Forzar).
# Compatible con Windows PowerShell 5.1.
param([switch]$Forzar)

$ErrorActionPreference = 'Stop'
$skill   = Split-Path -Parent $PSScriptRoot
$vault   = (Resolve-Path (Join-Path $skill '..\..\..')).Path
$avisar  = Join-Path $PSScriptRoot 'avisar.ps1'
$logs    = Join-Path $skill 'logs'
New-Item -ItemType Directory -Force $logs | Out-Null

$hoy     = Get-Date -Format 'yyyy-MM-dd'
$log     = Join-Path $logs "$hoy.log"
$boletin = Join-Path $vault "Boletines\$hoy.md"
function Log([string]$m) { ('[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'), $m) | Add-Content -Path $log -Encoding UTF8 }

$cfg = Get-Content (Join-Path $skill 'config.json') -Raw -Encoding UTF8 | ConvertFrom-Json

# --- Controles: una vez al dia y solo antes de la hora limite (salvo -Forzar) ---
if (-not $Forzar) {
    if (Test-Path $boletin) { exit 0 }
    $limite = [datetime]::ParseExact($cfg.hora_limite, 'HH:mm', $null)
    if ((Get-Date).TimeOfDay -ge $limite.TimeOfDay) { exit 0 }
}

# --- Evitar dos ejecuciones a la vez (login + desbloqueo + 08:00) ---
$lock = Join-Path $logs 'en-curso.lock'
if ((Test-Path $lock) -and ((Get-Item $lock).LastWriteTime -gt (Get-Date).AddHours(-2))) { exit 0 }
Set-Content -Path $lock -Value $PID

try {
    Log "Inicio (forzar=$Forzar)"
    if ($cfg.proxy) { $env:HTTPS_PROXY = $cfg.proxy; $env:HTTP_PROXY = $cfg.proxy }

    # --- Esperar a que haya red (maximo 5 min) ---
    $red = $false
    for ($i = 0; $i -lt 30 -and -not $red; $i++) {
        try {
            $p = @{ Uri = 'https://api.github.com'; UseBasicParsing = $true; TimeoutSec = 10 }
            if ($cfg.proxy) { $p.Proxy = $cfg.proxy }
            Invoke-WebRequest @p | Out-Null
            $red = $true
        } catch { Start-Sleep -Seconds 10 }
    }
    if (-not $red) { Log 'Sin red tras 5 min'; & $avisar -Mensaje 'Sin conexion a internet: no se ha generado el boletin.' -Log $log; return }

    Set-Location $vault
    $ErrorActionPreference = 'Continue'
    git pull --rebase --quiet 2>&1 | ForEach-Object { Log "git pull: $_" }

    $claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
    if (-not $claude) { $claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe' }

    $prompt = '/ia-virales'
    if ($Forzar) { $prompt = '/ia-virales (ejecucion forzada: genera el boletin de hoy aunque ya exista, sobrescribiendolo)' }

    $inicio = Get-Date
    $env:IA_VIRALES_LANZADOR = '1'
    Log 'Lanzando claude'
    & $claude -p $prompt --permission-mode dontAsk 2>&1 | ForEach-Object { Add-Content -Path $log -Value $_ -Encoding UTF8 }
    Log "claude ha terminado (codigo $LASTEXITCODE)"

    if ((Test-Path $boletin) -and ((Get-Item $boletin).LastWriteTime -gt $inicio)) {
        & $avisar -Boletin $boletin
    } else {
        & $avisar -Mensaje 'No se ha podido generar el boletin de hoy. Clic para ver el log.' -Log $log
    }
}
catch { Log "ERROR: $_"; & $avisar -Mensaje "Error en el lanzador: $_" -Log $log }
finally { Remove-Item $lock -ErrorAction SilentlyContinue }
