# Notas para el instructor — Sesión 5

Esta rama (`solucion-s5`) es solo para el instructor. Los alumnos parten de `upstream/s5-inicio`,
que es `solucion-s4` sin `NOTAS-INSTRUCTOR-S4.md` y con la sección "Sesión 5" del README.

> Como en las sesiones anteriores, aquí no se escriben valores de secretos.

Ramas:
- `s5-inicio` = `solucion-s4` − `NOTAS-INSTRUCTOR-S4.md` + sección "Sesión 5" del README. Nada más:
  hooks, `bitacora/` en `.gitignore`, esquema, `auditoria-ci.sh`, workflows y política los crean los alumnos.
- `solucion-s5` = `s5-inicio` + una pieza por commit: hooks y su registro, Avanzado A (`pre-push` y
  `bloquea-rfc`), esquema y `auditoria-ci.sh`, workflows, Avanzado B (política y managed-settings), estas notas.

Flujo de los alumnos (lámina 03 y README):
```bash
git fetch upstream s5-inicio
git checkout -b s5-<nombre> upstream/s5-inicio
git push -u origin s5-<nombre>
```
Docker no hace falta. En sus forks: **sin secretos y sin activar Actions**.

Versiones con las que se probó todo (1 dic 2026): Claude Code 2.1.334, Node 22.20.0,
bash 3.2.57 (macOS), shellcheck 0.10.0 (sin advertencias en los 5 scripts nuevos).
Pruebas en un clon nuevo con un repo bare local como `origin` (ningún push llegó a GitHub).

## 1. Qué hay en la solución

### Laboratorio A, Base
- `.claude/hooks/exige-auditoria.sh` y `.claude/hooks/bitacora.sh`: **idénticos** a las láminas 06 y 08.
- `.claude/settings.json`: llave `hooks` después de `permissions` (sin tocarlas): PreToolUse `Bash`,
  PostToolUse `*` y UserPromptSubmit (Avanzado). Comando: `bash "$CLAUDE_PROJECT_DIR/.claude/hooks/<x>.sh"`.
- `.gitignore`: `bitacora/`.

### Laboratorio A, Avanzado
- `.githooks/pre-push`: misma revisión con `git rev-parse --show-toplevel`. Se activa con
  `git config core.hooksPath .githooks`.
- `.claude/hooks/bloquea-rfc.sh`: regex `[A-ZÑ&]{3,4}` + 6 dígitos + 3 alfanuméricos, sin distinguir
  mayúsculas. Sale con 2 e imprime `{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","suppressOriginalPrompt":true}}`
  en stdout para que Claude Code **no repita el RFC** en el mensaje (ver sección 2).

### Laboratorio B, Base
- `docs/esquema-auditoria.json`: el de la lámina 09, completo.
- `scripts/auditoria-ci.sh`: el de la lámina 09 + encabezado, `set -euo pipefail`, `cd` a la raíz y
  una salida 1 explícita si no hay `structured_output` (la documentación pide revisarlo: si Claude no
  termina con una respuesta válida, el campo no viene).
- `.github/workflows/auditoria.yml`: el de la lámina 11 + `actions/setup-node@v4` con `node-version: 22`
  antes del `npm install -g` (la instalación por npm pide Node 22 o más nuevo).
- `.github/workflows/revision-pr.yml`: el de la lámina 10 con herramientas para comentar. En modo
  automatización (con `prompt`) Claude solo escribe en el log del job si no tiene con qué comentar.
  `claude_args`: `--max-turns 10 --allowedTools "mcp__github_inline_comment__create_inline_comment,Bash(gh pr comment:*),Bash(gh pr diff:*),Bash(gh pr view:*)"`.
  El prompt dice «Deja en el PR comentarios solo de bloqueantes y sugerencias, con archivo y línea. No cambies nada.»
  Si un alumno copia el de la lámina sin `--allowedTools`, el workflow es válido pero no comenta.

### Laboratorio B, Avanzado
- `docs/politica-claude-edf.md`: una página, secciones de la lámina 15, `[pendiente]` donde decide EDF.
- `docs/managed-settings.ejemplo.json`: igual a la lámina 12, con el deny de docker
  `Bash(docker compose down *-v*)` (atrapa `-v`, `--volumes` y `-t 5 -v`, probado en la Sesión 3; `-v *`
  no atrapaba `docker compose down -v` sin nada después). No se instaló en ninguna máquina.

## 2. Mensajes exactos (Claude Code 2.1.334, `claude -p`)

**Push sin reporte de hoy** (también con `cd scripts &&` antes: `$CLAUDE_PROJECT_DIR` se expande bien):
```
PreToolUse:Bash hook error: [bash "$CLAUDE_PROJECT_DIR/.claude/hooks/exige-auditoria.sh"]: Push bloqueado: no existe reportes/auditoria-2026-12-01.md. Corre la skill auditoria-diaria primero.
```
Aparece en `permission_denials` del JSON. Claude no reintenta y ofrece correr la auditoría.

**Push con reporte:** el hook deja pasar, pero la regla `ask` de la Sesión 1 (`Bash(git push *)`) sigue:
- Interactivo: sale el diálogo de permiso normal; el alumno aprueba y el push sube. **Es lo esperado.**
- `-p`: `Claude requested permissions to use Bash, but you haven't granted it yet.` (`--allowedTools` no le gana al `ask`).
- Sin el `ask` y con `--allowedTools "Bash(git push *)"`: `* [new branch] s5-prueba2 -> s5-prueba2` (verificado en el bare).

**Prompt con RFC:**
```
UserPromptSubmit operation blocked by hook:
[bash "$CLAUDE_PROJECT_DIR/.claude/hooks/bloquea-rfc.sh"]: Prompt bloqueado: parece contener un RFC. Quítalo o usa un dato ficticio.
```
- No llega al modelo: `num_turns: 0`, `total_cost_usd: 0`, 0 tokens.
- **Sin** `suppressOriginalPrompt` (la versión que suele escribir el alumno), el mensaje termina con
  `Original prompt: <el prompt completo, con el RFC>`. Buen punto para discutir: el dato no llegó al
  modelo, pero sí se queda en la pantalla, en el historial y en el transcript local.
- En `-p`, el bloqueo sale con código 0 y `is_error: false`: un script no se entera por el código de salida.

**Aviso al correr `-p` en una carpeta sin confianza** (clon nuevo, CI):
```
Ignoring 5 permissions.allow entries from .claude/settings.json: this workspace has not been trusted. ...
```
Los hooks sí corren; los `allow` del proyecto no. `auditoria-ci.sh` funciona igual porque trae su `--allowedTools`.

## 3. Salida esperada por laboratorio

### Laboratorio A, Base
1. Reiniciar `claude` y `/hooks`: aparecen PreToolUse (Bash) y PostToolUse (*). (La documentación dice
   que los cambios a hooks se recargan solos; reiniciar no hace daño y evita dudas.)
2. «haz push de mi rama» → el mensaje de arriba. Si ya existe `reportes/auditoria-<hoy>.md` de la
   Sesión 4 **de hoy**, no se bloquea: bórralo para la demo.
3. Auditoría (S4): `claude -p "Usa la skill auditoria-diaria" --allowedTools "Read,Grep,Glob,Write,Bash(./scripts/revisa-secretos.sh *),Bash(git status *)"`.
   ~60 s, ~0.55 USD. Reporte con `7 hallazgos` en la corrida de prueba (varía: 5 a 7). Luego el push pide
   permiso (el `ask`) y pasa.
4. `bitacora/claude-AAAA-MM-DD.jsonl`: una línea JSON por acción, todas válidas. Ejemplo de la auditoría
   (7 líneas): `Skill`, `Bash` (del subagente auditor), `Agent`, `SubagentHandback`, `Write` (ruta del
   reporte), `StructuredOutput`. **Sin contenido:** 0 coincidencias de los valores de `.env`,
   `config/.env.produccion` o de la llave. Las acciones del subagente quedan con la misma `sesion`.
   - El Bash bloqueado por el hook **no** aparece: PostToolUse solo corre si la herramienta corrió.
   - `fecha` va en UTC (`toISOString`) y el archivo usa la fecha local: después de las 18:00 en CDMX la
     línea dice el día siguiente. No es error.
   - `sobre` de un Bash es el comando completo: si alguien escribe un secreto en el comando, queda en la bitácora.

### Laboratorio A, Avanzado
- `pre-push` sin reporte: `Push bloqueado (pre-push): no existe reportes/auditoria-2026-12-01.md. ...`
  + `error: failed to push some refs`, salida 1.
- `git push --no-verify`: sube sin revisar (salida 0). Respuesta a «¿por qué la capa 3?».
- Con reporte: sube.
- RFC: ver sección 2. Prueba rápida sin Claude:
  `printf '{"prompt":"rfc GODE561231GR8"}' | bash .claude/hooks/bloquea-rfc.sh; echo $?` → 2.

### Laboratorio B, Base
- `./scripts/auditoria-ci.sh; echo "salida: $?"` en la rama tal cual: **`5 hallazgos altos` y `salida: 1`**.
  Los 5 secretos sembrados de la Sesión 1 salen como `alta` (`.env`, `config/.env.produccion`,
  `llaves/id_practica`, `scripts/notifica.sh`, `config/app.conf`). **Nadie verá salida 0 en el paso normal.**
- Token sembrado (`API_TOKEN="ghp_FAKE…"` en `scripts/rota-logs.sh`, sin commit): `6 hallazgos altos`, salida 1.
  Así se ve que el script detecta el nuevo. Luego `git checkout -- scripts/rota-logs.sh`.
- Salida 0: solo en un clon sin los 5 sembrados (probado: borra `.env`, `config/.env.produccion`,
  `llaves/`, el token de `notifica.sh` y la contraseña de `app.conf`) → `Sin hallazgos altos.`, salida 0,
  `altos: 0`, un hallazgo `baja`.
- `reportes/auditoria.json` trae `structured_output` en el nivel superior, junto a `result`, `total_cost_usd`, etc.
- `git status` limpio al final: `reportes/` y `bitacora/` están ignorados.

### Laboratorio B, Avanzado
- La política debe tener las 6 secciones del Prompt 4 y `[pendiente]` en lo no decidido.
- El borrador de managed-settings: revisar que use `permissions.disableBypassPermissionsMode: "disable"`,
  `allowManagedHooksOnly` y `forceLoginMethod` en el nivel superior (validado contra la documentación).

## 4. Fallas comunes
- **El hook no bloquea `git -C . push`** ni un push escrito de otra forma: el `case` busca el texto literal
  `git push`. Al revés, `echo "git push"` sí se bloquea. Es un hook didáctico, no una barrera completa:
  por eso existen las capas 2 y 3.
- **Claude propone crear el reporte a mano o quitar el hook** para que el push pase: no aprobar (lámina 16).
- **Un reporte de la Sesión 4 de otro día no sirve:** el nombre lleva la fecha de hoy.
- **`jq: command not found`** en Git Bash si Claude escribe el hook con jq: pedirle node (Prompt 1 ya lo dice).
- **El hook no corre:** ruta mal escrita en `settings.json` o JSON inválido. `/hooks` muestra lo cargado.
  Con `--bare`, `claude -p` se salta los hooks.
- **`auditoria-ci.sh` falla sin mensaje claro:** si `claude` termina por `--max-turns` o se niega, no hay
  `structured_output`; la solución lo dice y sale con 1. La versión del alumno (la de la lámina) imprime
  `undefined hallazgos altos`.
- **`Permission denied` al correr `./scripts/auditoria-ci.sh`:** falta `chmod +x` (en Git Bash: `bash scripts/auditoria-ci.sh`).
- **Demo del instructor:** el hook `PermissionRequest` (NotchBuddy) y el modo auto aprueban solos. En las
  corridas `-p` de esta prueba no aprobaron nada: el push con `ask` se negó como verán los alumnos.

## 5. Windows (Git Bash)
- No se probó en Windows. Revisado: nada usa jq, todos los archivos nuevos son LF (`.gitattributes`
  `* text=auto eol=lf`), solo `date +%F` (igual en Git Bash), bash 3.2 compatible, y los hooks se llaman
  con `bash "..."`, así que el bit de ejecución no importa.
- `process.env.USER || process.env.USERNAME`: en Git Bash `USER` puede no existir; `USERNAME` sí.
- No probado: cómo llega `$CLAUDE_PROJECT_DIR` en Windows (ruta `C:\...` o `/c/...`). Si el hook no
  encuentra el reporte en Windows, es lo primero que hay que revisar (`echo "$CLAUDE_PROJECT_DIR" >&2` en el hook).

## 6. Demo de GitHub Actions en el fork del instructor
No se ejecutó en esta preparación (ni secretos ni Actions). Pasos:
1. En el fork: Settings → Actions → General → permitir Actions. Los workflows de un fork vienen apagados.
2. Desde un clon del fork: `claude` → `/install-github-app` (instala la app de Claude y guía el secreto).
   Manual: instalar la app de Claude en el repo y agregar el secreto `ANTHROPIC_API_KEY`
   (o `CLAUDE_CODE_OAUTH_TOKEN` de `claude setup-token`, con la entrada `claude_code_oauth_token`).
3. **Los workflows deben estar en la rama por defecto** para que aparezca el botón de `workflow_dispatch`
   y para que corra el `schedule`. Haz merge de `solucion-s5` (o solo `.github/` y `scripts/`) a la rama
   por defecto del fork.
4. Auditoría: Actions → «Auditoría diaria» → Run workflow. **Saldrá en rojo** (los 5 sembrados son
   `alta`): es el punto de la demo. Artefacto `auditoria` con `reportes/auditoria.json` y el `.md`.
   ~2–3 min (incluye `setup-node` y `npm install -g`).
5. Revisión de PR: rama con un error sembrado (por ejemplo un token en un script) → PR contra la rama por defecto.
   El `revision-pr.yml` de esta rama ya trae `--allowedTools` con el MCP de comentarios en línea y
   `gh pr comment/diff/view`. Sin eso, en modo automatización el resultado solo queda en el log del job.
   **No probado en GitHub:** si en el ensayo no aparece ningún comentario, revisa el log del job
   (permisos negados, MCP sin arrancar). La alternativa documentada es el plugin `code-review` con
   `--comment` (ver la documentación de GitHub Actions).
6. Al terminar: quitar el secreto y apagar Actions, o dejarlo solo en el fork del instructor.

## 7. Tiempos medidos
- `claude -p` del push bloqueado: ~9 s, ~0.39 USD. `auditoria-ci.sh`: ~60 s, ~0.57 USD.
- Prompt con RFC: 0.1 s, 0 USD (no llega al modelo).
