Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace Win32 -Name Dpi -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
[void][Win32.Dpi]::SetProcessDPIAware()
Add-Type -Namespace Win32 -Name Foco -MemberDefinition @'
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
'@
$ventana = [Win32.Foco]::GetForegroundWindow()
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$dir = Join-Path ([Environment]::GetFolderPath('MyPictures')) 'Capturas'
$log = Join-Path $env:TEMP 'captura.log'
$modelo = if ($env:MODELO) { $env:MODELO } else { 'gemini-flash-latest' }
$modeloOr = if ($env:MODELO_OR) { $env:MODELO_OR } else { 'google/gemma-3-27b-it:free' }
$prompt = if ($env:PROMPT -and $env:PROMPT -ne '$P$G') { $env:PROMPT } else { 'Resume brevemente lo que se ve en esta captura de pantalla. Si hay un error, explica la causa y cómo arreglarlo. Si hay una pregunta o petición, respóndela. Responde en español, máximo 60 palabras.' }
New-Item -ItemType Directory -Force -Path $dir | Out-Null

function Escribir($texto) { Add-Content -Path $log -Value $texto -Encoding UTF8 }

function Devolver-Foco {
    if ($ventana -ne [IntPtr]::Zero -and [Win32.Foco]::GetForegroundWindow() -ne $ventana) {
        [void][Win32.Foco]::SetForegroundWindow($ventana)
    }
}

function Aviso($texto) {
    [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
    $xml = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
    $nodos = $xml.GetElementsByTagName('text')
    [void]$nodos.Item(0).AppendChild($xml.CreateTextNode('Captura'))
    [void]$nodos.Item(1).AppendChild($xml.CreateTextNode($texto))
    $app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show([Windows.UI.Notifications.ToastNotification]::new($xml))
    Devolver-Foco
}

$config = Join-Path $env:USERPROFILE '.config\captura'
function Leer-Claves($variable, $archivo) {
    $texto = [Environment]::GetEnvironmentVariable($variable)
    $ruta = Join-Path $config $archivo
    if (-not $texto -and (Test-Path $ruta)) { $texto = Get-Content $ruta -Raw }
    "$texto" -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ }
}
$clavesGemini = @(Leer-Claves 'GEMINI_API_KEY' 'gemini_key')
$claveOr = @(Leer-Claves 'OPENROUTER_API_KEY' 'openrouter_key') | Select-Object -First 1
if (-not $clavesGemini -and -not $claveOr) {
    Aviso "Faltan claves: $config\gemini_key"
    exit 1
}

Escribir "$(Get-Date -Format T) lanzado"

$img = Join-Path $dir "captura_$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss').png"
try {
    $area = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $bmp = New-Object System.Drawing.Bitmap $area.Width, $area.Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($area.Location, [System.Drawing.Point]::Empty, $area.Size)
    $bmp.Save($img, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
} catch {
    Escribir $_
    Aviso 'No se pudo tomar la captura'
    exit 1
}

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'

function Enviar($url, $cabeceras, $cuerpo, $espera) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes(($cuerpo | ConvertTo-Json -Depth 8 -Compress))
    $r = Invoke-WebRequest -Uri $url -Method Post -Headers $cabeceras -ContentType 'application/json' -Body $bytes -TimeoutSec $espera -UseBasicParsing
    [System.Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) | ConvertFrom-Json
}

function Consultar-Gemini($base64) {
    $cuerpo = @{ contents = @(@{ parts = @(
        @{ text = $prompt },
        @{ inline_data = @{ mime_type = 'image/png'; data = $base64 } }
    ) }) }
    $modelos = @($modelo, 'gemini-2.5-flash', 'gemini-2.5-flash-lite') | Select-Object -Unique
    $n = 0
    foreach ($clave in $clavesGemini) {
        $n++
        foreach ($m in $modelos) {
            foreach ($intento in 1..2) {
                try {
                    $url = "https://generativelanguage.googleapis.com/v1beta/models/$($m):generateContent"
                    $datos = Enviar $url @{ 'x-goog-api-key' = $clave } $cuerpo 25
                    return $datos.candidates[0].content.parts[0].text.Trim()
                } catch {
                    $codigo = [int]$_.Exception.Response.StatusCode
                    Escribir "ERROR $codigo (clave $n, $m): $($_.Exception.Message)"
                    if ($codigo -in 429, 500, 503) { Start-Sleep -Milliseconds 1500 }
                    elseif ($codigo -or $_.Exception -isnot [System.Net.WebException]) { break }
                }
            }
        }
    }
}

function Consultar-OpenRouter($base64) {
    $cuerpo = @{ model = $modeloOr; messages = @(@{ role = 'user'; content = @(
        @{ type = 'text'; text = $prompt },
        @{ type = 'image_url'; image_url = @{ url = "data:image/png;base64,$base64" } }
    ) }) }
    try {
        $datos = Enviar 'https://openrouter.ai/api/v1/chat/completions' @{ Authorization = "Bearer $claveOr" } $cuerpo 40
        return $datos.choices[0].message.content.Trim()
    } catch {
        Escribir "ERROR (OpenRouter): $($_.Exception.Message)"
    }
}

$base64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($img))
$respuesta = Consultar-Gemini $base64
if (-not $respuesta -and $claveOr) { $respuesta = Consultar-OpenRouter $base64 }

if (-not $respuesta) {
    Aviso "Gemini no respondió. Revisa $log"
    exit 1
}

Escribir $respuesta
Write-Output $respuesta
Aviso $respuesta
