<p align="center">
  <img src="assets/banner.svg" alt="Claude Council: tres IAs distintas analizan tu decisión; Claude preside y decide" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Claude_Code-skill-D97757?style=flat-square" alt="Claude Code skill">
  <img src="https://img.shields.io/badge/Codex-OpenAI-10A37F?style=flat-square" alt="Codex">
  <img src="https://img.shields.io/badge/Gemini-Google-5B8CFF?style=flat-square" alt="Gemini">
  <img src="https://img.shields.io/badge/API_keys-none-3DDC97?style=flat-square" alt="No API keys">
  <img src="https://img.shields.io/github/license/josem9507/claude-council?style=flat-square&color=8E98B8" alt="MIT license">
</p>

<h1 align="center">Claude Council 🏛️</h1>

**Tres IAs distintas analizan tu decisión. Claude preside y da el veredicto.**

[English version](README.en.md)

Cuando le preguntas algo a una sola IA, recibes una sola opinión, con sus puntos ciegos. Este *skill* para [Claude Code](https://claude.com/claude-code) le hace la misma pregunta a **Claude**, a **Codex (OpenAI)** y a **Gemini (Google, vía Antigravity CLI)**. Cada uno responde por su cuenta y después Claude, como presidente, te dice:

- en qué coinciden los tres (señal fuerte),
- en qué discrepan y con quién se queda, y por qué,
- qué vieron los otros que Claude no había visto,
- y cuál es el primer paso concreto.

**Puede ser 100 % gratis:** usa tu cuenta gratuita de ChatGPT y tu cuenta de Google. No necesitas ninguna clave de API.

---

## ¿Por qué tres modelos distintos?

La idea viene del [LLM Council de Andrej Karpathy](https://github.com/karpathy/llm-council): varios modelos responden, se revisan entre ellos y un "presidente" sintetiza. Hay versiones populares que hacen esto con **cinco copias de Claude** con personalidades distintas. El problema es que cinco copias del mismo modelo tienen los mismos puntos ciegos.

Aquí son **tres modelos de tres empresas distintas**, entrenados de forma distinta, que se equivocan de formas distintas. Cuando coinciden, puedes confiar más. Cuando no, sabes exactamente dónde mirar.

| | Copias de un solo modelo | Claude Council |
|---|---|---|
| Modelos | 5 × Claude | Claude + GPT + Gemini |
| Diversidad real de errores | Baja | Alta |
| Llamadas por pregunta | 11 | 2 (4 si hay desacuerdo) |
| Quién decide | Votación / síntesis | Claude, por calidad del argumento |
| Verifica datos contra tu código | No | Sí |

---

## Cómo funciona

```
          Tu pregunta
              │
     Claude reúne el contexto
     (y quita claves y secretos)
              │
   ┌──────────┼──────────┐
   ▼          ▼          ▼
 Claude     Codex      Gemini      ← responden por separado
 (primero,  (OpenAI)   (Google)       y en paralelo,
 sin ver a                            en modo solo lectura
 los otros)
   └──────────┼──────────┘
              ▼
   ¿Recomiendan cosas distintas? ──sí──► debate: cada uno critica
   (o pides "debate a fondo")             las 3 respuestas anónimas
              │
              ▼
   Claude verifica los datos y da el veredicto
```

---

## Instalación paso a paso (sin saber programar)

> 💡 **Lo más fácil:** instala Claude Code (paso 1) y pégale esto:
> *"Instálame el skill de este repositorio: https://github.com/josem9507/claude-council — sigue el README paso a paso y guíame en lo que tenga que hacer yo."*
> Claude hace casi todo. Solo tendrás que iniciar sesión en tus cuentas cuando te lo pida.

Si prefieres hacerlo a mano:

### Paso 1 — Claude Code
Descárgalo desde [claude.com/claude-code](https://claude.com/claude-code) e inicia sesión con tu cuenta de Claude.

### Paso 2 — Node.js
Es un programa que necesitan las otras dos herramientas.
- **Windows:** abre *PowerShell* y pega:
  ```powershell
  winget install OpenJS.NodeJS.LTS
  ```
- **Mac:** descarga el instalador "LTS" de [nodejs.org](https://nodejs.org) y ábrelo.

Cierra la terminal y ábrela de nuevo para que reconozca Node.

### Paso 3 — Codex (OpenAI) · gratis con tu cuenta de ChatGPT
**Opción A, la más fácil:** instala la [app de escritorio de Codex](https://chatgpt.com/codex) e inicia sesión con ChatGPT. El skill la encuentra solo.

**Opción B, por terminal:**
```bash
npm install -g @openai/codex
codex login
```
Se abre el navegador. Elige **"Sign in with ChatGPT"** y entra con tu cuenta.

### Paso 4 — Google
Desde junio de 2026, Google reemplazó el Gemini CLI gratuito por **Antigravity CLI** (`agy`), que usa los modelos Gemini y es gratis con una cuenta personal de Google (@gmail.com). Las cuentas de trabajo o del colegio no sirven.

1. Instálalo con el instalador oficial de Google:
   - **Windows** (PowerShell):
     ```powershell
     irm https://antigravity.google/cli/install.ps1 | iex
     ```
   - **Mac**:
     ```bash
     curl -fsSL https://antigravity.google/cli/install.sh | bash
     ```
2. Cierra la terminal y abre una nueva.
3. Escribe `agy` y pulsa Enter. Elige colores y modo de pantalla (da igual cuáles) y, cuando pregunte si confías en la carpeta, di que sí.
4. Se abre el navegador: inicia sesión con tu cuenta personal de Google.
5. Escribe `/quit` para salir. La sesión queda guardada.

### Paso 5 — Instalar el skill
Descarga este repositorio (botón verde **Code → Download ZIP**), descomprímelo y, dentro de la carpeta:
- **Windows:** `powershell -ExecutionPolicy Bypass -File .\install.ps1`
- **Mac / Linux:** `bash install.sh`

### Paso 6 — Comprobar que todo funciona
```bash
bash ~/.claude/skills/council/ask.sh --check
```
Debes ver:
```
  ✅ codex: ready
  ✅ google: ready
```
Si algo sale con ❌, el mensaje explica qué falta. Mira también [Problemas frecuentes](#problemas-frecuentes).

---

## Uso

En Claude Code, escribe tu pregunta y añade **"consejo"** o **"council"**:

> *Consejo: ¿migramos la API de REST a GraphQL o nos quedamos como estamos? El equipo es de 3 personas.*

También se activa solo cuando hay una decisión real con pros y contras ("¿A o B?", "¿vale la pena…?"). No se activa para preguntas simples ni para tareas.

### Dos modos

| Modo | Pregunta | Cuándo |
|---|---|---|
| **Decisión** | "¿Qué hacemos?" | Una decisión real: elegir entre opciones, arquitectura, estrategia |
| **Revisión** | "¿Qué está mal en lo que hicimos?" | Cuando Claude termina algo importante (código, un plan, un diseño), antes de darlo por listo. O cuando dices *"que lo revise el consejo"* |

En **modo revisión**, Codex y Gemini buscan fallos: errores, problemas de seguridad, casos que se rompen, supuestos equivocados. **Claude comprueba cada hallazgo** (lo reproduce, corre la prueba, lee la línea). Arregla los reales, descarta los falsos con evidencia y te entrega una tabla con cada hallazgo, quién lo encontró y qué se hizo.

Escribe **"debate a fondo"** si quieres que se critiquen entre ellos aunque estén de acuerdo.

### ¿Cómo saben de qué hablamos?

Codex y Gemini no ven tu conversación con Claude. Por eso Claude les arma un **paquete de contexto** en una carpeta aparte:
- **un resumen**: tu objetivo, tus restricciones, lo que ya se decidió y por qué, y lo que está fuera de discusión;
- **los archivos relevantes**, y en modo revisión el cambio completo (el *diff*) y cómo se probó;
- **la pregunta.**

Trabajan en esa carpeta y no en tu proyecto, y antes de enviarlo el script revisa el paquete en busca de claves.

Ejemplo de salida:

```
## Consejo: REST vs GraphQL

Veredicto: Quedarse en REST y añadir un endpoint agregado para la pantalla lenta.

### En qué coinciden
- El problema real son 6 llamadas en cascada en una sola pantalla, no REST en sí.

### Dónde discrepan
- Migración: Gemini propone GraphQL ya; Codex y Claude no → me quedo con
  no migrar: con 3 personas, el costo de mantener ambos durante la transición
  es mayor que el beneficio.

### Lo que aportaron los otros
- Codex vio que el cliente móvil cachea por URL; GraphQL rompería esa caché.

### Primer paso
Medir la pantalla lenta y crear GET /dashboard/summary.
```

---

## 🔐 Seguridad y claves (léelo)

**La versión gratuita no usa ninguna clave de API.** Inicias sesión con tu cuenta en cada herramienta, igual que en su web. Cada una guarda esa sesión en una carpeta de tu usuario, fuera de cualquier proyecto:

| Herramienta | Dónde guarda tu sesión | ¿Está en este repo? |
|---|---|---|
| Codex | `~/.codex/auth.json` | ❌ Nunca |
| Google | `~/.gemini/` (carpeta de Antigravity) | ❌ Nunca |

Reglas de oro:

1. **Nunca compartas esos archivos** ni los subas a GitHub, ni los pegues en un chat. Quien los tenga puede usar tu cuenta.
2. **Si crees que se filtró una sesión**, ciérrala desde la web (ChatGPT → *Settings → Security → Log out of all devices*; Google → [myaccount.google.com/security](https://myaccount.google.com/security)) y vuelve a iniciar sesión.
3. **El skill nunca lee ni guarda claves.** El script solo llama a las herramientas oficiales.
4. **Claude quita los secretos antes de preguntar.** El skill le ordena no enviar nunca claves, contraseñas, `.env` ni datos personales a los otros modelos, y reemplazarlos por `<REDACTED>`.
5. **En una carpeta aparte y en solo lectura.** Codex y Gemini arrancan en una carpeta aparte con solo el paquete de contexto, no en tu proyecto. Claude solo los pone en tu carpeta si tú lo autorizas. Están en modo solo lectura, así que no pueden cambiar nada. **Ojo:** eso no es un muro. El modo solo lectura impide escribir, no leer, así que en teoría podrían abrir otros archivos de tu computador. No guardes secretos sueltos en archivos de texto.
6. **Freno automático.** Si la pregunta o el paquete de contexto parecen contener una clave (OpenAI, Google, GitHub, AWS, contraseñas en URLs…), o hay algo que no pudo revisar, el script no envía nada. Tampoco muestra la clave en el aviso.

### ⚠️ Privacidad: lo que envías sale de tu computadora
Tu pregunta y el contexto que Claude añade se envían a OpenAI y a Google. En los planes gratuitos, **esas empresas pueden usar tus conversaciones para mejorar sus modelos**. Por eso:
- **Desactiva el entrenamiento:**
  - **ChatGPT/Codex:** en [chatgpt.com](https://chatgpt.com) → *Settings → Data controls* → apaga **"Improve the model for everyone"**. Se aplica también a Codex.
  - **Antigravity:** en la configuración de Antigravity, apaga **Telemetry**. Aun así, Google puede revisar las conversaciones del plan gratuito.
- **No lo uses con código o datos de tu empresa** sin permiso. Para eso, usa planes empresariales.

### ¿Y si quiero usar claves de API? (opcional, de pago)
Solo si ya pagas una API y prefieres usarla:

1. Crea la clave en la web oficial: [platform.openai.com/api-keys](https://platform.openai.com/api-keys) (OpenAI, requiere saldo prepagado) o [aistudio.google.com/apikey](https://aistudio.google.com/apikey) (Google).
2. **Guárdala como variable de entorno, nunca en un archivo del proyecto:**
   - Windows (PowerShell): `setx OPENAI_API_KEY "pega-tu-clave"` y abre una terminal nueva.
   - Mac: añade `export OPENAI_API_KEY="pega-tu-clave"` a `~/.zshrc`.
   (Para Google la variable se llama `GEMINI_API_KEY`.)
3. Ponle un **límite de gasto** en la web del proveedor.
4. Si una clave se filtra, **bórrala en la web** de inmediato y crea otra. Borrarla de GitHub no basta: los bots escanean GitHub en segundos.

---

## Problemas frecuentes

**`codex: not working`**: abre Codex (la app o `codex` en la terminal) y comprueba que tienes la sesión iniciada. En el plan gratuito puedes haber llegado al límite de uso: escribe `/status` dentro de Codex para ver cuánto te queda.

**`google: not working`**: abre una terminal, escribe `agy` y comprueba que tienes la sesión iniciada. El plan gratuito tiene una cuota **semanal**: si se acaba, el consejo sigue funcionando con Claude y Codex hasta que se renueve. Las cuentas de Google Workspace (trabajo/colegio) no tienen acceso.

**Tarda mucho:** cada modelo tiene 5 minutos. Para cambiarlo: `COUNCIL_TIMEOUT=600`.

**Solo quiero dos miembros:** `COUNCIL_MEMBERS="codex"` (o `"google"`).

**Mac: `timeout: command not found`**: no pasa nada, el script funciona sin él. Si quieres el límite de tiempo: `brew install coreutils`.

---

## Créditos

- Idea original: [LLM Council](https://github.com/karpathy/llm-council) de Andrej Karpathy.
- Inspirado en el skill [llm-council](https://github.com/aiwithremy/claude-skills-llm-council) de Ole Lehmann, que usa varias copias de Claude. Esta versión usa modelos de verdad distintos.

## Licencia

[MIT](LICENSE): úsalo, modifícalo y compártelo libremente.
