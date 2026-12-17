# Roturas: scripts para romper (y arreglar) una máquina de pruebas

**Entorno:** máquina virtual Ubuntu Server 24.04 en Proxmox (`devops-lab2`), con Bash 5.2.21 y ShellCheck 0.9.0.

**Objetivo:** tener seis fallos típicos de un servidor que se pueden **provocar y deshacer** con un script, para practicar el diagnóstico con método (observar, hipótesis, probar, arreglar, documentar). Cada rotura **sabe deshacerse** y **se puede lanzar dos veces seguidas** sin error.

> **Importante:** estos scripts **rompen cosas a propósito**. Solo para una máquina de pruebas, con una *snapshot* hecha antes. No lanzar en un servidor real.

## Qué hay

| Script | Qué rompe | Cómo se deshace |
|---|---|---|
| `rotura-1.sh` | Monta un disco de prueba de 64 MB en `/mnt/datos` y lo llena casi del todo (≈ 98 %). No toca el disco real. | `--deshacer` lo desmonta y borra la imagen |
| `rotura-2.sh` | Para nginx y lo quita del arranque | `--deshacer` lo arranca y lo vuelve a poner en el arranque |
| `rotura-3.sh` | La carpeta de la web pasa a `700`: nginx (usuario `www-data`) no puede leerla y da 403 | `--deshacer` la deja en `755` |
| `rotura-4.sh` | Borra la regla de `ufw` que deja entrar por el 80: desde fuera da `timed out` y desde dentro sigue funcionando | `--deshacer` vuelve a abrir el 80 |
| `rotura-5.sh` | El DNS de la tarjeta apunta a `192.0.2.1`, que no contesta: `ping` a una IP funciona pero los nombres no resuelven | `--deshacer` recupera el DNS que da DHCP |
| `rotura-6.sh` | Lanza dos procesos `yes` que consumen CPU | `--deshacer` los mata |
| `sorteo.sh` | Aplica **una rotura al azar** sin decir cuál (para diagnosticar a ciegas) | `reparar-todo.sh` |
| `reparar-todo.sh` | Ejecuta `--deshacer` de las seis y avisa de las que protesten | — |


## Cómo se usan

```bash
sudo ./rotura-N.sh              # rompe
sudo ./rotura-N.sh --deshacer   # arregla
sudo ./sorteo.sh                # rompe una al azar, sin decir cuál
sudo ./reparar-todo.sh          # deja todo como estaba
```

Se necesita `sudo`. Cada script de rotura escribe solo `Rotura N aplicada` o `Rotura N deshecha`. El script `sorteo.sh` escribe `Hecho. Algo no va bien…` y el script `reparar-todo.sh` que escribe `Terminado…`.

**Códigos de salida:**

| Código | Significado |
|---|---|
| `0` | Hecho |
| `1` | Falta algo que iba a romper (solo las roturas 3, 4 y 5, y `sorteo.sh` si la rotura elegida no se pudo aplicar) |
| `2` | No eres root o el argumento no es válido |

## Reglas de seguridad

1. Hacer una snapshot previa en Proxmox como medida de seguridad.
2. Ninguno de los ejercicios de rotura tocan el puerto 22 (ssh) ni el disco real.
3. Los scripts pueden deshacerse y lanzarse más de una vez (idempotentes).
4. Mantener otra sesión abierta como medida de seguridad en caso de que por un error nos quedemos fuera.

## Cómo se comprueba

Estado de partida de `devops-lab2`, antes y después de romper y deshacer las seis:

| Comando | Qué pregunta | Al empezar | Al final |
|---|---|---|---|
| `df -h /` | ¿cuánto usa el disco raíz? | 64% | 64% |
| `systemctl is-active nginx` | ¿nginx en marcha? | `active` | `active` |
| `ls -ld /var/www/provision` | ¿permisos de la carpeta de la web? | `drwxr-xr-x` | `drwxr-xr-x` |
| `sudo ufw status` | ¿qué deja pasar el cortafuegos? | 22/tcp y 80/tcp | 22/tcp y 80/tcp |
| `getent ahosts example.com` | ¿se resuelven los nombres? | resuelve | resuelve |
| `uptime` | ¿cuánta carga hay? | `0.00, 0.00, 0.00` | `0.00, 0.06, 0.13` |

`shellcheck rotura-*.sh sorteo.sh reparar-todo.sh` → sin avisos y con código `0`.

## Si falla

| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| `Ejecútame con sudo` y sale con 2 | Lanzado sin `sudo` | `sudo ./rotura-N.sh` |
| `rotura-3.sh` sale con 1 | No existe `/var/www/provision` | Lanzar antes `provision.sh` |
| `rotura-4.sh` sale con 1 | `ufw` está apagado | Activarlo antes (con `provision.sh`) |
| `rotura-1.sh --deshacer` falla con «target is busy» | Mi terminal está dentro de `/mnt/datos` | `cd ~` y repetir |
| Los nombres no resuelven tras `rotura-5.sh --deshacer` | La caché o el cambio temporal | `sudo reboot`; si sigue mal, volver a la *snapshot* |

## Límites conocidos

| Situación | Qué hace mi script | Qué haría falta |
|---|---|---|
| `rotura-4.sh` con `ufw` apagado | Sale con 1, avisa y no hace nada | Que se compruebe el estado del `ufw` antes de romper y si está apagado proponer ejecutar `provision.sh` |
| `rotura-1.sh --deshacer` con la terminal dentro de `/mnt/datos` | `umount` falla («target is busy») y `set -e` para el script | Que, si `umount` no puede desmontar, el script lo detecte y diga "sal de /mnt/datos y vuelve a lanzarme" |
| Quiero romper otra máquina (otro nombre de tarjeta, otra carpeta) | El nombre de la tarjeta (`ens18`) y las rutas están escritos dentro de cada script | Que el nombre de la tarjeta y la carpeta se puedan indicar con opciones (`getopts`, por ejemplo `-i` y `-c`) o se lean de un solo sitio en vez de estar escritos dentro de cada script |
| Reinicio `lab2` a mitad de una rotura | **Persisten** la 2 (`disable`), la 3 (`chmod`) y la 4 (regla borrada). **Desaparecen** la 5 (cambio temporal) y la 6 (procesos). En la 1, la imagen sigue pero el montaje se pierde. | Probar el reinicio con cada rotura, y que `reparar-todo.sh` sea lo primero que se ejecute para partir siempre de un estado conocido |