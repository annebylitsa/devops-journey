# Scripts de Bash

**Entorno:** Máquina virtual Ubuntu Server 24.04 en Proxmox, con Bash versión 5.2.21(1)-release (x86_64-pc-linux-gnu) y ShellCheck versión 0.9.0.


**Objetivo:** Practicar Bash con scripts pequeños que comprueban cosas de la máquina y de la red (variables, comillas, `if`, bucles y códigos de salida) y verificar que están bien escritos con ShellCheck.


## Qué hay

1. **`comprobar-ping.sh`**
    **Qué hace**: comprobar si las máquinas indicadas como argumento responden a `ping`.

    **Cómo se usa**: se ejecuta junto con un argumento como mínimo, la máquina o las máquinas que queremos saber si responden a ping. 

    - Ejemplo: `./comprobar-ping.sh 127.0.0.1 example.com`

    **Códigos de salida**: `0` si todas responden, `1` si alguna máquina falló, `2` si se ejecuta el script sin argumento.

2. **`alerta-disco.sh`**
    **Qué hace**: alarma automática que avisa si el uso del disco raíz llega al umbral.

    **Cómo se usa**: se ejecuta con un argumento numérico entre 0-100 como umbral para comprobar el espacio del disco. Si no se especifica un argumento, se trabajará con 80 que es el establecido como por defecto en el script.

    - Ejemplo: `./alerta-disco.sh 90`

    **Códigos de salida**: `0` si el uso está por debajo del umbral, `1` si el uso es igual o mayor al del umbral.

3. **`renombrar.sh`**
    **Qué hace**: cambiar la extensión de los archivos de la carpeta indicada

    **Cómo se usa**: se ejecuta con tres argumentos que son la **carpeta** donde están esos archivos, la **extensión vieja** que se quiere cambiar y la **extensión nueva** que se quiere poner, las extensiones van sin el `.` delante. El script pasa por los archivos con la extensión indicada y acto seguido las cambia por la nueva
        
    - Ejemplo: `./renombrar.sh /tmp/prueba19 txt md`

    **Códigos de salida**: `0` para éxito, `2` si la carpeta indicada no existe o si el número de argumentos no es 3 (carpeta, ext. vieja, ext.nueva)

4. **`menu.sh`**
    **Qué hace**: enseña opciones, espera a que se escoja una, hace lo que toque y repite hasta que se elija Salir

    **Cómo se usa**: se ejecuta sin argumentos, una vez en funcionamiento permite elegir entre ver espacio del disco o salir. Las opciones se escogen **escribiendo el número de la opción** y pulsando **Enter**. Si se elige la primera, el menú se repite hasta que el usuario decida salir. Si se escoge cualquier otra cosa el script responderá `No te he entendido: (opción escrita por el usuario)` y volverá el menú.
    
    - Ejemplo: `./menu.sh`

    **Códigos de salida**: `0` para éxito 


## Cómo se comprueba

Para comprobar con ShellCheck todos los scripts dentro del directorio, ejecuto el siguiente comando desde `~/devops-journey`:
    `shellcheck scripts/*.sh` → sin salida y `echo "$?"` da 0.

### **Caso 1:** `./comprobar-ping.sh 127.0.0.1 nombre-que-no-existe.invalid example.com`

```
RESPONDE    127.0.0.1
NO RESPONDE nombre-que-no-existe.invalid
RESPONDE    example.com

```

El script se ejecuta e imprime qué máquinas responden o no. Con `echo "$?"` he observado que el código de salida es `1` ya que una de las máquinas no ha respondido.

**ShellCheck** no ha observado ningún error en la escritura del script

### **Caso 2:** `./alerta-disco.sh 34`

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

## Si falla

| Síntoma | Qué significa | Qué miro |
|---|---|---|
| `cannot execute: required file not found` al ejecutar el script | El intérprete de la primera línea no existe: el shebang está mal escrito (`#!bin/bash` en lugar de `#!/bin/bash`) | La **primera línea** del script, carácter a carácter |
| `command not found` en una línea que no esperaba un comando (por ejemplo `echo:` o `nombre = Ann`) | Bash tomó la primera «palabra» como un comando que no existe: un carácter de más pegado al comando, o espacios alrededor del `=` | La **primera palabra** de la línea y que las asignaciones no lleven espacios |
| `mv: target '1.md': No such file or directory` | Un nombre con espacios sin comillas se partió y `mv` recibió más argumentos de los debidos | Que **todo `$variable`** vaya entre comillas dobles; pasar ShellCheck |
| Un mensaje con un hueco vacío (`Encontrado: `) | Una variable que no existe o que se llama distinto (por ejemplo `f` en el `for` y `$archivo` dentro del bucle) | Que el nombre del `for` y el que uso dentro del bucle **coincidan** |
| `echo "$?"` da 1 o 2 | `comprobar-ping.sh`: 1 = alguna máquina no responde. `alerta-disco.sh`: 1 = uso igual o mayor que el umbral. 2 = lo he usado mal (faltan argumentos o la carpeta no existe) | El **mensaje** que imprime el script (sale por stderr) y la cabecera del script |

## Límites

- `alerta-disco.sh` **no comprueba que el umbral sea un número**: con `abc` no da error, se comporta de forma rara.
- `renombrar.sh` **sobrescribe en silencio** si ya existe un archivo con el nombre nuevo (lo vi con `notas.md`).
- `renombrar.sh` **no comprueba si `mv` falló**: puede escribir `->` aunque el cambio no se haya hecho.
- `comprobar-ping.sh` depende de `ping`: un cortafuegos puede bloquearlo, y «NO RESPONDE» no significa que la máquina esté caída.
