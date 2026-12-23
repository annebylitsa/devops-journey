# Scripts de Bash 

**Entorno:** Máquina virtual Ubuntu Server 24.04 en Proxmox, con Bash versión 5.2.21(1)-release (x86_64-pc-linux-gnu) y ShellCheck versión 0.9.0.


**Objetivo:** Practicar Bash con scripts pequeños que comprueban cosas de la máquina y de la red (variables, comillas, `if`, bucles, funciones, opciones y códigos de salida), que fallan en voz alta cuando algo va mal, y verificar que están bien escritos con ShellCheck.

También hay un script que **protege datos**: `backup.sh` hace una copia comprimida con fecha, la **verifica** y **solo entonces borra las más viejas**, y lo lanza un *timer* de systemd.

Y uno que **vigila**: `healthcheck.sh`, lanzado cada 5 minutos por otro *timer* en `devops-lab2`, mira la salud de la máquina y apunta cada fallo con fecha en un archivo.


## Qué hay

1. **`comprobar-ping.sh`**
    **Qué hace**: comprobar si las máquinas indicadas como argumento responden a `ping`.

    **Cómo se usa**: se ejecuta junto con un argumento como mínimo, la máquina o las máquinas que queremos saber si responden a ping. 

    - Ejemplo: `./comprobar-ping.sh 127.0.0.1 example.com`

    **Códigos de salida**: `0` si todas responden, `1` si alguna máquina falló, `2` si se ejecuta el script sin argumento.

2. **`alerta-disco.sh`**
    **Qué hace**: alarma automática que avisa si el uso de un disco o carpeta llega al umbral. Si no puede medirlo, lo dice y sale con un código distinto del de la alarma.

    **Cómo se usa**: con tres opciones, todas opcionales: `-u UMBRAL` (número entero; por defecto `80`), `-d RUTA` (disco o carpeta a medir; por defecto `/`) y `-h` (muestra la ayuda). El orden de las opciones no importa. El umbral ya **no** se da suelto (`./alerta-disco.sh 90` da error): se da con `-u`.

    - Ejemplos: `./alerta-disco.sh -u 90` · `./alerta-disco.sh -d /tmp -u 1`

    **Códigos de salida**: `0` si el uso está por debajo del umbral, `1` si el uso es igual o mayor (alarma), `2` si se usa mal (umbral que no es un número entero, opción desconocida, a una opción le falta el valor o sobran argumentos sueltos) y `3` si no se pudo medir (por ejemplo, la ruta de `-d` no existe).

3. **`renombrar.sh`**
    **Qué hace**: cambiar la extensión de los archivos de la carpeta indicada **sin pisar nada y diciendo la verdad**: si el archivo de destino ya existe, lo salta con un aviso y sigue con los demás; si `mv` falla, lo dice y no escribe el `->`.

    **Cómo se usa**: se ejecuta con tres argumentos que son la **carpeta** donde están esos archivos, la **extensión vieja** que se quiere cambiar y la **extensión nueva** que se quiere poner, las extensiones van sin el `.` delante. Ejecutarlo dos veces seguidas es seguro: la segunda no cambia ni destruye nada.

    - Ejemplo: `./renombrar.sh /tmp/prueba20 txt md`

    **Códigos de salida**: `0` si todo fue bien (o no había nada que hacer), `1` si algún archivo no se renombró (porque el destino ya existía o porque `mv` falló) y `2` si la carpeta indicada no existe o si el número de argumentos no es 3 (carpeta, ext. vieja, ext. nueva).

4. **`menu.sh`**
    **Qué hace**: enseña opciones, espera a que se escoja una, hace lo que toque y repite hasta que se elija Salir

    **Cómo se usa**: se ejecuta sin argumentos, una vez en funcionamiento permite elegir entre ver espacio del disco o salir. Las opciones se escogen **escribiendo el número de la opción** y pulsando **Enter**. Si se elige la primera, el menú se repite hasta que el usuario decida salir. Si se escoge cualquier otra cosa el script responderá `No te he entendido: (opción escrita por el usuario)` y volverá el menú.
    
    - Ejemplo: `./menu.sh`

    **Códigos de salida**: `0` para éxito 

5. **`comprobar-lista.sh`**
    **Qué hace**: lee un archivo con una máquina por línea y hace `ping` a cada una. Se salta las líneas vacías y las que empiezan por `#` (comentarios).

    **Cómo se usa**: se ejecuta con un único argumento, el archivo con la lista. Escribe `RESPONDE` o `NO RESPONDE` para cada máquina.

    - Ejemplo: `./comprobar-lista.sh maquinas.txt`

    **Códigos de salida**: `0` si todas responden, `1` si alguna no responde y `2` si no se le da exactamente un argumento.

6. **`backup.sh`**
    **Qué hace**: crea una copia comprimida (`.tar.gz`) de una carpeta con la fecha y la hora en el nombre, **verifica** que la copia se puede leer y **solo entonces** borra las copias más viejas, quedándose con las últimas N. Apunta lo que hace en `backup.log` dentro de la carpeta de copias.

    **Cómo se usa**: con cuatro opciones: `-s ORIGEN` (carpeta de la que hacer la copia, **obligatoria**), `-o DESTINO` (dónde guardar las copias; por defecto `~/copias`), `-k N` (cuántas copias conservar, un entero mayor que 0; por defecto `7`) y `-h` (muestra la ayuda). El orden de las opciones no importa.

    - Ejemplo: `./backup.sh -s ~/datos-prueba -o ~/copias-prueba -k 3`

    **Códigos de salida**: `0` si todo fue bien (o con `-h`), `1` si la copia o su verificación fallaron (en ese caso borra la copia a medias y **no rota**), `2` si se usa mal (falta `-s`, `-k` que no es un entero mayor que 0, opción desconocida o argumentos sueltos) y `3` si el origen no existe o no es una carpeta.

    **El orden importa**: **crear → verificar → rotar**. Se borra lo viejo solo cuando la copia nueva ya se ha comprobado; así un fallo nunca me cuesta una copia buena.

7. **`log-report.sh`**
    **Qué hace**: lee un registro de acceso de nginx (formato `combined`) y escribe un informe con **cuatro secciones**: las N IPs que más peticiones hacen, cuántas peticiones hay por código de estado, las rutas que dieron 404 y las peticiones por hora del día. Las líneas que no encajan con el formato se cuentan aparte como `sin código`.

    **Cómo se usa**: `./log-report.sh ARCHIVO [N]`. `ARCHIVO` es el registro (obligatorio) y `N` cuántas IPs enseñar en el top (opcional, un entero mayor que 0; por defecto `5`).

    - Ejemplo: `cd ~/devops-journey/labs/log-report && ../../scripts/log-report.sh muestra-nginx.log 3`

    **Códigos de salida**: `0` si hace el informe (también si el archivo está vacío: lo dice y sale con `0`, no es un error), `2` si se usa mal (sin argumentos, con demasiados, o con una `N` que no es un entero mayor que 0) y `3` si no puede leer el archivo.

    **Por qué cuenta con `awk` y no con `grep -c`**: con `set -e`, `grep -c` **sale con 1 cuando no encuentra nada** y mataría el script en silencio en un log sin 404. `awk` sale con `0` aunque no case nada, y `n + 0` escribe un `0` en lugar de una línea vacía.

8. **`healthcheck.sh`**
    **Qué hace**: hace **siete comprobaciones de salud** de la máquina y escribe una línea `OK` o `FALLO` por cada una: disco usado (**de cada disco montado**), memoria usada, carga de la CPU, un servicio activo, un puerto escuchando, que **se resuelvan los nombres** (DNS) y que **mi web conteste con mi página**. Al final escribe cuántos problemas hay. Con `-a`, además apunta cada `FALLO` en un archivo, con fecha y máquina. **Mide y avisa; no arregla nada.**

    **Cómo se usa**: con siete opciones, todas opcionales, y `-h`: `-d N` (% de disco usado a partir del cual falla; por defecto `80`), `-m N` (% de memoria usada; por defecto `80`), `-c N` (carga de 5 minutos como % de los núcleos; por defecto `100`), `-r RUTA` (disco o carpeta a medir; por defecto, **todos los discos montados**), `-s NOMBRE` (servicio que debe estar activo; por defecto `ssh`), `-p N` (puerto que debe estar escuchando; por defecto `22`), `-a ARCHIVO` (archivo donde apuntar los fallos; por defecto, ninguno) y `-h` (muestra la ayuda). El orden de las opciones no importa.

    - Ejemplos: `./healthcheck.sh` · `./healthcheck.sh -s nginx -p 80` · `./healthcheck.sh -d 99 -m 1` · `./healthcheck.sh -r /boot` · `sudo ./healthcheck.sh -s nginx -p 80 -c 70 -a /var/log/salud/alertas.log`
    - **En `devops-lab2` lo lanza `salud.timer` cada 5 minutos** (lo pone `provision.sh`): cómo leer lo que dice y qué hacer con cada fallo, en [`proyecto-final/runbook.md`](../proyecto-final/runbook.md).

    **Códigos de salida**: `0` si todo está bien (o con `-h`), `1` si alguna comprobación falla, `2` si se usa mal (opción desconocida o un valor que no es un número entero) y `3` si no pudo medir algo (por ejemplo, la ruta de `-r` no existe, o no pudo sacar la lista de los discos).

    **Cómo mide cada cosa**:
    - **Discos**: primero saco la lista de los discos montados con `df --output=target -x tmpfs -x devtmpfs -x squashfs | tail -n +2`, y después, con un `for`, `df --output=pcent` sobre cada uno, quedándome solo con las cifras. Quito `tmpfs` y `devtmpfs` porque viven en la memoria (no son discos) y `squashfs` porque son paquetes *snap* montados de solo lectura, siempre al 100 %. `tail -n +2` quita la cabecera `Mounted on`. Así sirve en máquinas con discos distintos sin cambiar el script.
    - **Memoria**: de `/proc/meminfo`, `(MemTotal - MemAvailable) * 100 / MemTotal`. Uso `MemAvailable` y **no** `MemFree` porque Linux usa la memoria «libre» como caché y la devuelve al instante cuando un programa la necesita: `MemFree` casi siempre parece estar a punto de acabarse y no pasa nada.
    - **Carga**: el campo de 5 minutos de `/proc/loadavg`, multiplicado por 100 y dividido entre el número de núcleos (`nproc`). Así la carga sale como **% de lo que cabe**: `2.00` es el 50 % de una máquina de 4 núcleos y el 200 % de una de 1.
    - **Servicio**: `systemctl is-active --quiet NOMBRE` (no escribe nada: solo contesta con el código).
    - **Puerto**: `ss -tln | grep -q ":PUERTO "`. **El espacio del final es importante**: sin él, `:80` también casaría con `:8080`.
    - **Nombres (DNS)**: `getent ahosts github.com > /dev/null`. Solo miro el código: `0` si encuentra el nombre, `2` si no.
    - **Mi web**: `curl -s --connect-timeout 5 -H "Host: provision.local" http://127.0.0.1/ | grep -q "Provisionado"`. **Un `200` no prueba que sea mi página**: si nginx no reconoce el nombre, contesta con su sitio por defecto y también da `200`. Por eso busco un texto de mi página. `--connect-timeout 5` hace que no se quede esperando si nadie contesta.
    - **Alertas (`-a`)**: cada `FALLO` añade al final del archivo (`>>`) una línea con `date '+%F %T'`, `hostname`, `FALLO` y el texto. Los `OK` no se apuntan: el archivo solo tiene lo que ha ido mal. El archivo no existe hasta el primer fallo.
    - **Decimales**: Bash solo entiende enteros (`[[ 0.52 -ge 1 ]]` da error), así que `awk` convierte `0.52` en `52` con `int()` y Bash divide con `$(( ))`.

    **Umbrales por defecto y por qué los elegí**:

    | Qué mide | Por defecto | Por qué ese valor | Cómo lo cambio |
    |---|---|---|---|
    | Disco usado | `80` % | El mismo que `alerta-disco.sh`: deja margen para actuar antes de que se llene, y con el disco lleno casi todo empieza a fallar | `-d N` (y `-r RUTA` para medir un solo disco o carpeta) |
    | Memoria usada | `80` % | La lectura de «Linux ate my RAM» dice que hay que preocuparse cuando `available` baja del 20 %: eso es un 80 % usado | `-m N` |
    | Carga (5 min) | `100` % de los núcleos | `100` % es «todos los núcleos ocupados»: a partir de ahí ya hay procesos esperando CPU. La lectura de Scout dice que `0.70` (70 %) es «investígalo»; elegí 100 para no tener falsas alarmas, y se puede bajar con `-c 70` | `-c N` |
    | Servicio activo | `ssh` | Es el servicio que me deja entrar en la máquina: si está parado, la pierdo | `-s NOMBRE` |
    | Puerto escuchando | `22` | Es el puerto de `ssh`; va con el servicio de arriba | `-p N` |
    | Nombre que debe resolverse | `github.com` | Es de donde la máquina descarga el repo: si no se resuelve, `git pull` tampoco funciona | En el script: la variable `nombre_dns` |
    | Mi web | `provision.local`, con el texto `Provisionado` | Es el sitio que pone `provision.sh` | En el script: las variables `web` y `texto_web` |

    **Un dato de mi máquina**: el disco raíz de `devops-lab` estaba al **84 %** el Día 23 y al **81 %** el Día 28, así que con el umbral por defecto (80) el chequeo **siempre** marca `FALLO` en el disco. Lo dejo así a propósito y lo apunto: para esa máquina haría falta limpiar el disco o subir el umbral (`-d 90`).

9. **`provision.sh`**
    **Qué hace**: deja una máquina Ubuntu **preparada de la misma manera cada vez que se ejecuta**: se puede lanzar una vez o diez y el resultado es el mismo (es *idempotente*). Antes de cambiar nada comprueba dos cosas: que se ejecuta como root y que **mi clave SSH está autorizada** (`/home/$SUDO_USER/.ssh/authorized_keys` existe y no está vacío); si falta la clave, sale sin tocar nada, para no cerrar la contraseña y quedarme fuera. Después hace nueve cosas, en este orden: (1) crea el usuario `despliegue` **si no existe**; (2) instala `nginx` y `curl`; (3) crea la carpeta `/var/www/provision` con una página `index.html` y se la da a `despliegue`; (4) escribe el sitio de nginx `provision.local`, lo enciende con un enlace en `sites-enabled`, comprueba la sintaxis (`nginx -t`) y aplica el cambio con `reload`; (5) configura el cortafuegos `ufw`: entrante denegado, saliente permitido y abiertos el 22 y el 80; (6) deja **SSH solo con clave**: escribe `/etc/ssh/sshd_config.d/00-endurecer.conf` (sin contraseña, sin root), comprueba la configuración con `sshd -t` y la aplica con `reload`; (7) programa **una copia de la web cada noche**: crea `/var/backups/provision` para `despliegue`, copia `backup.sh` a `/usr/local/bin/`, escribe `copia-web.service` y `copia-web.timer` (todos los días a las 3:00, guarda las 7 últimas copias) y enciende el timer; (8) deja la máquina **vigilada**: crea `/var/log/salud`, copia `healthcheck.sh` a `/usr/local/bin/`, escribe `salud.service` (lanza el chequeo con `-s nginx -p 80 -c 70 -a /var/log/salud/alertas.log`) y `salud.timer` (cada 5 minutos), escribe la rotación semanal de las alertas en `/etc/logrotate.d/salud` (guarda 4 semanas, comprimidas) y enciende el timer; (9) comprueba al final con `curl` que el sitio contesta **con mi página** y que **los dos timers** (copias y chequeo) están activos. Cada paso escribe una línea que empieza por `CREADO`, `YA ESTABA` o `ASEGURADO`.

    **Cómo se usa**: sin opciones y **con `sudo`** (no entrando como root, porque necesita saber quién lo lanza para encontrar la clave): `sudo ./provision.sh`. Se puede ejecutar las veces que haga falta. Necesita `backup.sh` y `healthcheck.sh` en la misma carpeta, porque los copia desde ahí.

    - Ejemplo: `sudo ./provision.sh` · y, para guardar lo que escribe: `sudo ./provision.sh > ~/informe.txt 2>&1`
    - Uso desde una VM vacía: ver [`proyecto-final/README.md`](../proyecto-final/README.md).

    **Códigos de salida**: `0` si todo quedó en su sitio, `1` si al final el sitio no contesta con mi página o alguno de los dos timers (copias o chequeo) no está activo, `2` si no se ejecuta como root (escribe `Ejecútame con sudo: sudo ./provision.sh`) y `3` si no encuentra mi clave SSH (no toca nada).

    **Por qué se puede repetir sin problema**: no uso ningún comando que falle o duplique algo la segunda vez, o, si lo uso, miro antes:

    | Paso | Cómo lo hago | Qué pasa la 2.ª vez |
    |---|---|---|
    | Usuario | `if id "$usuario"` **mira antes**; `useradd` solo se ejecuta si no existe (si lo ejecutara con el usuario ya creado, saldría con el código `9`) | Escribe `YA ESTABA` |
    | Paquetes | `apt-get install -y nginx curl` | `apt-get` dice que ya están en la última versión |
    | Carpeta y página | `mkdir -p`, `>` (sustituye el archivo entero) y `chown -R` | Queda igual |
    | Sitio de nginx | `>` para escribir el archivo y `ln -sfn` para el enlace (con `ln -s` daría error `File exists`) | Queda igual; `nginx -t` y `reload` se repiten sin efecto |
    | Cortafuegos | `ufw default ...`, `ufw allow 22/tcp`, `ufw allow 80/tcp` y `ufw --force enable` | `ufw` escribe `Skipping adding existing rule` en las reglas que ya existían |
    | SSH solo con clave | `printf ... >` escribe el archivo entero; `sshd -t` y `systemctl reload ssh` | Queda igual; el `reload` se repite sin efecto |
    | Copias | `mkdir -p`, `cp` (sobrescribe), `>` para las dos unidades, `daemon-reload` y `enable --now` | Queda igual; el timer sigue activo |
    | Vigilancia | Lo mismo que las copias, y `>` también para el archivo de logrotate | Queda igual; el timer sigue activo y `alertas.log` **no se toca** (no lo escribe `provision.sh`, solo el chequeo) |

    **Por qué lo escribí así**:
    - **`apt-get` y no `apt`**: `apt` es para usarlo a mano y no garantiza que su salida o su comportamiento sean los mismos entre versiones; `apt-get` mantiene la compatibilidad, que es lo que quiero en un script.
    - **`>` y no `>>`** para el archivo del sitio: con `>>` el bloque `server { ... }` se duplicaría en cada ejecución y nginx daría error.
    - **`set -euo pipefail`**: si `nginx -t` falla, el script se **para antes del `reload`** y nginx sigue con la configuración que ya tenía cargada. Lo mismo con `sshd -t` antes del `reload` de SSH.
    - **El 22 se abre antes de `ufw --force enable`**: si se activa el cortafuegos sin la regla del 22, se cierra la sesión SSH desde la que estoy trabajando y no puedo volver a entrar. **`--force`** evita la pregunta `y/n`, que un script no puede contestar. Y **antes de cerrar la sesión vieja abro una nueva** para comprobar que entra.
    - **La clave se comprueba al principio**, no justo antes de cerrar la contraseña: si falta, el script sale sin haber cambiado nada y la máquina no se queda a medias.
    - **`$SUDO_USER` y no `~`**: con `sudo`, `~` es `/root`; la clave está en la carpeta del usuario que lanzó el script, y su nombre está en `$SUDO_USER`.
    - **El archivo de SSH empieza por `00-`**: en `sshd_config.d/` se leen por orden y, para cada opción, **gana el primero** que la dice; así gana a cualquier otro archivo de esa carpeta que diga lo contrario.
    - **`copia-web.timer` y no la ruta** en la comprobación final: `systemctl` busca las unidades por su nombre; con la ruta del archivo buscaría otra cosa y contestaría siempre «no activo».
    - **`salud.service` sin `User=`**, al contrario que `copia-web.service`: el chequeo tiene que escribir en `/var/log/salud`, que es de root. Con `User=despliegue` daba `Permission denied` al apuntar el primer fallo, y `set -e` cortaba el chequeo justo ahí.
    - **`salud.timer` sin `Persistent=true`**, al contrario que el de las copias: si la máquina estuvo apagada, no hace falta recuperar los chequeos perdidos; el siguiente llega en 5 minutos como mucho.
    - **La rotación con `delaycompress`**: el `.1` se queda sin comprimir una semana más, así se puede leer con `cat` y no hace falta `zcat` para la semana pasada.
## Cómo se comprueba

Para comprobar con ShellCheck todos los scripts dentro del directorio, ejecuto el siguiente comando desde `~/devops-journey`:
    `shellcheck scripts/*.sh` → sin salida y `echo "$?"` da 0.

### **Caso 1:** `./comprobar-ping.sh 127.0.0.1 nombre-que-no-existe.invalid example.com`

```
RESPONDE    127.0.0.1
NO RESPONDE nombre-que-no-existe.invalid
RESPONDE    example.com

```

El script se ejecuta e imprime qué máquinas responden o no. Con `echo "$?"` he observado que el código de salida es `1` ya que una de las máquinas no ha respondido.

**ShellCheck** no ha observado ningún error en la escritura del script

### **Caso 2:** `./alerta-disco.sh -u 34`

```
ALERTA: / está al 86% (umbral 34%)

```

El script ejecuta `df --output=pcent / | tail -n 1 | tr -dc '0-9'` y comprueba si el resultado es mayor o menor que el umbral indicado, `34` en este caso. Al ser más alto, imprime un mensaje de alerta que indica que el disco `/` está al 86% siendo el umbral 34%. Ejecutar `echo "$?"` tras esto devuelve `1`.

**ShellCheck** no ha observado ningún error en la escritura del script

### **Caso 3:** `./renombrar.sh /tmp/prueba19 txt md`

Previamente he creado la carpeta `/tmp/prueba19` y dentro de esta hice `touch "informe 1.txt" notas.txt "mi lista.txt" foto.jpg`, creando varios archivos que servirían para poner el script a prueba.


```
/tmp/prueba19/informe 1.txt -> /tmp/prueba19/informe 1.md
/tmp/prueba19/mi lista.txt -> /tmp/prueba19/mi lista.md
/tmp/prueba19/notas.txt -> /tmp/prueba19/notas.md

```

El script ejecuta un bucle `for` pasando por los archivos con la terminación `txt` dentro de la carpeta `/tmp/prueba19` y luego cambia esta terminación a `md`, indicando esto en su respuesta.

**ShellCheck** no ha observado ningún error en la escritura del script, pero forcé uno quitando comillas a varias variables para ver cómo actuaba la herramienta. Identificó esos errores con exactitud y ofreció una explicación corta junto con enlaces por si necesitaba más información.


### **Caso 4:** `./menu.sh`

```
Menú
 1) Ver el uso del disco
 2) Salir
-> 1
Filesystem                         Size  Used Avail Use% Mounted on
/dev/mapper/ubuntu--vg-ubuntu--lv   12G  9.1G  1.6G  86% /
Menú
 1) Ver el uso del disco
 2) Salir
-> 3
No te he entendido: 3
Menú
 1) Ver el uso del disco
 2) Salir
-> 2

```

El script ejecuta un menú de opciones, para probarlas todas primero escribí `1` que mostró el resultado del comando `df -h`, luego escribí `3` que no figura entre las opciones y me devolvió `No te he entendido: 3`. Finalmente escribí `2` para cerrar el menú.

**ShellCheck** no ha observado ningún error en la escritura del script, pero de nuevo forcé uno eliminando el `-r` de la línea `read -r -p "-> " opcion`. ShellCheck indicó que ese comando sin el argumento `-r` puede entorpecer el funcionamiento.

### **Caso 5:** `./alerta-disco.sh -u abc` y `./alerta-disco.sh -d /no/existe`

```
El umbral debe ser un número entero: abc
Uso: ./alerta-disco.sh [-u UMBRAL] [-d RUTA] [-h]
  -u UMBRAL  porcentaje a partir del cual avisar (por defecto 80)
  -d RUTA    disco o carpeta a medir (por defecto /)
  -h         esta ayuda
```

Con `echo "$?"` he observado que el código de salida es `2` (mal uso).

```
df: /no/existe: No such file or directory
No pude medir: /no/existe
```

Aquí el primer mensaje lo escribe `df` y el segundo mi script. El código de salida es `3`, y no `1`, para que «no he podido medir» no se confunda con «el disco está lleno».

### **Caso 6:** `./renombrar.sh` con un destino que ya existe y con una carpeta sin permiso de escritura

Creé una carpeta con `a.txt` («viejo A»), `a.md` («nuevo A») y `b.txt`, y la ejecución dio:

```
SALTO (ya existe): /tmp/prueba20/ren/a.md
/tmp/prueba20/ren/b.txt -> /tmp/prueba20/ren/b.md
```

Código de salida `1`. `a.md` sigue diciendo `nuevo A` (no lo pisó) y `b.txt` sí se renombró. Al ejecutarlo otra vez solo sale el aviso del salto y el código sigue siendo `1`, porque `a.txt` sigue sin poder renombrarse.

Para probar un `mv` que falla, usé una carpeta con `chmod 555` (sin permiso de escritura, y por eso `mv` no puede renombrar dentro aunque el archivo tenga permisos):

```
mv: cannot move '/tmp/prueba20/ro/c.txt' to '/tmp/prueba20/ro/c.md': Permission denied
FALLO al mover: /tmp/prueba20/ro/c.txt
```

El primer mensaje lo escribe `mv` y el segundo mi script. Ya no escribe el `->` (ayer escribía el `->` y salía con `0` aunque no hubiera renombrado nada). Código de salida `1`.

### **Caso 7:** `./comprobar-lista.sh maquinas.txt`

`maquinas.txt` tiene un comentario (`# máquinas de prueba`), `127.0.0.1`, una línea vacía, `example.com` y `nombre-que-no-existe.invalid`:

```
RESPONDE    127.0.0.1
RESPONDE    example.com
NO RESPONDE nombre-que-no-existe.invalid
```

Código de salida `1`, porque una máquina no respondió. El comentario y la línea vacía no se tratan como máquinas.

Este script me lo dieron con fallos a propósito y lo arreglé yo. Los síntomas eran tres: salían como máquinas cosas que no lo eran (`#`, `máquinas`, `de`, `prueba`: el `for ... in $(cat ...)` partía el comentario por palabras), el script terminaba con `0` aunque hubiera máquinas que no respondían (la variable que se marcaba era `fallos` y la que se leía era `fallo`) y faltaban comillas en `$maquina`. Lo arreglé con un `while IFS= read -r maquina; do ... done < "$archivo"`, dos pruebas con `continue` para saltar las líneas vacías (`-z`) y las que empiezan por `#` (`[[ $maquina == '#'* ]]`), el nombre de variable bien escrito y `set -euo pipefail` completo.

### **Caso 8:** `backup.sh`: cómo reacciona a cada llamada

| Llamada | Qué hizo | Código |
|---|---|---|
| `./backup.sh -h` | Muestra el uso | 0 |
| `./backup.sh` | Muestra el uso | 2 |
| `./backup.sh -s /no/existe` | `El origen no existe o no es una carpeta` | 3 |
| `./backup.sh -s ~/datos-prueba -k 0` | `El numero de copias a conservar debe ser un entero mayor que 0: 0` | 2 |
| `./backup.sh -s ~/datos-prueba -k abc` | `El numero de copias a conservar debe ser un entero mayor que 0: abc` | 2 |
| `./backup.sh -s ~/datos-prueba sobra` | `Sobran argumentos sueltos` | 2 |
| `./backup.sh -x` | `./backup.sh: illegal option -- x` y el uso | 2 |
| `./backup.sh -s ~/datos-prueba -o ~/copias-prueba -k 3` | `OK /home/usuario/copias-prueba/copia-2026-12-07_171610.tar.gz (4.0K; conservadas: 3)` | 0 |

`-k 0` hay que rechazarlo: con `head -n -0` la rotación recibiría **todas** las copias y las borraría todas.

### **Caso 9:** restaurar una copia y compararla con el original

```
ls -1 ~/copias-prueba
mkdir /tmp/prueba21/restaurado2
tar -xzf ~/copias-prueba/copia-2026-12-08_101725.tar.gz -C /tmp/prueba21/restaurado2
diff -r ~/datos-prueba /tmp/prueba21/restaurado2
echo "$?"
```

`diff -r` **no escribe nada** y `echo "$?"` da `0`: lo restaurado es idéntico al original. **Restauro siempre en una carpeta nueva**, nunca encima de los datos. `tar -tzf` solo prueba que la copia **se puede leer**; **restaurar y comparar** prueba que **tiene lo que debe**.

### **Caso 10:** una copia es una foto del momento

Creé `informes/febrero.txt`, ejecuté `backup.sh` y listé con `tar -tzf ... | grep febrero`: sale **en la copia nueva** y **no en la anterior**, que se hizo antes de crear el archivo.

### **Caso 11:** el *timer* lo ejecuta solo

Con `backup.service` (`Type=oneshot`, `ExecStart` con `-k 3`) y `backup.timer` (`OnCalendar=minutely`), instalados en `/etc/systemd/system/`:

```
sudo systemctl start backup.service      # una vez, a mano, sin el timer
journalctl -u backup.service -n 5        # el OK: ... (4.0K; conservadas: 3) que escribe el script
sudo systemctl enable --now backup.timer
systemctl list-timers | grep backup
```

`status` del servicio muestra `inactive (dead)` al acabar: es un `oneshot`, **no es un fallo**. Tras unos 5 minutos:

```
ls -l ~/copias-prueba
total 16
-rw-rw-r-- 1 usuario usuario 2684 Dec  8 10:21 backup.log
-rw-r--r-- 1 usuario usuario  302 Dec  8 10:19 copia-2026-12-08_101914.tar.gz
-rw-r--r-- 1 usuario usuario  302 Dec  8 10:20 copia-2026-12-08_102010.tar.gz
-rw-r--r-- 1 usuario usuario  302 Dec  8 10:21 copia-2026-12-08_102124.tar.gz

tail -n 8 ~/copias-prueba/backup.log
2026-12-08 10:20:10 BORRADA /home/usuario/copias-prueba/copia-2026-12-08_101725.tar.gz
2026-12-08 10:20:10 OK /home/usuario/copias-prueba/copia-2026-12-08_102010.tar.gz (4.0K: conservadas: 3)
2026-12-08 10:21:24 BORRADA /home/usuario/copias-prueba/copia-2026-12-08_101825.tar.gz
2026-12-08 10:21:24 OK /home/usuario/copias-prueba/copia-2026-12-08_102124.tar.gz (4.0K: conservadas: 3)
2026-12-08 10:22:13 BORRADA /home/usuario/copias-prueba/copia-2026-12-08_101914.tar.gz
2026-12-08 10:22:13 OK /home/usuario/copias-prueba/copia-2026-12-08_102213.tar.gz (4.0K: conservadas: 3)
2026-12-08 10:23:01 BORRADA /home/usuario/copias-prueba/copia-2026-12-08_102010.tar.gz
2026-12-08 10:23:01 OK /home/usuario/copias-prueba/copia-2026-12-08_102301.tar.gz (4.0K: conservadas: 3)
```

Nota: el `ls` y el `tail` son de momentos distintos.

Hay **3 copias** y el registro tiene líneas `BORRADA ...`: las ha borrado **el sistema, sin que yo tocara nada**.

**Versión final:** `OnCalendar=*-*-* 03:00:00` con `Persistent=true` y `-k 7`. Con `systemd-analyze calendar "*-*-* 03:00:00"` comprobé la hora sin esperar: `Wed 2026-12-09 03:00:00 UTC`. `Persistent=true` hace que, si la máquina estaba apagada a esa hora, se ejecute al arrancar.

### **Caso 12:** `log-report.sh` con el log de muestra

La muestra (`labs/log-report/muestra-nginx.log`) está **inventada**: 72 peticiones con IPs de documentación (`203.0.113.x`, `198.51.100.x`, `192.0.2.x`) y **una línea malformada a propósito** (alguien habló cifrado, TLS, al puerto 80).

```
cd ~/devops-journey/labs/log-report
../../scripts/log-report.sh muestra-nginx.log
```

```
=== Informe de muestra-nginx.log (72 peticiones) ===

--- Las 5 IPs más frecuentes ---
18 203.0.113.7
16 198.51.100.23
12 192.0.2.44
8 203.0.113.99
7 203.0.113.15

--- Peticiones por código de estado ---
200 32
301 1
304 11
403 1
404 22
405 1
500 3
sin código: 1

--- Rutas con 404 (las más pedidas primero) ---
3 /wp-login.php
3 /contact.html
3 /admin
2 /phpmyadmin/
2 /favicon.ico
2 /.env
2 /blog/post-3.html
1 /xmlrpc.php
1 /robots.txt
1 /login
1 /.git/config
1 /backup.zip

--- Peticiones por hora del día ---
08h 6
09h 14
10h 22
11h 16
12h 9
13h 5
```

**Cómo sé que está bien**: los códigos más la fila `sin código` suman 72 (32+1+11+1+22+1+3+1) y las horas también (6+14+22+16+9+5). **La fila `sin código: 1`** es la línea malformada: sin ella, esa línea se colaba como un «código» falso (`"-"`) en la lista. Las rutas con la misma cuenta pueden salir en otro orden según el idioma del sistema.

| Llamada | Resultado | Código |
|---|---|---|
| `./log-report.sh` (sin argumentos) | mensaje de uso | `2` |
| `./log-report.sh muestra-nginx.log 0` | `N debe ser un entero mayor que 0: 0` y uso | `2` |
| `./log-report.sh muestra-nginx.log abc` | `N debe ser un entero mayor que 0: abc` y uso | `2` |
| `./log-report.sh no-existe.log` | `No puedo leer el archivo: no-existe.log` y el uso | `3` |
| `./log-report.sh vacio.log` (archivo vacío) | `El archivo está vacío: vacio.log` | `0` |
| un log sin ningún 404 | la sección de 404 dice `(ninguna)` | `0` |

**También lo ejecuté sobre el registro real de mi nginx** (24 peticiones, de tres orígenes: mi navegador, `devops-lab` y la propia `devops-lab2`): las cuatro secciones salieron y los totales cuadraban con `wc -l`. **No pego ese informe aquí porque lleva IPs de mi red.** **ShellCheck** sobre los siete scripts: sin avisos.

### **Caso 13:** `healthcheck.sh` con fallos de verdad

Para no depender de cómo esté mi máquina, **fuerzo los fallos**: un disco de prueba casi lleno y un servicio parado. Todo con fallos reales, no con datos inventados.

**a) Un disco casi lleno.** Preparé un disco pequeño de 64 MB (un archivo montado con `mount -o loop`, como el Día 9) en `/mnt/prueba23` y lo llené con `fallocate`:

```
./healthcheck.sh -r /mnt/prueba23; echo "código: $?"
```

```
=== Chequeo de salud de devops-lab · 2026-12-14 16:16 ===
FALLO Disco /mnt/prueba23: 98% (umbral 80%)
OK    Memoria: 27% usada (umbral 80%)
OK    Carga (5 min): 0% de 2 núcleos (umbral 100%)
OK    Servicio ssh: activo
OK    Puerto 22: alguien escucha

Resultado: 1 problema(s)
código: 1
```

Al borrar el relleno (`sudo rm /mnt/prueba23/relleno.bin`) y repetirlo: `OK    Disco /mnt/prueba23: 1% (umbral 80%)`, `Resultado: todo bien` y código `0`.

**b) Un servicio parado de verdad** (nginx en `devops-lab2`, pasando el script por `nano`):

```
~/healthcheck.sh -s nginx -p 80; echo "código: $?"
```

```
=== Chequeo de salud de devops-lab2 · 2026-12-14 17:30 ===
OK    Disco /: 54% (umbral 80%)
OK    Memoria: 10% usada (umbral 80%)
OK    Carga (5 min): 0% de 2 núcleos (umbral 100%)
FALLO Servicio nginx: no está activo
FALLO Puerto 80: nadie escucha

Resultado: 2 problema(s)
código: 1
```

Con nginx arrancado, las cinco líneas salen `OK` y el código es `0`. **Son dos `FALLO`** (el servicio y el puerto) porque el puerto 80 es el de nginx: si el servicio está parado, no hay nadie escuchando.

**c) Cómo fuerzo un fallo sin romper nada**: bajo el umbral. `-m 1` («falla si la memoria usada pasa del 1 %»), `-c 0` y `-s noexiste` hacen fallar la memoria, la carga y el servicio. **`-d 99` les quita de en medio el disco** (mi `/` está al 84 %): sin él, el código saldría 1 de todas formas y la prueba no demostraría nada.

| Llamada | Qué pasa | Código |
|---|---|---|
| `./healthcheck.sh -h` | escribe la ayuda | `0` |
| `./healthcheck.sh -d abc` | `La opción -d necesita un número entero: abc` y la ayuda | `2` |
| `./healthcheck.sh -z` | `getopts` se queja de la opción y sale la ayuda | `2` |
| `./healthcheck.sh -r /no/existe` | `No pude medir el disco: /no/existe` | `3` |
| `./healthcheck.sh -d 99 -m 1` | un solo `FALLO` (memoria) | `1` |
| `./healthcheck.sh -d 99 -c 0` | un solo `FALLO` (carga) | `1` |
| `./healthcheck.sh -d 99 -s noexiste` | un solo `FALLO` (servicio) | `1` |

**ShellCheck** sobre los ocho scripts: sin avisos y código `0`.

### **Caso 14:** `provision.sh` desde una máquina limpia, dos veces

`devops-lab2` ya tenía `nginx`, `curl` y `ufw` de otros días, así que **no es una máquina nueva**. Para acercarme, la dejo **como si el script no hubiera pasado nunca**, y lo ejecuto dos veces seguidas:

```
sudo userdel -r despliegue
sudo rm -f /etc/nginx/sites-enabled/provision /etc/nginx/sites-available/provision
sudo rm -rf /var/www/provision
sudo ufw --force reset
sudo systemctl reload nginx
```

**a) Comprobar que está limpia:**

```
id despliegue
id: ‘despliegue’: no such user

sudo ufw status
Status: inactive

ls /var/www
html  miweb  otraweb
```

**b) Dos ejecuciones, guardando lo que escribe cada una, y comparar:**

```
sudo ./provision.sh > ~/desdecero1.txt 2>&1; echo $?
0

sudo ./provision.sh > ~/desdecero2.txt 2>&1; echo $?
0

diff ~/desdecero1.txt ~/desdecero2.txt
1c1
< CREADO      usuario despliegue
---
> YA ESTABA  usuario despliegue
19,22c19,22
< Rules updated
< Rules updated (v6)
< Rules updated
< Rules updated (v6)
---
> Skipping adding existing rule
> Skipping adding existing rule (v6)
> Skipping adding existing rule
> Skipping adding existing rule (v6)
```

**La segunda ejecución solo cambia dos cosas**, y las dos son lo esperable:
- **Línea 1:** el usuario se crea la primera vez (`CREADO`) y la segunda ya existe (`YA ESTABA`).
- **Líneas 19 a 22:** `ufw` **añade** las reglas del 22 y del 80 la primera vez (`Rules updated`, una por IPv4 y otra por IPv6) y la segunda las **salta** porque ya están (`Skipping adding existing rule`).

Todo lo demás es **idéntico**, incluidas las líneas `ASEGURADO`.

**c) El resultado en la máquina es el mismo después de las dos ejecuciones:**

```
curl -s -H 'Host: provision.local' http://127.0.0.1/
<h1>Provisionado con provision.sh</h1>

sudo ufw status
Status: active

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW       Anywhere
80/tcp                     ALLOW       Anywhere
22/tcp (v6)                ALLOW       Anywhere (v6)
80/tcp (v6)                ALLOW       Anywhere (v6)
```

**Una trampa que me encontré:** con `curl -sI ... | head -n 1` (solo la primera línea) un `HTTP/1.1 200 OK` **no prueba que sea mi página**. Cuando se me olvidó un `;` en el archivo del sitio, `nginx -t` falló y el script se paró antes del `reload`, pero `curl` seguía dando `200`... **con la página de otro sitio** (`<h1>Hello, World!</h1>`): nginx no conocía `provision.local` y contestó con su sitio por defecto. **Por eso miro el cuerpo (`curl -s`) y no solo el código.**

**d) Otras pruebas:**

| Prueba | Qué pasa | Código |
|---|---|---|
| `./provision.sh` **sin** `sudo` | `Ejecútame con sudo: sudo ./provision.sh` y no toca nada | `2` |
| Un `;` que falta en el archivo del sitio | `nginx -t` falla y el script **se para antes del `reload`**; el sitio sigue contestando, pero con la configuración anterior (y el archivo roto queda en disco hasta que lo arreglo y vuelvo a ejecutar) | distinto de `0` |
| Romperla a mano (`sudo systemctl stop nginx` y `sudo rm /var/www/provision/index.html`) y volver a ejecutar | Con nginx parado `curl -sI` **no escribe nada** (no hay nadie escuchando); después del script, `HTTP/1.1 200 OK` otra vez: `systemctl enable --now` arranca nginx y `>` reescribe la página | `0` |

**ShellCheck** sobre los nueve scripts: sin avisos y código `0`.

### **Caso 15:** la vigilancia en `devops-lab2`: que avise sola

**a) Todo bien.** Lancé el chequeo a mano con el servicio, sin esperar al *timer*:

```
sudo systemctl start salud.service; echo $?
0

journalctl -u salud.service -n 14 --no-pager
... healthcheck.sh[51367]: === Chequeo de salud de devops-lab2 · 2026-12-22 14:56 ===
... healthcheck.sh[51367]: OK    Disco /: 53% (umbral 80%)
... healthcheck.sh[51367]: OK    Disco /boot: 11% (umbral 80%)
... healthcheck.sh[51367]: OK    Memoria: 12% usada (umbral 80%)
... healthcheck.sh[51367]: OK    Carga (5 min): 0% de 2 núcleos (umbral 70%)
... healthcheck.sh[51367]: OK    Servicio nginx: activo
... healthcheck.sh[51367]: OK    Puerto 80: alguien escucha
... healthcheck.sh[51367]: OK    Nombres: github.com se resuelve
... healthcheck.sh[51367]: OK    Web provision.local: contesta con mi págna
... healthcheck.sh[51367]: Resultado: todo bien

ls -l /var/log/salud/
total 0
```

**Dos discos** (`/` y `/boot`) sin decirle cuáles. Y **no hay `alertas.log`**: solo se crea con el primer fallo.

**b) Una avería, y el *timer* sin ayuda.** Paré nginx con `sudo systemctl stop nginx` y **no lancé nada**: esperé al siguiente chequeo del *timer* (minuto acabado en 0 o en 5).

```
cat /var/log/salud/alertas.log
2026-12-22 15:25:10 devops-lab2 FALLO Servicio nginx: no está activo
2026-12-22 15:25:10 devops-lab2 FALLO Puerto 80: nadie escucha
2026-12-22 15:25:10 devops-lab2 FALLO Web provision.local: no contesta con mi página
```

**Una sola avería, tres `FALLO`**: el servicio, el puerto y la web dependen de nginx. `systemctl --failed` listaba `salud.service` (el chequeo salió con `1`). Al arrancar nginx otra vez, el siguiente chequeo salió bien y `salud.service` **desapareció** de `--failed`; las líneas de antes **se quedaron** en el archivo: solo crece, lo vacía la rotación.

**c) La rotación.** `sudo logrotate -f /etc/logrotate.d/salud` y después `sudo ls -l /var/log/salud/`:

```
$ sudo logrotate -f /etc/logrotate.d/salud

$ sudo ls -l /var/log/salud
total 56
-rw-r----- 1 root adm      0 Dec 23 09:02 alertas.log
-rw-r--r-- 1 root root 46209 Dec 23 09:01 alertas.log.1
-rw-r--r-- 1 root root   155 Dec 22 15:25 alertas.log.2.gz
```


### Tabla «antes → ahora» (Día 19 → Día 20)

| Caso                        | Ayer                                                            | Hoy                                            | Qué línea lo consigue                                                                                                        |
| --------------------------- | --------------------------------------------------------------- | ---------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| Umbral que no es un número  | Nada: `abc` daba alarma y `90x` daba `OK`                       | Avisa de que el umbral debe ser un número, enseña el uso y sale con `2` | `if [[ ! $umbral =~ ^[0-9]+$ ]]; then echo "El umbral debe ser un número entero: $umbral" >&2` |
| Disco que no se puede medir | El script solo medía el disco raíz y no avisaba                 | Avisa de que no pudo medir la ruta indicada y sale con `3` | `uso=$(df --output=pcent "$ruta" \| tail -n 1 \| tr -dc '0-9') \|\| { echo "No pude medir: $ruta" >&2; exit 3; }` |
| Destino que ya existe       | Nada, sobreescribía sin decir nada                              | Avisa de que el destino ya existe y no lo toca | `if [[ -e $destino ]]; then echo "SALTO (ya existe): $destino" >&2` |
| `mv` que falla              | `mv` avisaba pero el script mentía (escribía el `->`)           | Avisa de que hubo un fallo al mover el archivo | `if mv "$archivo" "$destino"; then echo "$archivo -> $destino"; else echo "FALLO al mover: $archivo" >&2; hubo_problemas=1; fi` |

**Qué significa «fallar en voz alta y de forma segura»:** que el script detecta un error, avisa de qué error es (por el canal de errores) y para o sigue sin tocar lo que no debe, saliendo con un código distinto de 0. Tres pruebas de hoy: `./alerta-disco.sh -u abc` ya no dice `OK` ni `ALERTA`, sino que avisa y sale con `2`; `./alerta-disco.sh -d /no/existe` avisa de que no pudo medir y sale con `3`; `renombrar.sh` ya no pisa un archivo que existe ni escribe `->` cuando `mv` falla.


## Lo que me enseñó ShellCheck

**SC2231** (info): Quote expansions in this for loop glob to prevent wordsplitting, e.g. `"$dir"/*.txt` .

- Qué avisa: Una variable sin comillas dentro del comodín de un for si lleva espacios (mi carpeta), Bash la parte antes de aplicar el *. 

- Cómo se arregla: El arreglo concreto es `"$carpeta"/*."$vieja"`, con comillas solo en la parte variable y el `*` fuera.

**SC2086** (info): Double quote to prevent globbing and word splitting.

- Qué avisa: Parecido al caso anterior, la falta de comillas puede entorpecer el script y hacer que Bash parta por los espacios lo que sustituye si no va entrecomillado. Esto en `mv $archivo $nuevo` hace que `mv` reciba cuatro argumentos en vez de dos si el nombre del archivo es `mi lista.txt`. 

- Cómo se arregla: Añadiendo las comillas pertinentes, de modo que sería `mv "$archivo" "$nuevo"`.

**SC2162** (info): read without -r will mangle backslashes.

- Qué avisa: Indica que `read` interpreta las barras `\`, y ese caracter puede ser utilizado por el usuario como `escape` cuando responde al `read`, por lo que no conviene que sean interpretables. Con `-r` hacemos justo eso.

- Cómo se arregla: Añadiendo `-r` a `read` de modo que sería `read -r -p "-> " opcion`

**SC2154** (warning): fallo is referenced but not assigned (did you mean 'fallos'?).

- Qué avisa: Una variable se lee pero nunca se le dio valor. En `comprobar-lista.sh` yo marcaba `fallos` y comprobaba `fallo`, así que la comprobación nunca saltaba y el script salía con `0` aunque alguna máquina no respondiera.

- Cómo se arregla: Escribir el mismo nombre en los dos sitios (`$fallos`). Ayuda poner `set -u` (dentro de `set -euo pipefail`): sin él Bash tampoco avisaba.

**SC2034** (warning): fallos appears unused. Verify use (or export if used externally).

- Qué avisa: Es el mismo error visto desde el otro lado: una variable a la que se da valor y que no se lee en ningún sitio.

- Cómo se arregla: Igual que el anterior, el nombre bien escrito.

**SC2317** (info): Command appears to be unreachable. Check usage (or ignore if invoked indirectly).

- Qué avisa: Lo que va después de un `exit` no se ejecutará nunca. Me salió en una función de prueba (`morir`) que siempre termina con `exit 1`, y era lo que yo quería. Es solo un `info`, no un error.

- Cómo se arregla: No hace falta arreglarlo si es intencionado.


## Si falla

| Síntoma | Qué significa | Qué miro |
|---|---|---|
| `cannot execute: required file not found` al ejecutar el script | El intérprete de la primera línea no existe: el shebang está mal escrito (`#!bin/bash` en lugar de `#!/bin/bash`) | La **primera línea** del script, carácter a carácter |
| `command not found` en una línea que no esperaba un comando (por ejemplo `echo:` o `nombre = Ann`) | Bash tomó la primera «palabra» como un comando que no existe: un carácter de más pegado al comando, o espacios alrededor del `=` | La **primera palabra** de la línea y que las asignaciones no lleven espacios |
| `mv: target '1.md': No such file or directory` | Un nombre con espacios sin comillas se partió y `mv` recibió más argumentos de los debidos | Que **todo `$variable`** vaya entre comillas dobles; pasar ShellCheck |
| Un mensaje con un hueco vacío (`Encontrado: `) | Una variable que no existe o que se llama distinto (por ejemplo `f` en el `for` y `$archivo` dentro del bucle) | Que el nombre del `for` y el que uso dentro del bucle **coincidan** |
| `unbound variable` (por ejemplo `line 4: nmobre: unbound variable`) | `set -u` está activo y se usó una variable que nunca se definió: casi siempre una errata en el nombre | El **nombre de la variable** en la línea que dice el mensaje |
| `SALTO (ya existe): ...` (de `renombrar.sh`) y código `1` | El archivo de destino ya existe y el script no lo pisa | Decidir yo: renombrar a mano uno de los dos o borrar el que sobra, y volver a ejecutar |
| `No pude medir: ...` y código `3` (de `alerta-disco.sh`) | `df` no pudo medir la ruta de `-d`: no existe o no se puede leer | Que la ruta esté bien escrita (`ls` de esa ruta) |
| `option requires an argument -- u` o `illegal option -- x` y el uso, código `2` | La opción `-u` se escribió sin valor, o se usó una opción que el script no tiene. El primer mensaje lo escribe `getopts` y el uso, mi script | La ayuda del propio script: `./alerta-disco.sh -h` |
| `echo "$?"` da 1, 2 o 3 | `comprobar-ping.sh` y `comprobar-lista.sh`: 1 = alguna máquina no responde. `alerta-disco.sh`: 1 = uso igual o mayor que el umbral, 2 = mal uso, 3 = no se pudo medir. `renombrar.sh`: 1 = algún archivo no se renombró, 2 = mal uso | El **mensaje** que imprime el script (sale por stderr) y la cabecera del script |
| `El origen no existe o no es una carpeta` y código `3` (de `backup.sh`) | `-s` apunta a algo que no existe o que no es una carpeta | La ruta que he pasado (`ls -ld RUTA`) y que sea una carpeta |
| `El numero de copias a conservar debe ser un entero mayor que 0: ...` y código `2` | `-k` no es un entero mayor que 0; con `0` la rotación borraría todas las copias | El valor que he pasado a `-k` |
| `status` del servicio muestra `203/EXEC` | systemd no pudo ejecutar el `ExecStart` | La ruta absoluta (sin `~`), que el script tenga `chmod +x` y que el nombre esté bien escrito *(no me ha salido; lo leí en el Día 8)* |
| El *timer* está activo pero no hay copias nuevas | El *timer* se ejecuta pero el servicio falla, o el *timer* no es el que creo | `systemctl list-timers`, `systemctl status backup.service`, `journalctl -u backup.service -n 20` y `backup.log` |
| `No puedo leer el archivo: ...` y código `3` (de `log-report.sh`) | La ruta no existe o no tengo permiso de lectura | `ls -l` del archivo. Los registros de nginx son de `root` y del grupo `adm`: copiarlos con `sudo cat /var/log/nginx/access.log > mi-copia` (la redirección la abre mi shell, así que la copia es mía) |
| `N debe ser un entero mayor que 0: ...` y código `2` (de `log-report.sh`) | El segundo argumento no es un número entero positivo | Que `N` sea `5`, `10`…, sin signo ni letras |
| En los códigos aparece una fila `sin código: N` | Hay N líneas que no encajan con el formato `combined` (por ejemplo, alguien habló TLS al puerto 80) | `grep -n` de un trozo de esa línea para verla; `$9` ya no es el código en esa línea porque los campos se corren |
| La sección de 404 dice `(ninguna)` | Ningún 404 en ese registro; **no es un error** | Nada, o comprobar que el registro es el que quería |
| El informe sale con ceros o con cosas raras en un registro que sé que tiene datos | El registro no tiene el formato `combined`: `$9` no es el código | `head -n 2` del registro y contar los campos |
| Un script con `set -e` muere en silencio al contar con `grep -c` | `grep` sale con 1 cuando no encuentra nada, aunque `-c` escriba `0` | `echo "$?"` justo después; usar `awk` con `n + 0` o `grep -c ... \|\| true` |
| `La opción -d necesita un número entero: ...` y código `2` (de `healthcheck.sh`) | Una opción numérica (`-d`, `-m`, `-c`, `-p`) recibió algo que no es un entero, como `abc` o `0.5` | El valor que pasé a esa opción: tiene que ser `50`, `90`… sin letras, puntos ni signos |
| `No pude medir el disco: ...` y código `3` (de `healthcheck.sh`) | `df` no pudo medir la ruta de `-r`: no existe o no se puede leer | Que la ruta esté bien escrita (`ls -ld RUTA`) |
| `FALLO Servicio X: no está activo` | `systemctl is-active` dijo que no: el servicio está parado, falló, o el nombre no existe | `systemctl status X` y `journalctl -u X -n 20`. Si el nombre no existe sale con 4; si existe y está parado, con 3 |
| `FALLO Puerto N: nadie escucha` y el servicio **sí** está activo | El servicio está en marcha pero no escucha en ese puerto (puerto equivocado, escucha en otro, o aún está arrancando) | `sudo ss -tlnp` para ver qué escucha en cada puerto, y la configuración del servicio |
| `FALLO Disco` **siempre**, en una máquina que parece bien | El disco está por encima del umbral de verdad (el mío estaba al 84 % con umbral 80) | `df -h` y `du -xh / --max-depth=1 \| sort -rh \| head` para ver qué ocupa; o subir el umbral con `-d` si es lo esperado |
| `Carga (5 min): 0%` aunque la máquina está ocupada | La carga de **5 minutos** promedia y tarda en enterarse de un pico reciente | `uptime` (muestra 1, 5 y 15 minutos) y `top` para ver quién consume ahora |
| Los `FALLO` desaparecen al guardar el informe con `./healthcheck.sh > informe.txt` | Los `FALLO` se estaban escribiendo por el canal de errores (`>&2`) y la redirección `>` solo guarda la salida normal | Que solo los mensajes de **error de uso** y de «No pude medir…» lleven `>&2`; probar con `./healthcheck.sh 2>/dev/null` |
| `Ejecútame con sudo: sudo ./provision.sh` y código `2` | El script se ejecutó sin ser root (`$EUID` no es `0`) y se niega a tocar nada | Ejecutarlo con `sudo ./provision.sh` |
| `nginx -t` da error y el script se para (no llega al `reload`) | El archivo del sitio tiene un error de sintaxis (a mí me faltaba un `;`). `set -e` para antes del `reload`: **nginx sigue con la configuración anterior**, pero **el archivo roto queda en disco**: si se reiniciara nginx ahora, podría no arrancar | Leer el mensaje de `nginx -t` (dice archivo y línea), arreglar esa línea **en el script** y ejecutarlo otra vez: reescribe el archivo y lo repara |
| `curl` da `200`, pero la página no es la mía (por ejemplo, `Hello, World!`) | nginx no reconoce el nombre del sitio y contesta con su **sitio por defecto** | `curl -s -H 'Host: provision.local' http://127.0.0.1/` (sin `-I`, para ver el cuerpo), `ls -l /etc/nginx/sites-enabled` y el `server_name` del archivo del sitio |
| `El sitio no contesta` y código `1` | Todo lo anterior salió bien, pero al final `curl` no recibió una respuesta correcta de nginx | `systemctl status nginx`, `curl -sI -H 'Host: provision.local' http://127.0.0.1/` y los últimos mensajes de nginx con `journalctl -u nginx -n 20` |
| `curl -sI ...` **no escribe nada** y `echo $?` da `0` | Nadie escucha en el puerto 80 (nginx parado). Con `-s` `curl` no enseña el error, y el `0` es el de `head` (la **última** orden de la tubería), no el de `curl` | `systemctl status nginx`; para ver el código de `curl`, ejecutarlo **sin** `\| head` y mirar `echo $?` (sale `7`: no pudo conectar) |
| `ERROR: Bad port` al escribir una regla de `ufw` a mano | Puse el protocolo antes del puerto (`tcp/22`) | El puerto va primero: `22/tcp` |
| `No pude listar los discos` y código `3` (de `healthcheck.sh`) | `df --output=target …` falló al sacar la lista de los discos montados | `df --output=target -x tmpfs -x devtmpfs -x squashfs` a mano, para ver el error |
| `FALLO Nombres: github.com no se resuelve` | La máquina no puede traducir nombres a direcciones (DNS) | `resolvectl status` (qué servidor DNS usa) y `getent ahosts example.com` |
| `FALLO Web provision.local: no contesta con mi página` y el servicio y el puerto dan `OK` | nginx contesta, pero no con mi página: otro sitio, un `403` o falta el `index.html` | `curl -sI -H 'Host: provision.local' http://127.0.0.1/ \| head -n 1` y `ls -l /var/www/provision` |
| `salud.service` en `systemctl --failed`, pero `alertas.log` no existe y `status` dice `…alertas.log… denied` | El chequeo no pudo **escribir** el archivo (*Permission denied*): `salud.service` tenía `User=despliegue` y `/var/log/salud` es de root. `set -e` cortó el chequeo justo después del primer `FALLO` | `systemctl status salud.service --no-pager` (la línea que acaba en `denied`) y `ls -ld /var/log/salud`. Quitar `User=` del servicio en `provision.sh` |
| `logrotate`: `unknown option 'notifyempty'` o `extra arguments for create` y `skipping` | Una palabra mal escrita (es `notifempty`) o la `}` en la misma línea que `create`: logrotate **se salta** ese archivo y no lo rota | `sudo logrotate -d /etc/logrotate.d/salud` (dice la línea) · la `}` va sola en su línea |


## Límites

- `set -e` **no avisa dentro de un `if` ni con `&&` o `||`**: lo vi con un `ls /no/existe` dentro de un `if` y con `||`; el script siguió y solo paró el `ls` que iba solo. Por eso la red de seguridad no sustituye a comprobar los casos que me importan.
- `comprobar-ping.sh` y `comprobar-lista.sh` dependen de `ping`: un cortafuegos puede bloquearlo, y «NO RESPONDE» no significa que la máquina esté caída.
- **Las copias viven en la misma máquina** que los datos: si muere el disco, mueren las dos. Cumplo **1 de 3** de la regla 3-2-1 (3 copias, 2 tipos de soporte, 1 fuera de casa).
- **`tar -tzf` solo comprueba que la copia se puede leer**, no que tenga los datos correctos. Por eso restauro y comparo con `diff -r` a mano.
- **Si dos copias se hacen en el mismo segundo**, tienen el mismo nombre y la segunda **pisa** a la primera en silencio. Con el *timer* no pasa (una vez al día), pero ejecutándolo a mano dos veces seguidas sí podría.
- **`-o` borra cualquier `copia-*.tar.gz` de esa carpeta** (la rotación solo cuenta nombres): si apunto `-o` a una carpeta con archivos con ese patrón que no son del script, también se pueden borrar.
- **Las copias no están cifradas** y se hacen siempre completas (no incrementales).
- **`log-report.sh` solo entiende el formato `combined` de nginx**: los campos se cogen por posición (`$1` es la IP, `$9` el código). Con otro formato el informe sale con cosas raras sin avisar. Lo único que detecta es una línea que no parece tener código (`sin código`), pero esa línea **no se analiza**, solo se cuenta.
- **Las horas son «hora del día» y mezclan todos los días del registro**: un registro de varios días suma las 10h de todos. Agrupar por día y hora queda pendiente.
- **Los empates en un top salen en un orden no definido**, y puede cambiar entre máquinas o idiomas: hay que comparar las cifras, no la posición.
- **No lee registros rotados `.gz`** (haría falta `zcat`).
- **El informe contiene IPs de personas reales**: no se publica un informe de un registro real sin taparlas (por ejemplo con `sed`, dejando `.xxx` en el último número), y aun así **se pierde información**: IPs distintas pasan a parecer la misma.
- **Con `set -o pipefail` y un registro enorme**, `sort ... | head` podría acabar con `SIGPIPE` y matar el script. No pasa con registros pequeños; no lo he probado con uno grande.
- **`healthcheck.sh` vigila solo `devops-lab2`, desde dentro, y nadie recibe un aviso.** Lo lanza `salud.timer` cada 5 minutos y apunta los fallos en un archivo, pero si nadie lo lee, una avería puede durar días. Y lo que se corta fuera de la máquina (el cortafuegos, la red) no lo ve: por dentro todo funciona. Más en el [runbook](../proyecto-final/runbook.md).
- **La web la compruebo pidiendo la página y buscando un texto**, pero solo la de `provision.local` y desde la propia máquina (`127.0.0.1`).
- **El nombre que se resuelve y la web están escritos dentro del script** (`nombre_dns`, `web`, `texto_web`): no tienen opción, para cambiarlos hay que editar el script.
- **Solo comprueba un servicio y un puerto por llamada** y solo puertos **TCP** (`ss -tln` no enseña UDP).
- **La carga es el promedio de 5 minutos**: un pico de unos segundos no se ve. Y la comparo con el número de núcleos: en una máquina de 1 núcleo, `0.70` ya es el 70 %.
- **`int()` corta, no redondea** (`34,96` → `34`): el porcentaje puede salir 1 punto por debajo de lo que sale a mano. Con umbrales redondos no importa.
- **Con el umbral por defecto (80) el disco raíz de `devops-lab` siempre da `FALLO`** (al 81 % el Día 28): el script no sabe que es «normal» en mi máquina.
- **Si `df`, `nproc` o `ss` no existen o cambian de formato**, las medidas pueden salir mal sin avisar: el script escribe `MemAvailable` y la columna de `ss` tal como salen en Ubuntu 24.04.
- **`provision.sh` prepara una sola máquina y solo sé ejecutarlo a mano.** Todo lo que no es «esta máquina, ahora» se queda fuera:

| Situación | Qué hace mi script | Qué haría falta |
|---|---|---|
| Quiero lo mismo en una máquina **sin `apt`** (por ejemplo, Fedora o Alpine) | Falla en `apt-get`, porque solo conozco Ubuntu y Debian | Que el paso de «instalar un paquete» no dependiera del gestor concreto: que la herramienta supiera instalarlo en cada sistema |
| Quiero preparar **diez** máquinas a la vez | Tengo que copiar el script y ejecutarlo **a mano en cada una**, una tras otra | Una lista de máquinas y algo que se conecte a todas y ejecute los pasos por mí |
| Alguien **cambia a mano** el archivo del sitio y lanzo el script | Lo **pisa**: `>` sustituye el archivo entero, así que se pierde el cambio sin avisar | Poder ver **qué ha cambiado** y avisar antes de sobrescribir |
| Quiero **quitar** el usuario o desactivar el sitio | No sé: el script solo **crea y asegura**; quitar algo de la lista no lo deshace | Describir **cómo debe quedar** la máquina («este usuario no existe») y no solo una lista de pasos |
| Quiero que `despliegue` **entre por SSH con clave** | No lo hago: crea el usuario, pero sin clave ni carpeta `.ssh` | Un paso más que copie la clave pública (mirando antes, para no duplicarla) |
| Quiero saber **qué hará** el script **antes** de ejecutarlo | No puedo: no tiene modo de simulación, **actúa de verdad** desde la primera línea | Tendría que existir algo que **calcule la diferencia** entre cómo está la máquina y cómo debe quedar, y la enseñe **sin tocar nada** |

- **Desde una máquina nueva lo he probado una vez** (Día 27, desde la snapshot `vacia-con-clave`: código `0` en 22 segundos). Una sola prueba, en una sola máquina.
- **La comprobación final mira el texto de mi página** (`grep -q 'Provisionado'`), pero solo desde la propia máquina: que se vea desde fuera lo compruebo a mano (ver [`proyecto-final/README.md`](../proyecto-final/README.md)).
- **Asume que entro por SSH por el puerto 22.** Si en otra máquina el SSH usa otro puerto, `ufw --force enable` con solo el 22 y el 80 abiertos **me dejaría fuera**. Y cualquier otro servicio (por ejemplo, uno en el 8080) quedaría bloqueado.
- **`ufw` repite `Default incoming policy changed to 'deny'` aunque no cambie nada**: es solo texto, pero hace que la salida no sea idéntica entre máquinas con distintas políticas previas.
