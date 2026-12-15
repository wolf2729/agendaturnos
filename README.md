# AgendaTurnos

Portal web estático de información y solicitud de horas médicas para una red de centros de atención ambulatoria. Se sirve con Nginx dentro de Docker y se valida con un pipeline de GitHub Actions (build, test y deploy simulado).

> Proyecto académico (IACC, DevOps, Unidad 3). El formulario es demostrativo: no envía ni guarda datos, y no hay API, base de datos ni infraestructura cloud.

## Estructura

```
src/                     contenido del portal (index.html, styles.css, verificacion.html)
scripts/                 pruebas de contenido y generación de evidencias
Dockerfile               imagen Nginx con el contenido de src/
compose.yaml             servicio, healthcheck, límites y rotación de logs
.github/workflows/       pipeline ci-cd.yml
```

## Requisitos

Docker Desktop iniciado, Git y un navegador. Para correr las pruebas de contenido en local basta una terminal con Bash (Git Bash en Windows).

## Ejecución local

```bash
bash scripts/test_contenido.sh src     # pruebas de contenido
docker compose config                  # valida compose.yaml
docker compose up -d --build           # construye y levanta el servicio
docker compose ps                      # debe mostrar el estado "healthy"
```

- Portal: http://localhost:8080
- Verificación: http://localhost:8080/verificacion.html

Para terminar: `docker compose down --volumes`.

## Monitoreo

```bash
docker logs agendaturnos-web
docker stats --no-stream agendaturnos-web
```

El script `scripts/evidencias.sh` (o `scripts/evidencias.ps1` en PowerShell) toma tres mediciones de `docker stats` (recién iniciado, después de 30 solicitudes y tras un reposo), hace accesos a la página principal, a `verificacion.html` y a una ruta inexistente, y guarda todo en `evidencias/`.

## Pipeline (`.github/workflows/ci-cd.yml`)

| Job | Cuándo corre | Qué valida |
|---|---|---|
| build | push a main y pull requests | La imagen Docker se construye |
| test | después de build | Contenido, Compose, `verificacion.html` y 404 en ruta inexistente |
| deploy | solo push a main, después de test | Levanta con Compose, espera estado healthy, consulta `verificacion.html`, publica evidencias y limpia |

## Seguridad

No se almacenan credenciales, tokens ni datos personales. El archivo `.gitignore` excluye `.env`, claves y evidencias generadas.
