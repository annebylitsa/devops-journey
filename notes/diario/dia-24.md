# Diario día 24

## Qué aprendí
- Qué es **aprovisionar**: dejar una máquina lista (usuario, paquetes, web, cortafuegos) con **un script** en vez de a mano.
- Qué es un paso **idempotente**: ejecutarlo una vez o diez deja la máquina igual. Los comandos se reparten en tres familias: **A** (ya se pueden repetir: `mkdir -p`, `ln -sfn`, `>`, `rm -f`, `apt-get install -y`, `ufw allow`), **B** (fallan o duplican: `mkdir`, `ln -s`, `>>`, `useradd`, que sale con `9`) y **C** (hay que mirar antes: `if id "$usuario"` antes de `useradd`, o `grep -qF` antes de `tee -a`).
- Que `apt-get` va en scripts y `apt` a mano: `apt` no garantiza la misma salida entre versiones. `-m` en `useradd` crea la carpeta personal, y `-y` en `apt-get` evita la pregunta.
- Que `ufw --force enable` evita la pregunta `y/n` que un script no puede contestar, y que hay que abrir el **22 antes** de activar el cortafuegos y **abrir una sesión nueva antes de cerrar la vieja**.
- Que `nginx -t` comprueba el archivo del sitio y `reload` lo aplica sin cortar. Con `set -e`, si `nginx -t` falla el script se para antes del `reload` y nginx sigue con la configuración anterior (pero el archivo roto queda en disco).
- Que un **`200` no prueba que sea mi página**: si nginx no reconoce el nombre del sitio, contesta con su sitio por defecto.
- Que en una tubería `a | b` el `$?` es el de la **última** orden: con `curl ... | head -n 1`, un `0` no dice nada de `curl`.
- Qué es un enlace simbólico (un archivo que apunta a otro) y para qué sirve en nginx: encender un sitio es crear el enlace en `sites-enabled` y apagarlo es borrarlo, sin perder el archivo de `sites-available`.

## Práctica
- Escribí `provision.sh` por partes: comprobación de root, usuario, paquetes, carpeta y página, sitio de nginx, cortafuegos y una comprobación final con `curl`. Sale con `0` (todo bien), `1` (el sitio no contesta al final) o `2` (no soy root). Antes de escribirlo probé cada idea suelta (`mkdir`, `>>`, `ln -s`, `useradd` dos veces) en una carpeta de prueba.
- Lo ejecuté dos veces seguidas **desde un estado limpio** (con el usuario, el sitio, la carpeta y las reglas de `ufw` borrados): **código `0` las dos veces**. El `diff` entre las dos salidas solo cambia dos cosas: la línea del usuario (`CREADO` la primera y `YA ESTABA` la segunda) y las reglas de `ufw` (`Rules updated` la primera y `Skipping adding existing rule` la segunda).
- Comprobé el resultado: `curl` con `Host: provision.local` devuelve mi página (`<h1>Provisionado con provision.sh</h1>`) y `sudo ufw status` muestra el 22 y el 80.
- También probé que sin `sudo` sale con `2`, y que el script **repara** una máquina rota (nginx parado y sin la página): al ejecutarlo, vuelve a arrancar nginx y a crear la página.
- **Hecho cuando:** cumplido en todo menos en la prueba con una máquina nueva de verdad: `devops-lab2` ya tenía `nginx` y `curl`. La haré el Día 27.

## Errores y cómo los resolví
- Una errata en el nombre de la carpeta (`procision` en vez de `provision`) dentro del script. Lo vi al hacer `ls -ld /var/www/provision` y no existir. La corregí en la variable.
- Me faltaba un `;` en el archivo del sitio de nginx. `nginx -t` falló, `set -e` paró el script antes del `reload` y `curl` seguía dando `200`, pero con la página de otro sitio (`Hello, World!`), porque nginx contestó con su sitio por defecto. Añadí el `;` y volví a ejecutar.
- Escribí `ufw allow tcp/22` y me dio `ERROR: Bad port`: el puerto va primero (`22/tcp`).
- Predije un `500` con nginx parado, y `curl` no escribió nada: con el servidor parado nadie escucha y no puede mandar un 500. Además, el `echo "$?"` de después daba `0` porque era el de `head`, no el de `curl`.

## Resumen del día
- El día de hoy ha sido sorprendentemente mucho más ligero que todos los anteriores. No tengo mucho que decir al respecto, he repasado conceptos que toqué hace un tiempo y los he vuelto a poner en práctica dentro de un script, lo cuál ha sido muy interesante. 
