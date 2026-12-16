# Conecta una instancia específica de Evolution API con su propio Webhook aislado en n8n
# Ejemplos:
#   Demo local:    .\scripts\configurar-webhook.ps1
#   Cliente nuevo: .\scripts\configurar-webhook.ps1 -InstanceName "clinica-central"
param(
    [string]$InstanceName = "",
    [string]$WebhookPath = "",
    [string]$WebhookUrl = "",
    [string]$ApiKey = "callai-secret-2026",
    [string]$BaseUrl = "http://localhost:8080",
    [string]$N8nInternalUrl = "http://n8n:5678"
)

$headers = @{
    "apikey"       = $ApiKey
    "Content-Type" = "application/json"
}

Write-Host "Buscando instancias de WhatsApp en Evolution API ($BaseUrl)..." -ForegroundColor Cyan
$instances = @(Invoke-RestMethod -Uri "$BaseUrl/instance/fetchInstances" -Method Get -Headers $headers -ErrorAction Stop)

if (-not $instances -or $instances.Count -eq 0) {
    Write-Host "No se encontró ninguna instancia creada en Evolution API." -ForegroundColor Red
    exit 1
}

function Get-InstName($inst) {
    if ($inst.name) { return $inst.name }
    return $inst.instance.instanceName
}

function Get-InstStatus($inst) {
    if ($inst.connectionStatus) { return $inst.connectionStatus }
    return $inst.instance.status
}

$targetInstance = $null

if ($InstanceName) {
    $targetInstance = $instances | Where-Object { (Get-InstName $_) -eq $InstanceName } | Select-Object -First 1
    if (-not $targetInstance) {
        $disponibles = ($instances | ForEach-Object { Get-InstName $_ }) -join ", "
        Write-Host "No existe la instancia '$InstanceName'. Instancias actuales: $disponibles" -ForegroundColor Red
        exit 1
    }
} elseif ($instances.Count -eq 1) {
    $targetInstance = $instances[0]
} else {
    $demoInst = $instances | Where-Object { (Get-InstName $_) -eq "callai-demo" } | Select-Object -First 1
    if ($demoInst) {
        $targetInstance = $demoInst
        Write-Host "Hay múltiples instancias activas; seleccionando 'callai-demo' por defecto para no pisar clientes en producción." -ForegroundColor DarkYellow
        Write-Host "Para configurar un cliente específico usá: .\scripts\configurar-webhook.ps1 -InstanceName `"nombre-cliente`"" -ForegroundColor DarkYellow
    } else {
        $disponibles = ($instances | ForEach-Object { Get-InstName $_ }) -join ", "
        Write-Host "Hay múltiples instancias ($disponibles). Indicá cuál querés vincular con -InstanceName `"nombre`"." -ForegroundColor Red
        exit 1
    }
}

$name = Get-InstName $targetInstance
$status = Get-InstStatus $targetInstance

if (-not $WebhookUrl) {
    if (-not $WebhookPath) {
        if ($name -eq "callai-demo") {
            $WebhookPath = "callai-whatsapp"
        } else {
            $WebhookPath = "callai-$name"
        }
    }
    $cleanPath = $WebhookPath.TrimStart("/")
    $WebhookUrl = "$($N8nInternalUrl.TrimEnd('/'))/webhook/$cleanPath"
}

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
Write-Host "¡Listo! Instancia '$name' conectada de forma aislada a n8n ($WebhookUrl)." -ForegroundColor Green
