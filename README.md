# CallAI — Recepcionista & Agente de Turnos 24/7

Infraestructura y plantillas operativas de **CallAI** para atención automática por WhatsApp (texto + notas de voz) con IA.

---

## Estructura del Proyecto

```text
CallAI/
├── docker-compose.yml          # Infraestructura Docker (n8n + Evolution API + Postgres + Redis)
├── .env                        # Variables locales y credenciales (ignorado por Git)
├── docs/
│   └── BP.md                   # Business Plan de 14 días, precios y guiones de venta
├── scripts/
│   ├── conectar-whatsapp.ps1   # Crea instancia en Evolution API y abre el QR
│   └── configurar-webhook.ps1  # Vincula Evolution API con el webhook interno de n8n
├── workflows/
│   ├── recepcionista-base.json        # Día 1: Flujo base WhatsApp (Texto + Audios)
│   ├── recepcionista-dia2-agenda.json # Día 2: Flujo maestro (Memoria + Google Calendar + Google Sheets)
│   └── recordatorio-24h.json          # Día 2: Recordatorio automático diario 24 hs antes del turno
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

# Ver estado de los servicios
docker compose ps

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

1. Cobrar el **50% de seña**.
2. Duplicar `clientes/_plantilla` con el nombre del negocio (ej. `clientes/clinica-central`) y completar `onboarding.md`.
3. Crear su instancia de WhatsApp y escanear su QR:
   ```powershell
   .\scripts\conectar-whatsapp.ps1 -InstanceName "clinica-central"
   ```
4. Importar/duplicar el workflow maestro en `n8n` (a partir de `workflows/recepcionista-dia2-agenda.json` y `workflows/recordatorio-24h.json`), conectar su Google Calendar y Google Sheets, cargar el prompt del rubro desde `prompts/` con los datos del cliente, poner `MODO_SEGURO_PREFIJO = false` (si es número dedicado del negocio) y publicar.
5. Conectar el webhook de la instancia hacia `n8n`:
   ```powershell
   .\scripts\configurar-webhook.ps1
   ```

---

## Variables Requeridas en `.env` (Referencia sin valores)

Al desplegar en una máquina nueva o VPS, crear un archivo `.env` en la raíz definiendo tus propias claves seguras para:
- **Zona horaria:** `TZ`, `GENERIC_TIMEZONE`
- **PostgreSQL:** `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`
- **Evolution API Server & Auth:** `SERVER_TYPE`, `SERVER_PORT`, `SERVER_URL`, `CORS_ORIGIN`, `CORS_METHODS`, `CORS_CREDENTIALS`, `AUTHENTICATION_TYPE`, `AUTHENTICATION_API_KEY`, `AUTHENTICATION_EXPOSE_IN_FETCH_INSTANCES`
- **Evolution Database & Redis:** `DATABASE_ENABLED`, `DATABASE_PROVIDER`, `DATABASE_CONNECTION_URI`, `DATABASE_CONNECTION_CLIENT_NAME`, `DATABASE_SAVE_DATA_*`, `CACHE_REDIS_ENABLED`, `CACHE_REDIS_URI`, `CACHE_REDIS_PREFIX_KEY`, `CACHE_REDIS_SAVE_INSTANCES`, `CACHE_LOCAL_ENABLED`
- **Sesión y Logs:** `DEL_INSTANCE`, `CONFIG_SESSION_PHONE_CLIENT`, `CONFIG_SESSION_PHONE_NAME`, `LOG_LEVEL`, `LOG_COLOR`, `LOG_BAILEYS`
