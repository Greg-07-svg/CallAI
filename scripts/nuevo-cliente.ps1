# Genera en 5 segundos la carpeta privada y los workflows aislados listos para importar en n8n para un cliente nuevo (o una demo "Caballo de Troya")
# Ejemplos:
#   Cliente real (seña cobrada):
#     .\scripts\nuevo-cliente.ps1 -Slug "clinica-central" -NombreNegocio "Clínica Odontológica Central" -Rubro "odontologia"
#   Inmobiliaria / Automotora:
#     .\scripts\nuevo-cliente.ps1 -Slug "inmobiliaria-norte" -NombreNegocio "Inmobiliaria Norte" -Rubro "inmobiliaria"
#   Demo personalizada ("Caballo de Troya" sobre tu propio celu en modo seguro):
#     .\scripts\nuevo-cliente.ps1 -Slug "demo-estetica-aura" -NombreNegocio "Estética Aura" -ModoDemo
param(
    [Parameter(Mandatory = $true)]
    [string]$Slug,

    [Parameter(Mandatory = $true)]
    [string]$NombreNegocio,

    [ValidateSet("odontologia", "inmobiliaria")]
    [string]$Rubro = "odontologia",

    [string]$NombreAsistente = "Laura",

    [string]$Direccion = "Completar dirección del local",

    [switch]$ModoDemo,

    [switch]$Force
)

$ErrorActionPreference = "Stop"

# Normalizar slug (minúsculas, números y guiones)
$cleanSlug = ($Slug.ToLowerInvariant() -replace '[^a-z0-9\-]', '-').Trim('-')
if ([string]::IsNullOrWhiteSpace($cleanSlug) -or $cleanSlug -eq "_plantilla") {
    Write-Host "Slug inválido: '$Slug'. Usá un identificador corto como 'clinica-central'." -ForegroundColor Red
    exit 1
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$clientDir = Join-Path $repoRoot "clientes\$cleanSlug"

if ((Test-Path $clientDir) -and (-not $Force)) {
    Write-Host "La carpeta 'clientes\$cleanSlug' ya existe. Agregá -Force si querés regenerar los archivos." -ForegroundColor Red
    exit 1
}

New-Item -ItemType Directory -Path $clientDir -Force | Out-Null

$webhookPath = "callai-$cleanSlug"
$instanceName = if ($ModoDemo) { "callai-demo" } else { $cleanSlug }
$fechaHoy = (Get-Date).ToString("dd/MM/yyyy")
$fechaEntrega = (Get-Date).AddDays(2).ToString("dd/MM/yyyy")

# 1. Crear ficha onboarding.md pre-completada
$onboardingContent = @"
# Ficha de Onboarding de Cliente — $NombreNegocio

> Completar en una llamada de 10 minutos apenas se acredita el **50% de seña**.

## 1. Datos Comerciales
- **Nombre del negocio:** $NombreNegocio
- **Rubro:** $Rubro
- **Contacto del dueño/encargado:** 
- **Fecha de alta / Seña cobrada:** $fechaHoy
- **Fecha pactada de entrega (48 hs):** $fechaEntrega

## 2. Configuración del Asistente
- **Nombre del asistente virtual:** $NombreAsistente
- **Dirección física (y link de Google Maps si tienen):** $Direccion
- **Días y horarios de atención:** Lunes a Viernes de 09:00 a 19:00 hs

## 3. Lista de Servicios / Precios / Preguntas Frecuentes
1. 
2. 
3. 
4. 
5. 

## 4. Medios de Pago / Obras Sociales / Condiciones
- 

## 5. Reglas de Derivación a Humano
- **¿En qué casos NO debe responder sola y debe avisar a una persona?** (ej. urgencias, reclamos, presupuestos a medida):
- *Nota:* Si el dueño o secretaria responde manualmente desde el WhatsApp del negocio, el bot se pausa solo por 4 hs en ese chat (`#bot on` para reactivar antes).

## 6. Conexiones Técnicas (Aisladas para este cliente)
- **Nombre de instancia en Evolution API:** `$instanceName`
- **Webhook exclusivo en n8n:** `/webhook/$webhookPath`
- **Número de WhatsApp conectado:** 
- **Email de Google Calendar / Google Sheets:** 
"@

$onboardingPath = Join-Path $clientDir "onboarding.md"
[System.IO.File]::WriteAllText($onboardingPath, $onboardingContent, (New-Object System.Text.UTF8Encoding($false)))

# 2. Clonar y parametrizar Workflow Recepcionista Maestro (Día 2)
$masterWfPath = Join-Path $repoRoot "workflows\recepcionista-dia2-agenda.json"
$wfObj = Get-Content -Raw -Path $masterWfPath -Encoding UTF8 | ConvertFrom-Json

$sufijoModo = if ($ModoDemo) { "DEMO" } else { "Produccion" }
$wfObj.name = "CallAI - $NombreNegocio ($sufijoModo)"

# Aislar Webhook de entrada
$webhookNode = $wfObj.nodes | Where-Object { $_.name -eq "1. Entrada WhatsApp" } | Select-Object -First 1
$webhookNode.parameters.path = $webhookPath
$webhookNode.webhookId = $webhookPath

# Parametrizar código JS del nodo 2
$configNode = $wfObj.nodes | Where-Object { $_.name -eq "2. Filtro, Config y Memoria" } | Select-Object -First 1
$js = [string]$configNode.parameters.jsCode

$escapedNombre = $NombreNegocio.Replace("'", "\'")
$escapedDireccion = $Direccion.Replace("'", "\'")
$escapedAsistente = $NombreAsistente.Replace("'", "\'")
$modoSeguroJs = if ($ModoDemo) { "true" } else { "false" }

$js = $js.Replace("const DEFAULT_INSTANCE_NAME = 'callai-demo';", "const DEFAULT_INSTANCE_NAME = '$instanceName';")
$js = $js.Replace("const MODO_SEGURO_PREFIJO = true;", "const MODO_SEGURO_PREFIJO = $modoSeguroJs;")
$js = $js.Replace("const NOMBRE_NEGOCIO = 'Clínica Odontológica & Estética Sonrisas';", "const NOMBRE_NEGOCIO = '$escapedNombre';")
$js = $js.Replace("Sos Laura,", "Sos $escapedAsistente,")
$js = $js.Replace("Av. San Martín 1240, Centro", $escapedDireccion)

if ($Rubro -eq "inmobiliaria") {
    $bt = [char]96
    $promptInmo = "const PROMPT_NEGOCIO = $bt`n" +
"Sos $escapedAsistente, asistente comercial de `"$`{NOMBRE_NEGOCIO}`" en Argentina.`n" +
"Hablás en español rioplatense (usás `"vos`"), con tono ágil, atento y ejecutivo (máximo 3 o 4 líneas por mensaje).`n`n" +
"INFORMACIÓN DEL NEGOCIO:`n" +
"- Oficina / Salón: $escapedDireccion`n" +
"- Horarios de atención y visitas: Lunes a Viernes de 09:00 a 19:00 hs, Sábados de 09:00 a 13:00 hs. Domingos cerrado.`n" +
"- Duración estándar de cada visita/reunión: 30 minutos.`n" +
"- Especialidad: Ventas, alquileres y tasaciones (completar catálogo/condiciones reales del cliente).`n" +
"- Requisitos frecuentes: Garantía propietaria o seguro de caución para alquileres; financiación y permutas sujetas a evaluación.`n`n" +
"REGLAS PARA CALIFICAR Y AGENDAR VISITA:`n" +
"1. Respondé de inmediato la consulta del interesado sin inventar propiedades, vehículos ni descuentos fuera de la lista.`n" +
"2. Calificá amablemente haciendo UNA sola pregunta por vez (qué busca/presupuesto y si es contado, financiación o garantía).`n" +
"3. Antes de ofrecer horario de visita o llamada, revisá siempre la lista de TURNOS OCUPADOS del contexto.`n" +
"4. Para agendar necesitás 3 datos confirmados: NOMBRE Y APELLIDO, MOTIVO/PROPIEDAD (en campo servicio) y DÍA + HORA EXACTA.`n" +
"5. Recién cuando tengas los 3 datos confirmados y el horario libre, llamá a la función `"agendar_turno`".`n" +
"$bt.trim();"

    $startIdx = $js.IndexOf("const PROMPT_NEGOCIO = ")
    $endMarker = "$bt.trim();"
    $endIdx = if ($startIdx -ge 0) { $js.IndexOf($endMarker, $startIdx) } else { -1 }
    if ($startIdx -ge 0 -and $endIdx -gt $startIdx) {
        $js = $js.Substring(0, $startIdx) + $promptInmo + $js.Substring($endIdx + $endMarker.Length)
    }
}

$configNode.parameters.jsCode = $js

# Actualizar también la dirección en el mensaje fallback del nodo 10C
$postTurnoNode = $wfObj.nodes | Where-Object { $_.name -eq "10C. Guardar Memoria Post-Turno" } | Select-Object -First 1
if ($postTurnoNode) {
    $postTurnoNode.parameters.jsCode = ([string]$postTurnoNode.parameters.jsCode).Replace("Av. San Martín 1240", $escapedDireccion)
}

$clientWfPath = Join-Path $clientDir "workflow-recepcionista.json"
$wfJsonOut = $wfObj | ConvertTo-Json -Depth 20
[System.IO.File]::WriteAllText($clientWfPath, $wfJsonOut, (New-Object System.Text.UTF8Encoding($false)))

# 3. Clonar y parametrizar Workflow Recordatorio 24h
$remWfPath = Join-Path $repoRoot "workflows\recordatorio-24h.json"
$remObj = Get-Content -Raw -Path $remWfPath -Encoding UTF8 | ConvertFrom-Json
$remObj.name = "CallAI - $NombreNegocio (Recordatorio 24h)"

$remCodeNode = $remObj.nodes | Where-Object { $_.name -eq "3. Armar Mensajes Recordatorio" } | Select-Object -First 1
$remJs = [string]$remCodeNode.parameters.jsCode
$remJs = $remJs.Replace("const INSTANCE_NAME = 'callai-demo';", "const INSTANCE_NAME = '$instanceName';")
$remJs = $remJs.Replace("const NOMBRE_NEGOCIO = 'Clínica Odontológica & Estética Sonrisas';", "const NOMBRE_NEGOCIO = '$escapedNombre';")
$remJs = $remJs.Replace("const DIRECCION_NEGOCIO = 'Av. San Martín 1240, Centro';", "const DIRECCION_NEGOCIO = '$escapedDireccion';")
$remJs = $remJs.Replace("const MODO_SEGURO = true;", "const MODO_SEGURO = $modoSeguroJs;")
$remCodeNode.parameters.jsCode = $remJs

$clientRemPath = Join-Path $clientDir "workflow-recordatorio-24h.json"
$remJsonOut = $remObj | ConvertTo-Json -Depth 20
[System.IO.File]::WriteAllText($clientRemPath, $remJsonOut, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ""
Write-Host "¡Cliente '$NombreNegocio' generado en clientes\$cleanSlug !" -ForegroundColor Green
Write-Host "  - Ficha:        clientes\$cleanSlug\onboarding.md"
Write-Host "  - Recepcionista: clientes\$cleanSlug\workflow-recepcionista.json (Webhook: /webhook/$webhookPath)"
Write-Host "  - Recordatorio:  clientes\$cleanSlug\workflow-recordatorio-24h.json"
Write-Host ""
Write-Host "Próximos pasos para dejarlo andando:" -ForegroundColor Cyan
if (-not $ModoDemo) {
    Write-Host "  1. Crear instancia y escanear QR del cliente:"
    Write-Host "     .\scripts\conectar-whatsapp.ps1 -InstanceName `"$instanceName`""
}
Write-Host "  2. Importar los 2 JSON de clientes\$cleanSlug\ en n8n (http://localhost:5678), pegar GEMINI_API_KEY, conectar Google Calendar/Sheets y Publicar."
Write-Host "  3. Vincular el webhook aislado de esa instancia:"
Write-Host "     .\scripts\configurar-webhook.ps1 -InstanceName `"$instanceName`" -WebhookPath `"$webhookPath`""
