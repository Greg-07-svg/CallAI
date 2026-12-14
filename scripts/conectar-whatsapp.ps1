# Script rápido para crear la instancia "callai-demo" en Evolution API y abrir el QR en el navegador
param(
    [string]$InstanceName = "callai-demo",
    [string]$ApiKey = "callai-secret-2026",
    [string]$BaseUrl = "http://localhost:8080",
    [switch]$Recreate
)

$headers = @{
    "apikey"       = $ApiKey
    "Content-Type" = "application/json"
}

Write-Host "1. Verificando Evolution API en $BaseUrl ..." -ForegroundColor Cyan

if ($Recreate) {
    Write-Host "Eliminando sesión anterior de '$InstanceName' para reconexión limpia..." -ForegroundColor Yellow
    try { Invoke-RestMethod -Uri "$BaseUrl/instance/logout/$InstanceName" -Method Delete -Headers $headers -ErrorAction SilentlyContinue | Out-Null } catch {}
    try { Invoke-RestMethod -Uri "$BaseUrl/instance/delete/$InstanceName" -Method Delete -Headers $headers -ErrorAction SilentlyContinue | Out-Null } catch {}
    Start-Sleep -Seconds 2
}

$qrBase64 = $null

# Verificar si la instancia ya existe
$existingInstances = @()
try {
    $existingInstances = @(Invoke-RestMethod -Uri "$BaseUrl/instance/fetchInstances" -Method Get -Headers $headers -ErrorAction Stop)
} catch {
    Write-Host "Error conectando con Evolution API en $BaseUrl : $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

$found = $existingInstances | Where-Object { ($_.name -eq $InstanceName) -or ($_.instance.instanceName -eq $InstanceName) }

if (-not $found) {
    Write-Host "Creando instancia '$InstanceName'..." -ForegroundColor Cyan
    $body = @{
        instanceName = $InstanceName
        integration  = "WHATSAPP-BAILEYS"
        qrcode       = $true
    } | ConvertTo-Json

    $resp = Invoke-RestMethod -Uri "$BaseUrl/instance/create" -Method Post -Headers $headers -Body $body -ErrorAction Stop
    $qrBase64 = $resp.qrcode.base64
    Write-Host "Instancia '$InstanceName' creada." -ForegroundColor Green
} else {
    $state = if ($found.connectionStatus) { $found.connectionStatus } else { $found.instance.status }
    if ($state -eq "open") {
        Write-Host "La instancia '$InstanceName' YA está vinculada y abierta (estado: open)." -ForegroundColor Green
        Write-Host "Si desvinculaste desde el celular y sigue figurando open, corré: .\scripts\conectar-whatsapp.ps1 -Recreate" -ForegroundColor Yellow
        exit 0
    }
    Write-Host "La instancia '$InstanceName' existe (estado: $state). Solicitando QR..." -ForegroundColor Yellow
}

# Aplicar ajustes seguros en la instancia (no marcar leídos, no aparecer siempre en línea, no traer historial)
try {
    $settingsBody = @{
        rejectCall      = $false
        msgCall         = ""
        groupsIgnore    = $true
        alwaysOnline    = $false
        readMessages    = $false
        readStatus      = $false
        syncFullHistory = $false
    } | ConvertTo-Json
    Invoke-RestMethod -Uri "$BaseUrl/settings/set/$InstanceName" -Method Post -Headers $headers -Body $settingsBody -ErrorAction SilentlyContinue | Out-Null
} catch {}

# Si el QR todavía no vino en la respuesta inicial, esperar a que Baileys lo genere (hasta 6 intentos)
for ($i = 1; $i -le 6 -and -not $qrBase64; $i++) {
    Write-Host "Esperando generación del código QR (intento $i/6)..." -ForegroundColor Cyan
    Start-Sleep -Seconds 2
    try {
        $connect = Invoke-RestMethod -Uri "$BaseUrl/instance/connect/$InstanceName" -Method Get -Headers $headers -ErrorAction Stop
        if ($connect.base64) {
            $qrBase64 = $connect.base64
        } elseif ($connect.qrcode -and $connect.qrcode.base64) {
            $qrBase64 = $connect.qrcode.base64
        }
    } catch {
        Write-Host "Aguardando socket de WhatsApp..." -ForegroundColor DarkGray
    }
}

if (-not $qrBase64) {
    Write-Host "Evolution API todavía no devolvió la imagen del QR. Probá volver a correr .\scripts\conectar-whatsapp.ps1 en 5 segundos o mirá los logs con: docker compose logs --tail=30 evolution-api" -ForegroundColor Red
    exit 1
}

$html = @"
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>CallAI - Escanear QR de WhatsApp</title>
  <style>
    body { font-family: system-ui, sans-serif; display: flex; flex-direction: column; align-items: center; justify-content: center; height: 100vh; margin: 0; background: #0f172a; color: #f8fafc; }
    .card { background: #1e293b; padding: 2rem; border-radius: 16px; text-align: center; box-shadow: 0 10px 30px rgba(0,0,0,0.4); }
    img { background: white; padding: 12px; border-radius: 12px; margin-top: 1rem; width: 280px; height: 280px; }
    code { background: #334155; padding: 2px 6px; border-radius: 4px; color: #38bdf8; }
  </style>
</head>
<body>
  <div class="card">
    <h2>Conectar WhatsApp — <code>$InstanceName</code></h2>
    <p>Abrí WhatsApp en tu celular &rarr; <b>Dispositivos vinculados</b> &rarr; <b>Vincular un dispositivo</b></p>
    <img src="$qrBase64" alt="QR WhatsApp" />
    <p style="font-size: 0.9rem; color: #94a3b8; margin-top: 1rem;">Si el QR vence, volvé a correr <code>.\scripts\conectar-whatsapp.ps1</code></p>
  </div>
</body>
</html>
"@

$qrPath = Join-Path $PSScriptRoot "qr-whatsapp.html"
Set-Content -Path $qrPath -Value $html -Encoding UTF8
Write-Host "Abriendo QR en tu navegador: $qrPath" -ForegroundColor Green
Start-Process $qrPath
