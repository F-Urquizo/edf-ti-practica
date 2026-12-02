# Política de uso de Claude Code en TI de EDF (borrador)

> Ejemplo de la Sesión 5, sobre la tabla de la lámina 15. Lo marcado **[pendiente]** lo decide
> EDF. La aprueba quien en EDF decide; hasta entonces no aplica.

## 1. Datos que nunca salen hacia el modelo
- Credenciales, llaves, tokens y archivos `.env*` (deny en la configuración administrada).
- Datos personales de clientes y expedientes de PLD.
- Información financiera real, salvo con una cuenta y un uso aprobados: **[pendiente]** qué cuenta y quién aprueba.
- Para diseñar y practicar: datos ficticios o anonimizados y roles de base de datos de solo lectura.
- Quién define y mantiene la lista: Cumplimiento y Legal, con la LFPDPPP y la normativa de PLD. **[pendiente]** responsable.

## 2. Modos permitidos
- Modo plan antes de cualquier cambio grande.
- Bypass (`--dangerously-skip-permissions`): **[pendiente]** prohibido para todos, o solo en un contenedor desechable.
  El borrador lo prohíbe (`disableBypassPermissionsMode`).
- Sin nadie enfrente (`claude -p`, cron, CI): siempre con `--allowedTools` y `--max-turns`.

## 3. MCP y hooks: quién aprueba
- MCP nuevo: lo aprueba **[pendiente]** (rol), con credencial de solo lectura y de una cuenta de servicio de EDF.
  **[pendiente]** lista de permitidos o cualquiera de proyecto.
- Hooks: solo los que publica TI como administrados (`allowManagedHooksOnly`). **[pendiente]** si también se permiten los del repo.
- Todo hook o MCP se revisa como cualquier script antes de aceptarlo de un repo ajeno.

## 4. Qué se registra y dónde
- Cada acción de Claude: fecha, usuario, sesión, herramienta y sobre qué (archivo o comando). Nunca el contenido.
- Hoy en `bitacora/` de cada laptop; en serio, en el repositorio central de logs: **[pendiente]** cuál y retención.
- Cada cambio entra por PR, con revisión de Claude en CI y aprobación de una persona que no lo escribió.
  Protección de `main` con la revisión como check obligatorio.

## 5. Persona nueva, primer día
- Cuenta de la organización (`forceLoginMethod`), configuración administrada instalada por MDM/GPO, el plugin `edf-ti` y el repo del equipo.
- **[pendiente]** quién lo entrega y en cuánto tiempo debe estar trabajando.

## 6. Uso y modelos
- Modelo por tarea: Opus para planear, Sonnet para implementar, Haiku para auditorías repetitivas.
- Tope en todo lo desatendido (`--max-turns`, subagentes con límite).
- **[pendiente]** límite por persona, quién revisa el consumo y con qué frecuencia.

## Anexo: borrador de configuración administrada
Archivo: [`managed-settings.ejemplo.json`](managed-settings.ejemplo.json). Se instala como `managed-settings.json` en:
- macOS: `/Library/Application Support/ClaudeCode/`
- Linux y WSL: `/etc/claude-code/`
- Windows: `C:\Program Files\ClaudeCode\`

Ojo: con `allowManagedHooksOnly`, los hooks del repo (`.claude/hooks/`) dejan de correr; la bitácora
debe publicarse como hook administrado (`/opt/edf/claude/bitacora.sh` es un ejemplo de ruta). **[pendiente]**
dónde vive ese script en Windows.
