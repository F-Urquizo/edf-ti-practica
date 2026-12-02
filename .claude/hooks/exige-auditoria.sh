#!/usr/bin/env bash
# PreToolUse · Bash: bloquea git push si no hay auditoría de hoy
cmd=$(node -e 'let d="";process.stdin.on("data",c=>d+=c).on("end",()=>{
  try{console.log(JSON.parse(d).tool_input.command||"")}catch(e){}})')
case "$cmd" in
  *"git push"*) ;;          # es un push: revisamos
  *) exit 0 ;;              # cualquier otro comando: sigue
esac
hoy=$(date +%F)
if [ ! -f "$CLAUDE_PROJECT_DIR/reportes/auditoria-$hoy.md" ]; then
  echo "Push bloqueado: no existe reportes/auditoria-$hoy.md. Corre la skill auditoria-diaria primero." >&2
  exit 2
fi
exit 0
