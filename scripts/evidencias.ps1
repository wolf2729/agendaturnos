# Genera las evidencias locales de las actividades 3, 4 y 5 en Windows PowerShell.
# Requisito: servicio levantado con "docker compose up -d --build".
# Uso: powershell -ExecutionPolicy Bypass -File scripts/evidencias.ps1

$C   = "agendaturnos-web"
$URL = "http://localhost:8080"
$OUT = "evidencias"
New-Item -ItemType Directory -Force -Path $OUT | Out-Null
"" | Set-Content "$OUT/stats.txt"

function Medir($etiqueta) {
  $fecha = Get-Date -Format "s"
  "=== $etiqueta | $fecha ===" | Tee-Object -FilePath "$OUT/stats.txt" -Append
  docker stats --no-stream $C | Tee-Object -FilePath "$OUT/stats.txt" -Append
}

Write-Host ">> Medicion 1: servicio recien iniciado"
Medir "M1 recien iniciado"

Write-Host ">> Generando 30 solicitudes"
"" | Set-Content "$OUT/carga.txt"
1..20 | ForEach-Object { curl.exe --silent --output NUL --write-out "%{http_code} %{time_total}`n" "$URL/" } | Tee-Object -FilePath "$OUT/carga.txt" -Append
1..10 | ForEach-Object { curl.exe --silent --output NUL --write-out "%{http_code} %{time_total}`n" "$URL/verificacion.html" } | Tee-Object -FilePath "$OUT/carga.txt" -Append

Write-Host ">> Medicion 2: despues de la carga"
Medir "M2 despues de la carga"

Write-Host ">> Esperando 30 segundos sin solicitudes..."
Start-Sleep -Seconds 30
Write-Host ">> Medicion 3: reposo"
Medir "M3 reposo"

Write-Host ">> Accesos de la actividad 5"
"" | Set-Content "$OUT/accesos.txt"
foreach ($ruta in "/", "/verificacion.html", "/no-existe") {
  curl.exe --silent --output NUL --write-out "$ruta -> %{http_code}`n" "$URL$ruta" | Tee-Object -FilePath "$OUT/accesos.txt" -Append
}

docker compose ps | Tee-Object -FilePath "$OUT/compose-ps.txt"
docker logs $C *> "$OUT/logs.txt"
Write-Host ">> Listo. Revisa la carpeta $OUT/"
