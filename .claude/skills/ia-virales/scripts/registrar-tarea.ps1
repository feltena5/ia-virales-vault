# Registra la tarea programada "IA Virales" para el usuario actual.
# Disparadores: al iniciar sesion (+3 min), al desbloquear el equipo (+1 min) y a diario a las 08:00.
# lanzar.ps1 se encarga de que solo se genere una vez al dia y antes de la hora limite.
$lanzar = Join-Path $PSScriptRoot 'lanzar.ps1'
$user   = "$env:USERDOMAIN\$env:USERNAME"

$accion = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$lanzar`""

$alIniciar = New-ScheduledTaskTrigger -AtLogOn -User $user
$alIniciar.Delay = 'PT3M'

$clase = Get-CimClass -Namespace Root/Microsoft/Windows/TaskScheduler -ClassName MSFT_TaskSessionStateChangeTrigger
$alDesbloquear = New-CimInstance -CimClass $clase -ClientOnly
$alDesbloquear.StateChange = 8   # desbloqueo de sesion
$alDesbloquear.UserId = $user
$alDesbloquear.Delay = 'PT1M'

$diario = New-ScheduledTaskTrigger -Daily -At '08:00'

$ajustes = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Hours 1) -MultipleInstances IgnoreNew
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName 'IA Virales' -Action $accion -Trigger @($alIniciar, $alDesbloquear, $diario) `
    -Settings $ajustes -Principal $principal -Description 'Boletin diario de IA (skill ia-virales en el vault IA Virales)' -Force |
    Select-Object TaskName, State
