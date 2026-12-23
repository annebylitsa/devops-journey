# Diario día 28

## Qué aprendí
- Que una máquina **se vigila sola** con cuatro piezas: un chequeo (`healthcheck.sh`), un *timer* que lo lanza cada 5 minutos (`OnCalendar=*:0/5`), un archivo donde se apuntan solo los fallos (`/var/log/salud/alertas.log`) y una rotación para que ese archivo no crezca sin fin.
- Que todo lo que escribe un servicio va al diario de systemd (`journalctl -u salud.service`), y en mi archivo de alertas solo van las líneas `FALLO`.
- Que **rotar** no es solo borrar. El archivo activo pasa a `.1`, se crea uno nuevo vacío, los viejos se comprimen y solo se borran los que pasan de `rotate N`. Con `rotate 4` quedan 5 archivos, el nuevo y 4 viejos. `logrotate -d` solo dice lo que haría y `-f` lo hace aunque no toque.
- Que `[[ -n $variable ]]` mira si un **texto** no está vacío.
- Que con `for r in $(orden)` la lista la saca una orden en el momento, y así el script sirve en máquinas con discos distintos.
- Que `getent ahosts` sale con `0` si encuentra el nombre y con `2` si no.
- Que una sola avería la pueden ver varias comprobaciones: con nginx parado fallan el servicio, el puerto y la web.
- Que la línea `User=` de un servicio decide con qué usuario se ejecuta y, por tanto, dónde puede escribir.
- Qué es un **runbook**, las instrucciones para que otra persona pueda cuidar el servidor sin preguntarme.

## Práctica
- Amplié `healthcheck.sh`: ahora mira **todos los discos montados**, comprueba que **se resuelven los nombres** (DNS), que **mi web contesta con mi página** (no solo un 200) y, con `-a ARCHIVO`, apunta cada fallo con fecha y máquina.
- Amplié `provision.sh` con un paso de **vigilancia**: copia el chequeo a `/usr/local/bin`, crea `salud.service` y `salud.timer` (cada 5 minutos) y la rotación semanal de `alertas.log` en `/etc/logrotate.d/salud`. Al final comprueba los dos *timers*. `shellcheck` sin avisos.
- Lo lancé en `devops-lab2` (salió `YA ESTABA` + 10 `ASEGURADO`), paré nginx y esperé al *timer*: apuntó solo los 3 `FALLO` (servicio, puerto y web). Al arrancar nginx, `salud.service` salió de `systemctl --failed` y las líneas de antes se quedaron en el archivo.
- Forcé una rotación con `logrotate -f` y comprobé qué archivos quedaban.
- Escribí `proyecto-final/runbook.md`: qué hay en la máquina, cómo saber si está sana, cómo arrancar y parar, cómo restaurar la web y la máquina, los fallos comunes (de mis seis incidentes) y lo que la vigilancia no ve.
- **Respuesta al «Hecho cuando»:** borré `index.html` y seguí solo el runbook. El proceso fue sencillo y los pasos redactados cubrieron las necesidades del incidente, por lo que lo resolví enseguida comprobando lo que había en `/var/backups/provision/`, escogiendo la copia creada más reciente, extrayéndola para ver lo que contenía en una carpeta temporal que creé previamente (`mkdir -p /tmp/restaurar`) y comprobando con `sudo diff -r /tmp/restaurar/ /var/www/provision/` las diferencias de lo que había en el momento con lo que había en la copia. El comando dio `Only in /tmp/restaurar/: index.html`, confirmando que faltaba el archivo html así que terminé el proceso con `sudo tar -xzf /var/backups/provision/copia-2026-12-23_030000.tar.gz -C /var/www/provision/` y para confirmar ejecuté `curl -s -H 'Host: provision.local' http://127.0.0.1/` recibiendo de vuelta `<h1>Provisionado con provision.sh</h1>`. Hecho esto, borré la carpeta temporal con `rm -rf /tmp/restaurar/`.

## Errores y cómo los resolví
- `logrotate -d -s estado` sin el archivo de configuración sacaba la ayuda. La configuración va al final, sin opción delante: `logrotate -d -s ESTADO CONFIGURACIÓN`.
- Lancé `provision.sh` con `sudo` en `devops-lab` por error. Se paró en la comprobación de la clave (código `3`) sin tocar nada.
- Puse `User=$usuario` en `salud.service`. El chequeo lo lanzaba `despliegue`, que no puede escribir en `/var/log/salud` (es de root): `Permission denied`, y `set -e` cortó el script después del primer `FALLO`. Quité la línea.
- En la rotación escribí `notifyempty` (es `notifempty`) y faltaban `weekly`, `compress` y `delaycompress`. Después, `create 0640 root adm }` con la llave en la misma línea dio `extra arguments for create`. Puse la llave en su propia línea.

## Resumen del día
- Tener las cosas bien documentadas es un trabajo complicado, sobre todo si todavía no sabes cómo debe ser esa documentación. Hacerlo con ayuda es más sencillo, pero siento que debo entender mejor la estructura para poder hacerla de forma segura yo misma. Por otro lado, retocar script me sigue pareciendo un infierno, pero entiendo que es lo que más se hace. 
