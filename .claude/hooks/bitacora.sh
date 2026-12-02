#!/usr/bin/env bash
# PostToolUse · todas las herramientas: una línea JSON por acción
dir="$CLAUDE_PROJECT_DIR/bitacora"; mkdir -p "$dir"
node -e 'let d="";process.stdin.on("data",c=>d+=c).on("end",()=>{
  const e=JSON.parse(d), i=e.tool_input||{};
  console.log(JSON.stringify({
    fecha: new Date().toISOString(),
    usuario: process.env.USER||process.env.USERNAME,
    sesion: e.session_id,
    herramienta: e.tool_name,
    sobre: i.command||i.file_path||i.pattern||Object.keys(i).join(",")
  }));
})' >> "$dir/claude-$(date +%F).jsonl"
