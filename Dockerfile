# Imagen mínima: Nginx sirviendo el contenido estático de src/
FROM nginx:1.27-alpine

# Copiamos solo el contenido del portal, nada más entra a la imagen
COPY src/ /usr/share/nginx/html/

EXPOSE 80
