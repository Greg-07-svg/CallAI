# Business Plan (BP) de Guerra — CallAI (14 Días)

> **Objetivo:** Generar caja rápida en 1 a 2 semanas vendiendo un servicio B2B de alto valor percibido a comercios/organizaciones de tu ciudad en Argentina, con **inversión inicial $0** hasta cobrar el primer cliente, para luego reinvertir las ganancias.

---

## 1. La Decisión Estratégica (Qué vamos a vender)

### Servicio: **CallAI — Recepcionista & Agente de Turnos 24/7 (WhatsApp + Audios + Agenda)**
En Argentina, el 90% de los comercios y clínicas pierden plata todos los días por dos motivos:
1. **Tardan en responder mensajes/audios** (o no contestan fuera de horario / fines de semana) y el cliente se va a la competencia.
2. **Ausentismo en turnos** (la gente reserva y no va porque nadie les confirmó el día anterior).

> **¿Por qué arrancamos por WhatsApp + Audios y NO por llamadas telefónicas SIP desde el día 1?**
> Comprar números telefónicos argentinos (+54), configurar troncales SIP y pagar minutos de voz en USD (Twilio/Vapi/ElevenLabs) requiere capital inicial y validaciones lentas.
> **WhatsApp + transcripción/respuesta de audios** cuesta **$0**, se arma en 48 horas con tu perfil técnico y es exactamente el canal donde ya está el 100% de tus clientes. Las llamadas de voz con IA quedan como **Plan Pro (Upsell)** en la Semana 3, financiado con la caja que generes ahora.

---

## 2. Mercado Objetivo (Quién SÍ tiene plata y paga en Argentina)

No le vendas a negocios chicos sin margen (kioscos, bares chicos, ropa minorista de bajo ticket). Apuntá a rubros donde **un solo cliente recuperado paga todo tu servicio**:

| Prioridad | Rubro | Dolor principal | Valor de 1 cliente para ellos |
| :--- | :--- | :--- | :--- |
| **1 (Foco)** | **Odontólogos privados y Centros de Estética** | Consultas por Instagram/WhatsApp sin responder + pacientes que faltan al turno. | $50 a $500+ USD por tratamiento. |
| **1 (Foco)** | **Clínicas / Consultorios médicos / Kinesiología** | Recepcionistas colapsadas que no dan abasto con el WhatsApp. | Alto volumen de turnos diarios. |
| **2** | **Inmobiliarias y Automotoras / Concesionarias** | Leads de portales/redes que se enfrían si no se responden en < 5 minutos. | Comisiones de $500 a $3.000+ USD. |
| **3** | **Talleres mecánicos grandes / Canchas / Gimnasios** | Preguntas repetitivas de precios, horarios y disponibilidad. | Recurrencia y volumen constante. |

---

## 3. Oferta Irresistible y Estructura de Precios

En Argentina el cliente cuida el bolsillo: tenés que vender **retorno de inversión inmediato** y **cero riesgo**.

### Precios sugeridos (referencia en USD / equivalente ARS al MEP o Blue del día)
- **Setup / Implementación Inicial (Pago único):** **$180 a $250 USD**
  - *Condición de cobro:* **50% de seña para arrancar** (con eso cubrís cualquier costo técnico) y **50% contra entrega a las 48–72 hs**.
- **Abono Mensual (Mantenimiento + IA + Soporte):** **$80 a $100 USD/mes**
  - *Gancho de lanzamiento:* Primer mes bonificado al 50% o incluido en el setup si cierran en la semana.
- **Garantía Anti-Excusas:** *"Si en 14 días el asistente no te responde consultas ni te agenda turnos reales en tu calendario, te devolvemos el abono / no pagás el mes."*

### Meta Financiera a 14 Días
- **Escenario Conservador (5 clientes):** 5 × $180 USD = **$900 USD** de caja inmediata + **$400 USD/mes** recurrentes.
- **Escenario Objetivo (8 clientes):** 8 × $220 USD = **$1.760 USD** de caja inmediata + **$720 USD/mes** recurrentes.
- **Escenario Agresivo (12 clientes):** 12 × $250 USD = **$3.000 USD** de caja inmediata + **$1.080 USD/mes** recurrentes.

---

## 4. Stack Técnico de Costo $0 (Hasta cobrar)

Todo corre inicialmente en tu PC o en tiers gratuitos. **No gastás 1 peso hasta tener la seña en tu cuenta.**

| Componente | Herramienta Costo $0 | Rol en el sistema | Cuándo escalar (con plata del cliente) |
| :--- | :--- | :--- | :--- |
| **Orquestador** | **n8n** (local en Docker) | Conecta WhatsApp, IA y Calendario. | VPS ($5–$10 USD/mes) al cerrar Cliente #1. |
| **WhatsApp** | **Evolution API** (Docker, gratis) | Conecta el WhatsApp del negocio vía QR en 1 minuto. | WhatsApp Cloud API oficial si el cliente pide verificación verde. |
| **Cerebro IA** | **Gemini API (Free Tier)** / **Groq** | Responde consultas, califica al cliente y extrae datos del turno. | Plan pago por consumo ($5–$15 USD/mes para varios clientes). |
| **Audios** | **Groq Whisper (Free Tier)** | Transcribe audios que mandan los clientes por WhatsApp. | Incluido en el mismo flujo. |
| **Agenda y Datos** | **Google Calendar + Google Sheets** | Agenda turnos reales y guarda leads/clientes sin costo. | CRM dedicado solo si el cliente ya usa uno. |

---

## 5. Plan de Ejecución Día por Día (14 Días)

### Fase 1: Armar el Arma (Días 1 y 2)
- **Día 1:** Levantar Docker con `n8n` + `Evolution API` en tu máquina. Conectar un número de prueba (tu chip secundario o WhatsApp personal de pruebas) y probar envío/recepción de mensajes + transcripción de audios con Groq/Gemini.
- **Día 2:** Terminar el **Template Maestro** en n8n:
  1. Recibe texto o audio.
  2. Lee las preguntas frecuentes del negocio (precios base, horarios, dirección, servicios).
  3. Consulta disponibilidad real en **Google Calendar**.
  4. Agenda el turno, guarda el contacto en **Google Sheets** y manda confirmación.
  5. Recordatorio automático 24 hs antes del turno para bajar el ausentismo.
  - *Entregable:* Una **Demo en vivo** lista para que el dueño de cualquier local la pruebe desde su propio celular en 30 segundos.

### Fase 2: Prospección de Guerra (Días 3 al 7)
*Regla del jefe: No hagas logo, no hagas página web, no hagas tarjetas. Salí a hablar con dueños.*
- **Meta diaria:** Contactar **30 negocios por día** (Google Maps + Instagram de tu ciudad + caminar zonas comerciales clave).
- **Estrategia "Caballo de Troya":** Antes de hablar con un buen prospecto (ej. una clínica estética), duplicás el prompt con los datos públicos de su Instagram/Google Maps y le escribís o vas presencialmente para que pruebe **su propio asistente ya funcionando**.
- **Días 5–7:** Reuniones presenciales o videollamadas de **15 minutos**. Mostrás la demo en vivo en su celular. Cerrás con seña del **50%** en el momento (transferencia / MercadoPago / efectivo USD).

### Fase 3: Entrega Express y Multiplicación (Días 8 al 11)
- **Entrega en 48 hs:** Como ya tenés el template en n8n, clonar el sistema para cada cliente nuevo te lleva **2 a 3 horas** (cargar sus precios, horarios, conectar su QR de WhatsApp y su Google Calendar).
- **Cobro del 50% restante** al dejarlo andando.
- **Con el primer cobro:** Contratás un VPS barato (Hetzner / Contabo / DigitalOcean, ~$6 USD/mes) para que los bots corran 24/7 en la nube y no dependan de tu PC.
- **Pedir referidos en caliente:** A cada cliente satisfecho en el día 2 de uso le decís: *"Si me pasás el contacto de otro colega o local que necesite esto y cierra, te bonifico el próximo mes"*.

### Fase 4: Consolidación y Caja para Reinvertir (Días 12 al 14)
- Revisar métricas de los bots instalados (cuántos mensajes respondieron y cuántos turnos agendaron en sus primeros días).
- Sacar capturas de pantalla de resultados reales (testimonios / casos de éxito locales).
- Separar la caja generada:
  - **20%** costos operativos (VPS + APIs).
  - **50%** fondo de reinversión (Meta Ads locales, telefonía SIP/Voz IA para subir el ticket a $400+ USD, o contratar un vendedor a comisión).
  - **30%** ganancia / reserva tuya.

---

## 6. Guion de Prospección (Listo para usar)

### Mensaje / Audio para WhatsApp o Instagram (Directo al dueño)
> *"Hola [Nombre / Equipo de X], ¿cómo va? Soy [Tu Nombre], de acá de [Tu Ciudad]. Estuve viendo su perfil y noté que manejan bastantes consultas por turnos/presupuestos. Les armé sin cargo una prueba de un asistente con IA que responde mensajes y audios por WhatsApp las 24 hs y agenda turnos directo en su Google Calendar para que no pierdan pacientes/clientes fuera de horario. ¿Te paso el número de prueba para que lo testees 30 segundos desde tu celu y me digas qué te parece?"*

### Si vas presencial (Aún más efectivo en tu ciudad)
1. Entrás en horario tranquilo (ej. 10:30 o 16:30), pedís hablar con el encargado/dueño.
2. *"No te quiero sacar más de 2 minutos. Armo sistemas de atención automática por WhatsApp para [rubro] acá en [ciudad]. ¿Cuántas consultas pierden por semana cuando están atendiendo o fuera de hora?"*
3. Sacás tu celular, le hacés mandar un audio al bot de demo y que vea en vivo cómo le responde y le agenda un turno en el calendario en 5 segundos.
4. Cerrás reunión o setup ahí mismo.

---

## 7. Reglas Operativas (Tu Jefe te mide por esto)

1. **Prohibido perfeccionar el código antes de vender.** El MVP del Día 2 tiene que funcionar bien, no ser perfecto.
2. **KPI diario innegociable:** 30 contactos nuevos por día durante los días 3 a 10. Sin volumen de prospección no hay cierres.
3. **Cero fiado:** No se instala en el WhatsApp del cliente sin el 50% de seña acreditado.
4. **Todo se documenta:** Cada cliente nuevo se clona de la misma plantilla para no reinventar la rueda.
