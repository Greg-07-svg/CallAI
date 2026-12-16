# CallAI — Recepcionista & Agente de Turnos 24/7

Infraestructura y plantillas operativas de **CallAI** para atención automática por WhatsApp (texto + notas de voz) con IA.

---

## Estructura del Proyecto

```text
CallAI/
├── docker-compose.yml          # Infraestructura Docker (n8n + Evolution API + Postgres + Redis)
├── .env                        # Variables locales y credenciales (ignorado por Git)
├── docs/
│   ├── BP.md                   # Business Plan de 14 días, precios y estrategia
│   ├── ventas-dia3.md          # Manual de calle: prospección, demo en vivo y objeciones
│   └── tracker-prospeccion.xlsx # Excel con prospectos relevados y control de cobranzas
├── scripts/
│   ├── nuevo-cliente.ps1       # Clona carpeta y workflows aislados para cada cliente nuevo
│   ├── conectar-whatsapp.ps1   # Crea instancia en Evolution API y abre el QR
│   ├── configurar-webhook.ps1  # Vincula una instancia con su webhook exclusivo en n8n
│   └── estado-instancias.ps1   # Panel rápido en consola del estado y webhook de cada cliente
├── workflows/
│   ├── recepcionista-base.json        # Día 1: Flujo base WhatsApp (Texto + Audios + Pausa Humana)
│   ├── recepcionista-dia2-agenda.json # Día 2: Flujo maestro (Memoria + Pausa Humana + Calendar + Sheets)
│   ├── recordatorio-24h.json          # Día 2: Recordatorio automático diario 24 hs antes del turno
│   └── monitor-instancias.json        # Monitor cada 15 min: alerta si un cliente se desconecta
├── prompts/
│   ├── odontologia-estetica.md # Prompt base para clínicas, odontólogos y estética
│   └── inmobiliaria.md         # Prompt base para inmobiliarias y automotoras
└── clientes/
    └── _plantilla/
        └── onboarding.md       # Ficha de relevamiento al cobrar el 50% de seña
```

---

## Comandos Rápidos del Día a Día

```powershell
# Prender todos los contenedores en segundo plano
docker compose up -d

# Ver estado de los servicios Docker
docker compose ps

# Ver estado de todas las instancias de WhatsApp y sus webhooks
.\scripts\estado-instancias.ps1

# Ver logs en vivo (Ctrl+C para salir sin apagar nada)
docker compose logs -f

# Apagar contenedores (sin borrar datos ni sesiones)
docker compose stop
```

### Accesos Locales
- **n8n (Flujos e IA):** http://localhost:5678
- **Evolution API Manager (WhatsApp):** http://localhost:8080/manager

---

## Alta Rápida de un Cliente Nuevo

1. Cobrar el **50% de seña** (ver guiones y objeciones en `docs/ventas-dia3.md`).
2. Generar la carpeta privada del cliente y sus workflows aislados (`clientes/<slug>` está ignorado por Git para proteger datos reales):
   ```powershell
   .\scripts\nuevo-cliente.ps1 -Slug "clinica-central" -NombreNegocio "Clínica Central" -Rubro "odontologia"
   ```
   *(Usar `-Rubro "inmobiliaria"` para inmobiliarias/automotoras).*
3. Completar `clientes/clinica-central/onboarding.md` y volcar sus precios/horarios y `GEMINI_API_KEY` en `clientes/clinica-central/workflow-recepcionista.json`.
4. Crear su instancia de WhatsApp y escanear su QR:
   ```powershell
   .\scripts\conectar-whatsapp.ps1 -InstanceName "clinica-central"
   ```
5. Importar los 2 JSON de `clientes/clinica-central/` en `n8n`, seleccionar su Google Calendar y Google Sheets, y **Publicar**.
6. Vincular el webhook exclusivo de esa instancia (`/webhook/callai-clinica-central`) sin pisar otros clientes:
   ```powershell
   .\scripts\configurar-webhook.ps1 -InstanceName "clinica-central"
   ```

### Control de Intervención Humana (Human Handoff)
- **Automático (en WhatsApp de cliente real):** Si el dueño o secretaria responde manualmente desde el celular del negocio (texto, audio o archivo), el bot detecta la intervención y **se pausa solo por 4 horas en ese chat** para no interrumpir.
- **Comandos manuales desde el celular del negocio:**
  - `#bot off`: Pausa el bot durante 4 hs en ese chat.
  - `#bot on`: Reactiva el bot de inmediato en ese chat.

### Monitoreo Anti-Caídas (WhatsApp + Telegram opcional)
- Importar y publicar `workflows/monitor-instancias.json` en `n8n` (una sola vez para todo el servidor).
- Revisa todas las instancias cada **15 minutos**: si algún cliente pasa de `open` a `close`, te manda una alerta inmediata a tu propio WhatsApp (y/o Telegram si cargás `TELEGRAM_BOT_TOKEN` y `TELEGRAM_CHAT_ID` en `2. Config Monitor`), repite recién cada 4 hs si sigue caída y te avisa cuando vuelve a `open`.

---

## Variables Requeridas en `.env` (Referencia sin valores)

Al desplegar en una máquina nueva o VPS, crear un archivo `.env` en la raíz definiendo tus propias claves seguras para:
- **Zona horaria:** `TZ`, `GENERIC_TIMEZONE`
- **PostgreSQL:** `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`
- **Evolution API Server & Auth:** `SERVER_TYPE`, `SERVER_PORT`, `SERVER_URL`, `CORS_ORIGIN`, `CORS_METHODS`, `CORS_CREDENTIALS`, `AUTHENTICATION_TYPE`, `AUTHENTICATION_API_KEY`, `AUTHENTICATION_EXPOSE_IN_FETCH_INSTANCES`
- **Evolution Database & Redis:** `DATABASE_ENABLED`, `DATABASE_PROVIDER`, `DATABASE_CONNECTION_URI`, `DATABASE_CONNECTION_CLIENT_NAME`, `DATABASE_SAVE_DATA_*`, `CACHE_REDIS_ENABLED`, `CACHE_REDIS_URI`, `CACHE_REDIS_PREFIX_KEY`, `CACHE_REDIS_SAVE_INSTANCES`, `CACHE_LOCAL_ENABLED`
- **Sesión y Logs:** `DEL_INSTANCE`, `CONFIG_SESSION_PHONE_CLIENT`, `CONFIG_SESSION_PHONE_NAME`, `LOG_LEVEL`, `LOG_COLOR`, `LOG_BAILEYS`
