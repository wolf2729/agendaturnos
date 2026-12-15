#!/usr/bin/env bash
# Pruebas básicas de contenido sobre los archivos estáticos.
# Se usa igual en el pipeline (job test) y en el computador local.
set -euo pipefail

DIR="${1:-src}"
fallos=0

verificar_archivo() {
  if [ -f "$DIR/$1" ]; then
    echo "OK    existe $DIR/$1"
  else
    echo "FALLA no existe $DIR/$1"; fallos=$((fallos + 1))
  fi
}

verificar_texto() {  # archivo, texto esperado
  if grep -qi -- "$2" "$DIR/$1"; then
    echo "OK    $1 contiene '$2'"
  else
    echo "FALLA $1 no contiene '$2'"; fallos=$((fallos + 1))
  fi
}

verificar_archivo index.html
verificar_archivo styles.css
verificar_archivo verificacion.html

verificar_texto index.html "Especialidades"
verificar_texto index.html "Horarios disponibles"
verificar_texto index.html "Solicitud de hora"
verificar_texto index.html "Estado del servicio"
verificar_texto index.html "<form"
verificar_texto verificacion.html "AGENDATURNOS_OK"

if [ "$fallos" -gt 0 ]; then
  echo "Pruebas de contenido: $fallos falla(s)."
  exit 1
fi
echo "Pruebas de contenido: todo correcto."
