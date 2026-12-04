# Notificacion de Windows para IA Virales. Compatible con Windows PowerShell 5.1.
#   -Boletin <ruta.md>        abre el boletin en Obsidian + notificacion
#   -Mensaje <texto> -Log <ruta>  abre el log del error + notificacion
param([string]$Boletin, [string]$Mensaje, [string]$Log)

$skill = Split-Path -Parent $PSScriptRoot
$vaultName = 'IA Virales'
try { $vaultName = (Get-Content (Join-Path $skill 'config.json') -Raw -Encoding UTF8 | ConvertFrom-Json).obsidian_vault } catch {}

if ($Boletin) {
    $nota   = 'Boletines/' + [IO.Path]::GetFileNameWithoutExtension($Boletin)
    $uri    = 'obsidian://open?vault=' + [uri]::EscapeDataString($vaultName) + '&file=' + [uri]::EscapeDataString($nota)
    $titulo = [char]::ConvertFromUtf32(0x1F4F0) + ' IA Virales: boletin listo'
    $texto  = 'Tu lectura de 10 minutos te espera. Clic para abrirla en Obsidian.'
} else {
    $uri    = if ($Log) { ([uri](Resolve-Path $Log).Path).AbsoluteUri } else { '' }
    $titulo = [char]::ConvertFromUtf32(0x26A0) + ' IA Virales'
    $texto  = $Mensaje
}

function Escape-Xml([string]$s) { [Security.SecurityElement]::Escape($s) }

try {
    [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
    [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
    $u = Escape-Xml $uri
    $xml = @"
<toast activationType="protocol" launch="$u" scenario="reminder">
  <visual><binding template="ToastGeneric">
    <text>$(Escape-Xml $titulo)</text>
    <text>$(Escape-Xml $texto)</text>
  </binding></visual>
  <actions>
    <action content="Abrir" activationType="protocol" arguments="$u"/>
    <action content="Luego" activationType="system" arguments="dismiss"/>
  </actions>
</toast>
"@
    $doc = New-Object Windows.Data.Xml.Dom.XmlDocument
    $doc.LoadXml($xml)
    $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show(
        [Windows.UI.Notifications.ToastNotification]::new($doc))
}
catch {
    # Notificaciones bloqueadas: no pasa nada, abajo se abre directamente
}

# Abrir SIEMPRE directamente: el boletin en Obsidian (o el log si hubo error),
# para que este en pantalla aunque no estes delante cuando termine.
if ($uri) { Start-Process $uri }
