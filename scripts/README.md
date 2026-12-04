# Scripts de Bash 

**Entorno:** Máquina virtual Ubuntu Server 24.04 en Proxmox, con Bash versión 5.2.21(1)-release (x86_64-pc-linux-gnu) y ShellCheck versión 0.9.0.


**Objetivo:** Practicar Bash con scripts pequeños que comprueban cosas de la máquina y de la red (variables, comillas, `if`, bucles, funciones, opciones y códigos de salida), que fallan en voz alta cuando algo va mal, y verificar que están bien escritos con ShellCheck.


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

## Límites

- `set -e` **no avisa dentro de un `if` ni con `&&` o `||`**: lo vi con un `ls /no/existe` dentro de un `if` y con `||`; el script siguió y solo paró el `ls` que iba solo. Por eso la red de seguridad no sustituye a comprobar los casos que me importan.
- `comprobar-ping.sh` y `comprobar-lista.sh` dependen de `ping`: un cortafuegos puede bloquearlo, y «NO RESPONDE» no significa que la máquina esté caída.