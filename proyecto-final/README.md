# Proyecto final 1 · De VM vacía a sitio funcionando con una orden

## Qué es
`scripts/provision.sh` convierte una VM Ubuntu Server recién instalada en un servidor web listo: crea el usuario `despliegue`, instala nginx con el sitio `provision.local`, enciende el cortafuegos, cierra la entrada por SSH con contraseña, programa una copia de la web cada noche y deja un chequeo de salud cada 5 minutos que apunta los fallos en un archivo.
Como es una sola orden y se puede lanzar las veces que haga falta, la máquina queda siempre igual: si se rompe o hace falta otra, se rehace en segundos en lugar de repetir a mano una lista de pasos.

**Para cuidarlo** (saber si está sano, arrancar y parar, restaurar y los fallos comunes): [runbook](runbook.md).

## Arquitectura
![Arquitectura: la VM, lo que tiene dentro y quién se conecta a ella](arquitectura.png)

Lo que está dentro del recuadro vive en la VM. Las flechas que entran pasan por `ufw`, la de GitHub sale de la VM.

## Cómo se usa
1. **Crear la VM** con [`labs/vm-setup.md`](../labs/vm-setup.md), pasos 1 a 8: crear la VM en Proxmox, instalar Ubuntu y el agente de QEMU, la snapshot `instalacion-limpia` y autorizar mi clave SSH (el paso 6, crear la clave en Windows, solo hace falta la primera vez). Los pasos 9 a 13 no hacen falta para el sitio.
   **La clave tiene que estar autorizada antes de lanzar el script:** si no está, sale con `3` sin tocar nada, para no cerrar la contraseña y quedarme fuera.
2. **La orden única**, dentro de la VM y entrando por SSH:
   ```bash
   cd ~ && git clone https://github.com/annebylitsa/devops-journey.git && sudo ./devops-journey/scripts/provision.sh > ~/limpia.txt 2>&1; echo $?
   ```
3. **Comprobar que salió bien:** tiene que salir `0`, y `grep -E '^(CREADO|YA ESTABA|ASEGURADO)' ~/limpia.txt` da 11 líneas (1 `CREADO` y 10 `ASEGURADO` la primera vez). Después, las comprobaciones de la tabla de abajo, sobre todo las que se hacen **desde fuera**.

## Qué deja hecho
| Pieza | Qué hace | Cómo lo compruebo (desde dónde) |
|---|---|---|
| Usuario `despliegue` | Es el dueño de la web y de las copias; el servicio de copias se ejecuta como él | **[VM]** `id despliegue` |
| nginx y el sitio `provision.local` | Sirve `/var/www/provision` a quien pide `provision.local` | **[VM]** `systemctl is-active nginx` → `active` · **[otra máquina]** `curl -s -H 'Host: provision.local' http://IP_DE_LA_VM/` → `<h1>Provisionado con provision.sh</h1>` |
| Cortafuegos `ufw` | Entrante cerrado salvo el 22 y el 80; saliente abierto | **[VM]** `sudo ufw status` → `active` · **[otra máquina]** `nc -zv -w 3 IP_DE_LA_VM 8080` → `timed out` |
| SSH solo con clave | `/etc/ssh/sshd_config.d/00-endurecer.conf`: sin contraseña y sin root | **[VM]** `sudo sshd -T \| grep -E '^(passwordauthentication\|permitrootlogin) '` → `no` y `no` · **[Windows]** `ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password usuario@IP_DE_LA_VM` → `Permission denied (publickey)` |
| Copias cada noche | `copia-web.timer` (3:00) lanza `copia-web.service`, que ejecuta `backup.sh`: guarda `/var/www/provision` en `/var/backups/provision` y deja las 7 últimas | **[VM]** `systemctl list-timers \| grep copia-web` · `sudo systemctl start copia-web.service; echo $?` → `0` · `ls -l /var/backups/provision` |
| Vigilancia | `salud.timer` (cada 5 minutos) lanza `salud.service`, que ejecuta `healthcheck.sh`: siete comprobaciones (discos, memoria, carga, nginx, puerto 80, nombres y mi web) y cada fallo, con fecha, en `/var/log/salud/alertas.log`. logrotate rota ese archivo cada semana y guarda 4 | **[VM]** `systemctl list-timers \| grep salud` · `sudo systemctl start salud.service; echo $?` → `0` · `sudo cat /var/log/salud/alertas.log` (vacío o sin existir: ningún fallo) |

## Cuánto tarda
De VM vacía (snapshot `vacia-con-clave`) a sitio funcionando: **22 segundos** (15:06:46 → 15:07:08), con código `0`. Incluye el `git clone`, `apt-get update` y la instalación de nginx.
Lanzado una segunda vez, el resultado es el mismo: solo cambia la línea del usuario, de `CREADO` a `YA ESTABA`.
Montar la VM desde cero no lo cronometré esta vez; lo que tardé el Día 10 está en `labs/vm-setup.md`, en «Cuánto tardé».

## Lo que no hace (todavía)
- **No pone la clave SSH:** hay que autorizarla a mano antes; sin ella, el script se niega (código `3`).
- **Vigila, pero no avisa a nadie:** los fallos se apuntan en un archivo dentro de la máquina; si nadie lo lee, nadie se entera. Y mira desde dentro: lo que se corta fuera (el cortafuegos, la red) no lo ve.
- **Las copias se quedan en la misma máquina:** si se pierde la VM, se pierden también las copias.
