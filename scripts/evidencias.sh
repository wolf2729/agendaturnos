#!/usr/bin/env bash
# Genera las evidencias locales de las actividades 3, 4 y 5 (Linux/macOS/Git Bash).
# Requisito: servicio levantado con "docker compose up -d --build".
# Uso: bash scripts/evidencias.sh
set -u
C=agendaturnos-web
URL=http://localhost:8080
OUT=evidencias
mkdir -p "$OUT"

medir() {  # etiqueta
  { echo "=== $1 | $(date -Iseconds) ==="; docker stats --no-stream "$C"; echo; } | tee -a "$OUT/stats.txt"
}

: > "$OUT/stats.txt"

echo ">> Medición 1: servicio recién iniciado"
medir "M1 recien iniciado"

echo ">> Generando 30 solicitudes (20 a la principal, 10 a verificacion.html)"
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} %{time_total}\n" "$URL/"; done  | tee "$OUT/carga.txt"
for i in $(seq 1 10); do curl -s -o /dev/null -w "%{http_code} %{time_total}\n" "$URL/verificacion.html"; done | tee -a "$OUT/carga.txt"
echo ">> Medición 2: inmediatamente después de la carga"
medir "M2 despues de la carga"

echo ">> Esperando 30 segundos sin solicitudes..."
sleep 30
echo ">> Medición 3: tras un periodo sin solicitudes"
medir "M3 reposo"

echo ">> Accesos de la actividad 5 (principal, verificacion.html, ruta inexistente)"
for ruta in "/" "/verificacion.html" "/no-existe"; do
  curl -s -o /dev/null -w "$ruta -> %{http_code}\n" "$URL$ruta"
done | tee "$OUT/accesos.txt"

docker compose ps | tee "$OUT/compose-ps.txt"
docker logs "$C" > "$OUT/logs.txt" 2>&1
echo ">> Listo. Revisa la carpeta $OUT/"
