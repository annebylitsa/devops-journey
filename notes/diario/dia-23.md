# Diario día 23

## Qué aprendí
- Qué hace un **chequeo de salud**: mira unas pocas cosas (disco, memoria, carga, un servicio y un puerto) y dice `OK` o `FALLO`; **mide y avisa, no arregla**.
- Que Linux usa la memoria «libre» como caché y la devuelve al instante, así que lo que importa es `MemAvailable` y no `MemFree`: la memoria usada se calcula como `(MemTotal - MemAvailable) * 100 / MemTotal`.
- Que la **carga** (`/proc/loadavg`) cuenta procesos usando o esperando CPU, no «% de CPU», y que por eso se compara con el número de núcleos: `2.00` es el 50 % en una máquina de 4 núcleos y el doble de lo que cabe en una de 1.
- Que **Bash solo calcula con enteros**: `[[ 0.52 -ge 1 ]]` da un error (`invalid arithmetic operator`). El script lo evita con `awk` y `int()` para convertir `0.52` en `52` y con `$(( ))` para dividir entre los núcleos.
- Que `awk` puede tener **dos reglas** que guardan valores para usarlos en el `END`, y la diferencia entre `n`, `NR` y `n + 0`: **`n + 0` no cuenta nada; solo hace que, si `n` no existe, se escriba `0` en vez de nada.**
- `systemctl is-active --quiet` no escribe nada y sale con **0** si el servicio está activo, **3** si existe y está parado y **4** si no existe. `grep -q` tampoco escribe: solo contesta con el código.

## Práctica
- Escribí `healthcheck.sh`, con seis opciones (`-d -m -c -r -s -p`) y `-h`, que comprueba disco, memoria, carga, un servicio y un puerto, y sale con 0 (todo bien), 1 (algo falla), 2 (mal uso) o 3 (no pudo medir). Antes de ponerlo en el script probé cada medida suelta en la terminal.
- Lo probé con fallos de verdad: un disco de 64 MB montado con `mount -o loop` y lleno (98 % → `FALLO` y código 1; al borrar el relleno, 1 % y código 0), `cron` parado (`FALLO` del servicio y código 1) y nginx parado en `devops-lab2` (dos `FALLO`, el servicio y el puerto 80, y código 1; con nginx arrancado, todo `OK` y 0).
- Comprobé los códigos de error: `-d abc` → 2, `-r /no/existe` → 3, `-h` → 0. ShellCheck sobre los ocho scripts: sin avisos.
- **Hecho cuando:** cumplido. Con nginx parado salen dos `FALLO` y el código es 1; con un disco casi lleno el disco marca `FALLO` y sale con 1; con todo bien, `OK` en las cinco líneas y 0.
- Pistas: abrí pocas, en tres huecos (la carga, el puerto y el contador de problemas).

## Errores y cómo los resolví
- Me salió `invalid arithmetic operator (error token is ".52")` al intentar comparar `0.52` con un entero en Bash: no entiende decimales. Lo resolví convirtiendo la carga a centésimas con `awk` (`0.52` → `52`).
- Pensé que `systemctl is-active` devuelve 1 cuando el servicio está parado: devuelve 3 (y 4 si el servicio no existe). El 1 es el código de mi script.
- Mis pruebas con `-m 1`, `-c 0` y `-s noexiste` no demostraban nada porque mi disco ya daba `FALLO` (84 %) y el código salía 1 de todas formas. Las repetí con `-d 99` para quitar el disco de en medio.
- Los `FALLO` llevaban `>&2` y se perdían al guardar el informe en un archivo (`> informe.txt`): los quité.
- La prueba con un servidor de Python en un puerto me daba problemas y la salté: el puerto lo probé de otra forma (con nginx de verdad).

## Resumen del día
- Después de enfrentarme a dos días de estancamiento, siento que por fin estoy volviendo a avanzar comprendiendo lo que hago. El temario de este día me ha resultado menos tedioso después de pelearme con los scripts de los días anteriores. Todavía hay cosas que no terminan de hacerme click, pero todo a su tiempo.
