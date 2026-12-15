#!/usr/bin/env bash
# provision.sh · deja una VM Ubuntu con un usuario, nginx y curl, el cortafuegos y un sitio web propio
# Uso: sudo ./provision.sh
# Códigos de salida: 0 todo en su sitio · 1 el sitio no contesta al final · 2 no eres root
set -euo pipefail

# Variables
usuario="despliegue"
nombre_web="provision.local"
carpeta_web="/var/www/provision"
sitio_disponible="/etc/nginx/sites-available/provision"
sitio_activo="/etc/nginx/sites-enabled/provision"

# Funciones
creado() { echo "CREADO      $1"; }
ya_estaba() { echo "YA ESTABA  $1"; }
asegurado() { echo "ASEGURADO  $1"; }

# Comprobar que eres root
if [[ $EUID -ne 0 ]]; then
    echo "Ejecútame con sudo: sudo $0" >&2
    exit 2
fi

# Comprobar si el usuario existe
if id "$usuario" > /dev/null 2>&1; then
    ya_estaba "usuario $usuario"
else
    useradd -m -s /bin/bash "$usuario"
    creado "usuario $usuario"
fi

# Refrescar la lista de paquetes e instalar nginx y curl
apt-get update -qq
apt-get install -y nginx curl
asegurado "paquetes nginx y curl"

# Crear carpeta de la web, escribir una página dentro y dejar al usuario como dueño
mkdir -p "$carpeta_web"
echo "<h1>Provisionado con provision.sh</h1>" > "$carpeta_web/index.html"
chown -R "$usuario:despliegue" "$carpeta_web"
asegurado "carpeta $carpeta_web con su index.html"

# El sitio
echo "server {
    listen 80;
    server_name $nombre_web;
    root $carpeta_web;
    index index.html;
}" > "$sitio_disponible"
ln -sfn "$sitio_disponible" "$sitio_activo"
nginx -t
systemctl enable --now nginx
systemctl reload nginx
asegurado "sitio $nombre_web activado"

# Cortafuegos
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw --force enable
asegurado "ufw activo con el 22 y el 80"

# Última comprobación
if curl -sf -H "Host: $nombre_web" http://127.0.0.1/ > /dev/null; then
    asegurado "el sitio contesta"
else
    echo "El sitio no contesta" >&2
    exit 1
fi
