#!/usr/bin/env bash
# provision.sh · deja una VM Ubuntu con un usuario, nginx y curl, el cortafuegos y un sitio web propio. SSH solo con clave y hace copias diarias de la web. Vigila la máquina cada 5 minutos.
# Uso: sudo ./provision.sh
# Códigos de salida: 0 todo en su sitio · 1 algo no funciona al final · 2 no eres root · 3 no hay clave SSH (no cierro la contraseña)
set -euo pipefail

# 1 · VARIABLES
usuario="despliegue"
nombre_web="provision.local"
carpeta_web="/var/www/provision"
sitio_disponible="/etc/nginx/sites-available/provision"
sitio_activo="/etc/nginx/sites-enabled/provision"

# Ampliación variables
clave="/home/${SUDO_USER:-nadie}/.ssh/authorized_keys"
ssh_conf="/etc/ssh/sshd_config.d/00-endurecer.conf"
script_copias="$(dirname "$0")/backup.sh"
carpeta_copias="/var/backups/provision"
servicio_copias="/etc/systemd/system/copia-web.service"
timer_copias="/etc/systemd/system/copia-web.timer"

# Ampliación variables Día 28
script_salud="$(dirname "$0")/healthcheck.sh"
carpeta_alertas="/var/log/salud"
servicio_salud="/etc/systemd/system/salud.service"
timer_salud="/etc/systemd/system/salud.timer"
rotacion_salud="/etc/logrotate.d/salud"

# 2 · FUNCIONES
creado() { echo "CREADO      $1"; }
ya_estaba() { echo "YA ESTABA  $1"; }
asegurado() { echo "ASEGURADO  $1"; }

# 3 · COMPROBAR ROOT
if [[ $EUID -ne 0 ]]; then
    echo "Ejecútame con sudo: sudo $0" >&2
    exit 2
fi

# 4 · COMPROBAR LA CLAVE
if [[ ! -s $clave ]]; then
    echo "No encuentro una clave en $clave: no cierro la contraseña sin una clave" >&2
    exit 3
fi

# 5 · COMPROBAR USUARIO
if id "$usuario" > /dev/null 2>&1; then
    ya_estaba "usuario $usuario"
else
    useradd -m -s /bin/bash "$usuario"
    creado "usuario $usuario"
fi

# 6 · Refrescar la lista de paquetes e instalar nginx y curl
apt-get update -qq
apt-get install -y nginx curl
asegurado "paquetes nginx y curl"

# 7 · Crear carpeta de la web, escribir una página dentro y dejar al usuario como dueño
mkdir -p "$carpeta_web"
echo "<h1>Provisionado con provision.sh</h1>" > "$carpeta_web/index.html"
chown -R "$usuario:despliegue" "$carpeta_web"
asegurado "carpeta $carpeta_web con su index.html"

# 8 · EL SITIO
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

# 9 · CORTAFUEGOS
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw --force enable
asegurado "ufw activo con el 22 y el 80"

# 10 · SSH SOLO CON CLAVE
printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin no\nPubkeyAuthentication yes\n' > "$ssh_conf"
sshd -t
systemctl reload ssh
asegurado "SSH solo con clave"

# 11 · COPIAS CADA NOCHE
mkdir -p "$carpeta_copias"
chown -R "$usuario" "$carpeta_copias"
cp "$script_copias" "/usr/local/bin/backup.sh" && chmod 755 "/usr/local/bin/backup.sh"

echo "[Unit]
Description=Copia de seguridad de la web (puesta por provision.sh)

[Service]
Type=oneshot
User=$usuario
ExecStart=/usr/local/bin/backup.sh -s $carpeta_web -o $carpeta_copias -k 7" > "$servicio_copias"

echo "[Unit]
Description=Lanza copia-web.service todos los días a las 3:00

[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true

[Install]
WantedBy=timers.target" > "$timer_copias"

systemctl daemon-reload
systemctl enable --now copia-web.timer
asegurado "servicio de copias de seguridad creado y habilitado"

# 12 · VIGILANCIA
mkdir -p "$carpeta_alertas"
cp "$script_salud" /usr/local/bin/healthcheck.sh && chmod 755 /usr/local/bin/healthcheck.sh

echo "[Unit]
Description=Chequeo de salud del servidor (puesto por provision.sh)

[Service]
Type=oneshot
ExecStart=/usr/local/bin/healthcheck.sh -s nginx -p 80 -c 70 -a $carpeta_alertas/alertas.log" > "$servicio_salud"

echo "[Unit]
Description=Lanza salud.service cada 5 minutos

[Timer]
OnCalendar=*:0/5

[Install]
WantedBy=timers.target" > "$timer_salud"

echo "$carpeta_alertas/alertas.log {
    weekly
    rotate 4
    compress
    delaycompress
    missingok
    notifempty
    create 0640 root adm 
}" > "$rotacion_salud"

systemctl daemon-reload 
systemctl enable --now salud.timer
asegurado "chequeo de salud cada 5 minutos, con alertas en $carpeta_alertas/alertas_log"

# 13 · ÚLTIMA COMPROBACIÓN
if curl -sf -H "Host: $nombre_web" http://127.0.0.1/ | grep -q 'Provisionado' ; then
    asegurado "el sitio contesta con mi página"
else
    echo "El sitio no contesta con mi página" >&2
    exit 1
fi

if ! systemctl is-active --quiet copia-web.timer; then
    echo "Timer desactivado" >&2
    exit 1
else
    asegurado "timer de copias activo"
fi

if ! systemctl is-active --quiet salud.timer; then
    echo "Timer desactivado" >&2
    exit 1
else
    asegurado "timer de salud activo"
fi