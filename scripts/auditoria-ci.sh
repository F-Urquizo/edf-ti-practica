#!/usr/bin/env bash
# auditoria-ci.sh - La auditoría diaria (skill auditoria-diaria) para CI.
# Corre claude -p con salida estructurada (docs/esquema-auditoria.json), guarda
# reportes/auditoria.json y cuenta los hallazgos altos.
#
# Uso:    ./scripts/auditoria-ci.sh
# Salida: 0 sin hallazgos altos, 1 si hay hallazgos altos o falló la auditoría.
#
# Funciona igual en tu laptop, en cron o en GitHub Actions (lámina 09). Sin jq: node.
set -euo pipefail

# Siempre desde la raíz del repo, aunque lo llames desde otra carpeta
cd "$(dirname "$0")/.."

mkdir -p reportes
claude -p "Usa la skill auditoria-diaria y responde con el resumen." \
  --allowedTools "Read,Grep,Glob,Write,Bash(./scripts/revisa-secretos.sh *),Bash(git status *)" \
  --max-turns 15 \
  --output-format json \
  --json-schema "$(cat docs/esquema-auditoria.json)" \
  > reportes/auditoria.json

altos=$(node -e '
  const r = require("./reportes/auditoria.json");
  const s = r.structured_output;
  console.log(s && Number.isInteger(s.altos) ? s.altos : "")')
if [ -z "$altos" ]; then
  echo "La auditoría no devolvió structured_output: revisa reportes/auditoria.json" >&2
  exit 1
fi
[ "$altos" = "0" ] || { echo "$altos hallazgos altos" >&2; exit 1; }
echo "Sin hallazgos altos."
