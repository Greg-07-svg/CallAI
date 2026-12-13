# Conecta automáticamente tu instancia activa de Evolution API con el Webhook de n8n
param(
    [string]$ApiKey = "callai-secret-2026",
    [string]$BaseUrl = "http://localhost:8080",
    [string]$WebhookUrl = "http://n8n:5678/webhook/callai-whatsapp"
)

$headers = @{
    "apikey"       = $ApiKey
    "Content-Type" = "application/json"
}

Write-Host "Buscando instancias de WhatsApp en Evolution API..." -ForegroundColor Cyan
$instances = Invoke-RestMethod -Uri "$BaseUrl/instance/fetchInstances" -Method Get -Headers $headers -ErrorAction Stop

if (-not $instances -or $instances.Count -eq 0) {
    Write-Host "No se encontró ninguna instancia creada en Evolution API." -ForegroundColor Red
    exit 1
}

foreach ($inst in $instances) {
    # En Evolution API v2 el nombre viene en $inst.name (o $inst.instance.instanceName)
    $name = if ($inst.name) { $inst.name } else { $inst.instance.instanceName }
    $status = if ($inst.connectionStatus) { $inst.connectionStatus } else { $inst.instance.status }

    Write-Host "Configurando Webhook en instancia '$name' (estado: $status) -> $WebhookUrl" -ForegroundColor Yellow

    $body = @{
        webhook = @{
            enabled  = $true
            url      = $WebhookUrl
            byEvents = $false
            base64   = $false
            events   = @("MESSAGES_UPSERT")
        }
    } | ConvertTo-Json -Depth 5

    Invoke-RestMethod -Uri "$BaseUrl/webhook/set/$name" -Method Post -Headers $headers -Body $body -ErrorAction Stop | Out-Null
    Write-Host "¡Listo! Instancia '$name' conectada a n8n ($WebhookUrl)." -ForegroundColor Green
}
