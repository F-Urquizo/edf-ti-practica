#!/usr/bin/env bash
# UserPromptSubmit: si el prompt trae algo con forma de RFC, lo bloquea (exit 2).
# El prompt no llega al modelo. El mensaje no repite el RFC: suppressOriginalPrompt
# evita que Claude Code lo muestre de vuelta como "Original prompt: ...".
# Forma: 3 letras (persona moral) o 4 (persona física), fecha AAMMDD y homoclave de 3.
node -e 'let d="";process.stdin.on("data",c=>d+=c).on("end",()=>{
  let p=""; try{p=JSON.parse(d).prompt||""}catch(e){}
  const rfc=/(?<![A-ZÑ&0-9])[A-ZÑ&]{3,4}[0-9]{6}[A-Z0-9]{3}(?![A-Z0-9])/iu;
  if(rfc.test(p)){
    console.log(JSON.stringify({hookSpecificOutput:{
      hookEventName:"UserPromptSubmit", suppressOriginalPrompt:true}}));
    console.error("Prompt bloqueado: parece contener un RFC. Quítalo o usa un dato ficticio.");
    process.exit(2);
  }
})'
