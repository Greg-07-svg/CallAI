# Manual de Calle — Prospección, Demo y Cierre (Día 3+)

> **Objetivo diario innegociable:** **30 contactos nuevos por día** (15 por Instagram/WhatsApp + 15 por Google Maps o visita presencial). Sin volumen no hay cierres.
> **Registro diario:** Abrí `docs/tracker-prospeccion.xlsx` en Excel (tiene una pestaña con prospectos relevados y otra para control de clientes y cobranzas mensuales).

---

## 1. Cómo filtrar prospectos que SÍ pagan (en 20 segundos)

Buscá en Google Maps e Instagram de tu ciudad: `"odontología"`, `"estética corporal"`, `"centro odontológico"`, `"kinesiología"`, `"dermatología"`, `"inmobiliaria"`.

**Señales de prospecto ideal (Luz Verde):**
- Tiene link a WhatsApp (`wa.me` o número directo) en su biografía de Instagram o Google Maps.
- Sube historias o publicaciones activas (significa que invierte y tiene flujo de consultas).
- **NO** tiene turnera web moderna o en sus comentarios de Instagram la gente escribe *"Info" / "Precio"* y le responden horas después *"Te mandamos MD"*.

---

## 2. Ejecución de la Demo ("Caballo de Troya")

Nunca vendas "inteligencia artificial" ni nombres `n8n`. Vendés **turnos agendados mientras atienden o duermen**.

### Opción A — Por WhatsApp / Instagram (En frío)
1. **Primer toque (Texto corto o Audio de 20 seg — el audio convierte 3 veces más porque nota que sos real y de su misma ciudad):**
   > *"¡Hola! ¿Cómo están? Soy Gregorio, de acá de la ciudad. Vi que reciben bastantes consultas por turnos en Instagram/WhatsApp. Armé una prueba para clínicas de acá de una recepcionista por WhatsApp que escucha audios, responde precios y agenda los turnos directo en Google Calendar las 24 hs sin pisar horarios. ¿Les paso mi número de prueba para que le manden un audio de 15 segundos y vean cómo agenda?"*
2. **Cuando te responde *"Dale, pasame"*:**
   - Copiás el número de teléfono del dueño/encargado (ej. `549351...`).
   - En `n8n` -> nodo `2. Filtro, Config y Memoria`, lo agregás en `NUMEROS_DEMO_PERMITIDOS = ['549351...']` (y si querés sorprenderlo en 30 segundos, ponés el nombre de su clínica en `NOMBRE_NEGOCIO`) y guardás.
   - Le decís: *"Listo, escribile o mandale un audio a este mismo número como si fueras un paciente pidiendo precio de limpieza y turno para mañana."*

### Opción B — Presencial (La más rápida para cerrar en el día)
- Horario ideal: **10:30 a 12:00** o **16:30 a 18:00** (evitá las 9:00 AM y el cierre).
- Llevás tu notebook o dejás tu PC prendida en tu casa con Docker corriendo y tu celular en la mano.
- En el mostrador: *"Hola, ¿cómo va? Soy Gregorio, trabajo con consultorios de acá de la zona. No te saco ni 2 minutos: ¿quién maneja hoy el WhatsApp de turnos cuando están atendiendo pacientes o después de las 7 de la tarde?"*
- Le mostrás en vivo en **tu celular** (o habilitando el suyo) cómo mandás un audio real y en 5 segundos el turno aparece creado en la app de **Google Calendar**.

---

## 3. Respuestas Exactas a las 6 Objeciones Clásicas

### 1) *"¿Y si yo o mi secretaria queremos contestarle a un paciente? ¿El bot se pisa con nosotros?"*
> *"Cero. Ya viene con detección de intervención humana: en el segundo en que vos o tu secretaria responden manualmente desde el celular del consultorio (texto, audio o foto), el asistente detecta que tomó el control una persona y **se pausa solo durante 4 horas en ese chat** para no interrumpirlos. Con el resto de los pacientes sigue atendiendo normal."*

### 2) *"¿Me pueden bloquear el número de WhatsApp por usar esto?"*
> *"Meta bloquea números cuando hacen spam masivo en frío a gente que no los agendó. Este sistema **jamás hace spam**: solo le responde a pacientes que te escriben primero a vos, y manda recordatorios únicamente a los pacientes que ya reservaron turno, con demora natural. Usa exactamente la misma vinculación oficial de WhatsApp Web."*

### 3) *"¿Y si la IA inventa precios, promete descuentos o da un diagnóstico médico?"*
> *"Trabaja con reglas cerradas que cargamos juntos en la ficha de alta: solo informa los servicios, precios y obras sociales que vos apruebes. Tiene prohibido dar diagnósticos médicos o inventar promociones; si un paciente plantea una urgencia o algo fuera de lista, le toma los datos y te deja el aviso para que lo atienda una persona."*

### 4) *"Nosotros no usamos Google Calendar, anotamos en cuaderno / planilla"*
> *"Mejor todavía, no tenés que comprar ningún software. Google Calendar ya viene gratis en el celular que tenés en la mano. Yo te lo dejo abierto y sincronizado en el teléfono de recepción y en el tuyo: cada turno nuevo te aparece como una notificación con nombre, servicio y WhatsApp del paciente, y además te queda todo respaldado en una planilla de Excel/Google Sheets."*

### 5) *"¿Cuánto cuesta y qué incluye el abono mensual?"*
> *"La instalación completa a medida de tu negocio sale **\$200 USD** (o equivalente en pesos): se abona **50% para arrancar** y el otro **50% recién a las 48 hs cuando ya está andando en tu WhatsApp**. Y el mantenimiento mensual es de **\$80 USD/mes**, que te cubre todo: servidor encendido 24/7, inteligencia artificial para texto y audios, recordatorios automáticos 24 hs antes de cada turno para que no te falten pacientes, cambios de precios cuando me pidas y soporte directo conmigo. Si cerramos esta semana, el primer mes de abono te queda bonificado al 50%."*

### 6) *"Es caro / Déjamelo pensar"*
> *"Pensalo así: ¿cuánto vale un solo tratamiento o paciente que hoy te escribe un sábado a la tarde o a las 10 de la noche, no le contestan hasta el lunes y se va a otro consultorio? ¿O un hueco vacío de alguien que se olvidó del turno? Con **1 o 2 turnos por mes** que el sistema te salve o te agende fuera de hora, se paga solo todo el mes. Y tenés **garantía de 14 días**: si en dos semanas no te atiende consultas ni te agenda turnos reales, no pagás el abono."*

---

## 4. Checklist apenas te dicen "Dale, avancemos"

1. **Cobrar el 50% de seña en el acto** (Transferencia ARS / MercadoPago / Efectivo USD). *Regla de oro: no se configura nada sin seña.*
2. Completar en 10 minutos los 6 puntos con el cliente.
3. En tu terminal, correr:
   ```powershell
   .\scripts\nuevo-cliente.ps1 -Slug "nombre-local" -NombreNegocio "Nombre Real del Local" -Rubro "odontologia"
   ```
4. Volcar sus precios y horarios en `clientes/nombre-local/onboarding.md` y en el nodo `2. Filtro, Config y Memoria` de su workflow generado, conectar su Calendar/Sheets y escanear su QR en 48 hs para cobrar el **50% restante**.
