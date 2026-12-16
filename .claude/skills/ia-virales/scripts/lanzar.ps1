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
    # --autostash: si hay cambios tuyos sin commitear (p. ej. ediciones a mano), el pull no se bloquea
    git pull --rebase --autostash --quiet 2>&1 | ForEach-Object { Log "git pull: $_" }

    # Token de larga duracion para ejecuciones desatendidas (claude setup-token), si existe
    $tokFile = Join-Path $vault '.secretos\claude_token.txt'
    if (Test-Path $tokFile) { $env:CLAUDE_CODE_OAUTH_TOKEN = (Get-Content $tokFile -Raw) -replace '\s', '' }  # quita saltos de linea del copiado

    $claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
    if (-not $claude) { $claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe' }

    $prompt = '/ia-virales'
    if ($Forzar) { $prompt = '/ia-virales (ejecucion forzada: genera el boletin de hoy aunque ya exista, sobrescribiendolo)' }

    $inicio = Get-Date
    $env:IA_VIRALES_LANZADOR = '1'
    Log 'Lanzando claude'
    # Proceso aparte con su propia consola oculta: si claude emite un Ctrl+C al salir,
    # no mata a este lanzador (2026-12-16 murio con 0xC000013A y no abrio el boletin).
    $out = Join-Path $logs "$hoy.claude.out.txt"
    $err = Join-Path $logs "$hoy.claude.err.txt"
    $args_ = @('-p', ('"' + $prompt + '"'), '--permission-mode', 'dontAsk')
    $proc = Start-Process -FilePath $claude -ArgumentList $args_ -WorkingDirectory $vault -WindowStyle Hidden `
        -RedirectStandardOutput $out -RedirectStandardError $err -PassThru -Wait
    foreach ($f in $err, $out) { if (Test-Path $f) { Get-Content $f -Encoding UTF8 | Add-Content -Path $log -Encoding UTF8; Remove-Item $f -ErrorAction SilentlyContinue } }
    Log "claude ha terminado (codigo $($proc.ExitCode))"

    if ((Test-Path $boletin) -and ((Get-Item $boletin).LastWriteTime -gt $inicio)) {
        & $avisar -Boletin $boletin
    } else {
        & $avisar -Mensaje 'No se ha podido generar el boletin de hoy. Clic para ver el log.' -Log $log
    }
}
catch { Log "ERROR: $_"; & $avisar -Mensaje "Error en el lanzador: $_" -Log $log }
finally { Remove-Item $lock -ErrorAction SilentlyContinue }
