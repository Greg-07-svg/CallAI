# Muestra un panel rápido en consola con todas las instancias de WhatsApp, su estado (open/close) y a qué webhook de n8n apuntan
# Uso: .\scripts\estado-instancias.ps1
param(
    [string]$ApiKey = "callai-secret-2026",
    [string]$BaseUrl = "http://localhost:8080"
)

$headers = @{
    "apikey"       = $ApiKey
    "Content-Type" = "application/json"
}

Write-Host "Consultando estado de instancias en Evolution API ($BaseUrl)..." -ForegroundColor Cyan

try {
    $instances = @(Invoke-RestMethod -Uri "$BaseUrl/instance/fetchInstances" -Method Get -Headers $headers -ErrorAction Stop)
} catch {
    Write-Host "No se pudo conectar con Evolution API en $BaseUrl. ¿Está corriendo Docker? (docker compose ps)" -ForegroundColor Red
    Write-Host "Detalle: $($_.Exception.Message)" -ForegroundColor DarkGray
    exit 1
}

if (-not $instances -or $instances.Count -eq 0) {
    Write-Host "No hay ninguna instancia creada todavía. Creá la primera con: .\scripts\conectar-whatsapp.ps1" -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host ("{0,-22} {1,-12} {2,-18} {3,-10} {4}" -f "INSTANCIA", "ESTADO", "WHATSAPP", "WEBHOOK", "URL DESTINO (n8n)") -ForegroundColor White
Write-Host ("-" * 98) -ForegroundColor DarkGray

foreach ($inst in $instances) {
    $name = if ($inst.name) { $inst.name } else { $inst.instance.instanceName }
    $status = if ($inst.connectionStatus) { $inst.connectionStatus } else { $inst.instance.status }
    $ownerRaw = if ($inst.ownerJid) { $inst.ownerJid } elseif ($inst.instance.owner) { $inst.instance.owner } else { "-" }
    $numero = ($ownerRaw -split '@')[0] -split ':' | Select-Object -First 1

    $whEnabled = "NO"
    $whUrl = "(sin configurar)"
    try {
        $wh = Invoke-RestMethod -Uri "$BaseUrl/webhook/find/$name" -Method Get -Headers $headers -ErrorAction Stop
        $whObj = if ($wh.webhook) { $wh.webhook } else { $wh }
        if ($whObj -and $whObj.enabled) {
            $whEnabled = "SI"
            $whUrl = $whObj.url
        } elseif ($whObj -and $whObj.url) {
            $whEnabled = "OFF"
            $whUrl = $whObj.url
        }
    } catch {}

    $colorFila = if ($status -eq "open" -and $whEnabled -eq "SI") {
        "Green"
    } elseif ($status -eq "open") {
        "Yellow"
    } else {
        "Red"
    }

    Write-Host ("{0,-22} {1,-12} {2,-18} {3,-10} {4}" -f $name, $status, $numero, $whEnabled, $whUrl) -ForegroundColor $colorFila
}

Write-Host ""
