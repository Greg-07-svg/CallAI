# Script rápido para crear la instancia "callai-demo" en Evolution API y abrir el QR en el navegador
param(
    [string]$InstanceName = "callai-demo",
    [string]$ApiKey = "callai-secret-2026",
    [string]$BaseUrl = "http://localhost:8080"
)

$headers = @{
    "apikey"       = $ApiKey
    "Content-Type" = "application/json"
}

Write-Host "1. Verificando Evolution API en $BaseUrl ..." -ForegroundColor Cyan

try {
    $body = @{
        instanceName = $InstanceName
        integration  = "WHATSAPP-BAILEYS"
        qrcode       = $true
    } | ConvertTo-Json

    $resp = Invoke-RestMethod -Uri "$BaseUrl/instance/create" -Method Post -Headers $headers -Body $body -ErrorAction Stop
    $qrBase64 = $resp.qrcode.base64
    Write-Host "Instancia '$InstanceName' creada." -ForegroundColor Green
}
catch {
    Write-Host "La instancia '$InstanceName' ya existe o está iniciando. Pidiendo nuevo QR..." -ForegroundColor Yellow
    $connect = Invoke-RestMethod -Uri "$BaseUrl/instance/connect/$InstanceName" -Method Get -Headers $headers -ErrorAction Stop
    $qrBase64 = $connect.base64
}

if (-not $qrBase64) {
    Write-Host "No se recibió un QR (puede que el WhatsApp ya esté conectado). Revisá $BaseUrl/manager" -ForegroundColor Green
    exit 0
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
