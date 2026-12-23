# Runbook · Servidor `provision.local` (devops-lab2)

Para quien tenga que cuidar este servidor sin poder preguntarme. Cada orden dice dónde se ejecuta y qué debe salir.
- **VM**: dentro de `devops-lab2`, entrando por SSH.
- **otra máquina**: cualquier otra máquina de la misma red (por ejemplo, `devops-lab`).
- **Proxmox**: la web de Proxmox.
- `IP_DE_LA_VM` es la dirección de `devops-lab2`: sale con `ip -br a` en la VM.

## Qué hay en la máquina
| Pieza | Qué hace | Nombre para systemctl / ruta |
|---|---|---|
| nginx | El servidor web: contesta en el puerto 80 | `nginx` |
| Sitio `provision.local` | Sirve la página de `/var/www/provision` a quien pide `provision.local` | `/etc/nginx/sites-available/provision` (activado en `sites-enabled/provision`) |
| Copias de la web | Cada noche a las 3:00 guarda `/var/www/provision` comprimida y deja las 7 últimas | `copia-web.timer` → `copia-web.service` → `/usr/local/bin/backup.sh` · copias en `/var/backups/provision` |
| Chequeo de salud | Cada 5 minutos mira los discos, la memoria, la carga, nginx, el puerto 80, los nombres (DNS) y que la web conteste con su página | `salud.timer` → `salud.service` → `/usr/local/bin/healthcheck.sh` · fallos en `/var/log/salud/alertas.log` |
| Rotación de alertas | Cada semana pasa `alertas.log` a `alertas.log.1`, crea uno nuevo vacío, comprime los viejos y deja 4 | `/etc/logrotate.d/salud` (lo lanza `logrotate.timer`, del sistema) |
| Cortafuegos | Cierra todo lo que entra salvo el 22 (SSH) y el 80 (web) | `ufw` |
| SSH | Solo se entra con clave: sin contraseña y sin root | `ssh` · `/etc/ssh/sshd_config.d/00-endurecer.conf` |

Todo lo pone `scripts/provision.sh` (ver [README](README.md)). Si se cambia algo a mano, hay que cambiarlo también en el script. Si no, la próxima vez que se lance lo deshará.

## Antes de tocar nada
1. **Entrar a `ssh devops-lab2`**: solo funciona con la clave, la contraseña está cerrada. Si pide contraseña, la clave no está bien y no se va a poder entrar así.
2. **Abrir una segunda ventana de emergencia:** otra terminal con `ssh devops-lab2`, y dejarla abierta sin usarla. Si un cambio en SSH o en el cortafuegos me deja fuera, esa ventana sigue dentro para deshacerlo.
3. **Hacer una snapshot en [Proxmox]**: `devops-lab2` → **Snapshots** → **Take Snapshot**, con un nombre que diga qué voy a hacer y cuándo: `antes-QUE-VOY-A-HACER-AAAA-MM-DD` (por ejemplo: `antes-cambio-nginx-2026-12-22`). Si algo sale mal, vuelvo a ella (ver "La máquina entera").

## ¿Está sano?
De la forma más rápida a la más completa:

1. **Leer las alertas en [VM]**: `sudo cat /var/log/salud/alertas.log`
   - Cada línea es un fallo: fecha y hora, máquina, `FALLO` y qué falló.
   - **Vacío o sin líneas recientes** (mirar la hora): el chequeo no ha visto nada desde la última rotación. **Que no exista** es lo mismo, el archivo solo se crea con el primer fallo.
   - Las semanas anteriores están en `alertas.log.1` y en `alertas.log.2.gz`, `.3.gz` y `.4.gz` (estas se leen con `sudo zcat`).
2. **Lanzar el chequeo ya, sin esperar al timer en [VM]**: `sudo systemctl start salud.service; echo $?`
   - `0`: todo bien. Si algo falla, `systemctl` avisa (`Job for salud.service failed`) y sale con otro número.
   - Lo que dijo, línea a línea: `journalctl -u salud.service -n 14 --no-pager`. Debe terminar en `Resultado: todo bien`.
   - `systemctl --failed` no debe listar nada. Si sale `salud.service`, el último chequeo encontró algo.
3. **Desde otra máquina**: `curl -s -H 'Host: provision.local' http://IP_DE_LA_VM/`
   - Debe salir `<h1>Provisionado con provision.sh</h1>`.
   - Es la única forma de ver las averías que desde dentro no se ven (por ejemplo, el cortafuegos: ver "Lo que la vigilancia NO ve").

## Arrancar, parar y reiniciar
| Qué | Orden [VM] | Cómo compruebo que ha funcionado |
|---|---|---|
| Parar la web | `sudo systemctl stop nginx` | `systemctl is-active nginx` → `inactive` |
| Arrancar la web | `sudo systemctl start nginx` | `systemctl is-active nginx` → `active` · y el `curl` de «¿Está sano?» |
| Aplicar un cambio en la configuración de nginx | `sudo nginx -t && sudo systemctl reload nginx` | `nginx -t` dice `syntax is ok` y `test is successful` (si no, no recarga y la web sigue con lo de antes) · y el `curl` |
| Parar la vigilancia (p. ej., durante un mantenimiento) | `sudo systemctl stop salud.timer` | `systemctl list-timers \| grep salud` → no sale nada. *Ojo: al reiniciar la máquina vuelve sola, porque está habilitado.* |
| Volver a encender la vigilancia | `sudo systemctl start salud.timer` | `systemctl list-timers \| grep salud` → sale con la hora del próximo chequeo (minuto acabado en 0 o en 5) |

## Restaurar
### La web, desde una copia
1. **Ver qué copias hay en [VM]**: `ls -l /var/backups/provision`. Se llaman `copia-AAAA-MM-DD_HHMMSS.tar.gz`, elijo la más nueva de **antes** de la avería (en los pasos siguientes, `NOMBRE`).
   - **Si no hay ninguna** y la web todavía está bien, hago una ya: `sudo systemctl start copia-web.service`.
2. **Mirar dentro sin sacarla:** `tar -tzf /var/backups/provision/NOMBRE` → debe salir `./` y `./index.html`.
3. **Sacarla aparte y compararla con lo que hay ahora:**
   ```
   mkdir -p /tmp/restaurar
   tar -xzf /var/backups/provision/NOMBRE -C /tmp/restaurar
   sudo diff -r /tmp/restaurar /var/www/provision
   ```
   Sin salida: son iguales (la avería no está en la web). `Only in /tmp/restaurar: index.html` indica que en la web falta ese archivo.
4. **Ponerla en su sitio:** `sudo tar -xzf /var/backups/provision/NOMBRE -C /var/www/provision`
   *(La copia guarda el **contenido** de la carpeta, así que se saca **dentro** de `/var/www/provision`)*
5. **Comprobar:** `curl -s -H 'Host: provision.local' http://127.0.0.1/` → `<h1>Provisionado con provision.sh</h1>`. Después, `rm -rf /tmp/restaurar`.

*Otro camino, si no hay copia:* volver a lanzar `provision.sh` (ver "La máquina entera", b): escribe otra vez el `index.html` y deja todo lo demás como estaba.

### La máquina entera
- **(a) Volver a una snapshot en [Proxmox]**: `devops-lab2` → **Snapshots** → elegir una → **Rollback**. Las que hay son: `provisionada-d27` (la máquina ya hecha), `vacia-con-clave` (Ubuntu limpio con mi clave autorizada) e `instalacion-limpia`. **A tener en cuenta:** se pierde todo lo que pasó después de la snapshot, también las copias de la web y las alertas. Después, "¿Está sano?".
- **(b) Desde una VM vacía.** Con la clave SSH ya autorizada (si no, el script sale con `3` sin tocar nada), la orden única de [README.md](README.md):
  ```
  cd ~ && git clone https://github.com/annebylitsa/devops-journey.git && sudo ./devops-journey/scripts/provision.sh > ~/limpia.txt 2>&1; echo $?
  ```
  Debe salir `0`. Si el repo ya está clonado: `cd ~/devops-journey && git pull && cd ~` y `sudo ./devops-journey/scripts/provision.sh; echo $?`.

## Fallos comunes
| Síntoma (lo que ves) | Primera orden | Causa probable | Arreglo | Más detalle |
|---|---|---|---|---|
| `FALLO Nombres: github.com no se resuelve` · `getent ahosts` no devuelve nada | `resolvectl status` | Han cambiado el servidor DNS por uno que no contesta | `sudo resolvectl revert ens18` · comprobar con `getent ahosts example.com \| head -n 2` | [incidente 1](../notes/incidentes/incidente-1.md) |
| `FALLO Web provision.local: no contesta con mi página` · `curl` da `403 Forbidden` | `curl -sI -H 'Host: provision.local' http://127.0.0.1 \| head -n 1` y después `ls -ld /var/www/provision` | La carpeta de la web no tiene permiso `755` y nginx no puede leerla | `sudo chmod 755 /var/www/provision` · comprobar: `HTTP/1.1 200 OK` | [incidente 2](../notes/incidentes/incidente-2.md) |
| El chequeo dice todo `OK`, pero desde otra máquina el puerto 80 da `timed out` | `sudo ufw status` | Falta la regla del 80 en el cortafuegos | `sudo ufw allow 80/tcp` · comprobar desde otra máquina: `nc -zv -w 3 IP_DE_LA_VM 80` | [incidente 3](../notes/incidentes/incidente-3.md) |
| `FALLO Disco …` con un disco cerca del 100 % | `df -h` y `sudo du -sh RUTA_DEL_DISCO/*` | Un archivo o un disco montado ocupa casi todo | Ver qué es antes de tocar; si no hace falta, borrarlo (o desmontarlo con `sudo umount`) · comprobar con `df -h` | [incidente 4](../notes/incidentes/incidente-4.md) |
| `FALLO Servicio nginx`, `FALLO Puerto 80` y `FALLO Web`, los tres a la vez | `systemctl status nginx --no-pager` | nginx está parado (y quizá deshabilitado) | `sudo systemctl enable --now nginx` · comprobar: `systemctl is-active nginx` → `active` | [incidente 5](../notes/incidentes/incidente-5.md) |
| `FALLO Carga (5 min) …` | `ps aux --sort=-%cpu \| head -n 5` (o `top`) | Uno o varios procesos se comen la CPU | Ver qué son; si no hacen falta, `sudo kill PID` · comprobar con `uptime` (tarda unos minutos en bajar) | [incidente 6](../notes/incidentes/incidente-6.md) |
| `salud.service` sale en `systemctl --failed`, pero `alertas.log` no existe o no tiene la línea | `journalctl -u salud.service -n 14 --no-pager` | El chequeo no puede escribir el archivo (`Permission denied`): `salud.service` se ejecuta con un usuario que no es root | Quitar `User=` de `salud.service` en `provision.sh` y volver a lanzarlo | Día 28 (ver `notes/diario/dia-28.md`) |

## Lo que la vigilancia NO ve (todavía)
- **Mira desde dentro:** si el cortafuegos o la red cortan el paso, por dentro todo funciona y no avisa (como en el incidente 3). Hace falta una sonda desde otra máquina.
- **No vigila las copias ni SSH:** si `copia-web.service` falla cada noche o SSH deja de contestar, el chequeo no lo dice.
- **Nadie lee las alertas:** se apuntan en un archivo, pero no llega ningún aviso. Si nadie lo mira, una avería puede durar días.

