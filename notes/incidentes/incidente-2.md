# Incidente 2 · Cambio en los permisos de /var/www/provision

## 1 · Resumen
La carpeta `/var/www/provision` pasó de `755` a `700` y la web devolvía `403`; se restauró `755`. Se resolvió en menos de 30 minutos.

## 2 · Síntoma
Se esperaba poder acceder a la web · No se podía acceder a la web y devolvía `HTTP/1.1 403 Forbidden` · Se reproduce ejecutando `curl -sI -H 'Host: provision.local' http://127.0.0.1/ | head -n 1` desde `lab2`

## 3 · Línea de tiempo

| Paso | Qué hice                                                                                                                           | Qué vi                                                                           | Qué concluí                                 |
| ---- | ---------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- | ------------------------------------------- |
| 1    | Ejecuté `ls -ld /var/www/provision`                                                                                                | Los permisos han cambiado a `drwx------` (en Normal es `drwxr-xr-x`)                        | Se han cambiado los permisos de esa carpeta |
| 2    | Ejecuté `curl -sI -H 'Host: provision.local' http://127.0.0.1 \| head -n 1`                                                        | Mensaje con código `403 Forbidden`                                               | El servidor se niega a servir la web |
| 3    | Ejecuté `sudo chmod 755 /var/www/provision`                                                                                        | Nada, pero con `echo $?` confirmé que el comando se ejecutó con éxito            | El cambio se ejecutó bien                   |
| 4    | Para confirmar, volví a ejecutar `ls -ld /var/www/provision` y `curl -sI -H 'Host: provision.local' http://127.0.0.1 \| head -n 1` | Los permisos cambiaron de nuevo a `drwxr-xr-x` y curl devolvía `HTTP/1.1 200 OK` | El arreglo se efectuó con éxito             |

## 4 · Causa
Los permisos de la carpeta `/var/www/provision` eran `700` como se pudo determinar con el comando `ls -ld /var/www/provision`, lo cuál indicaba un cambio ya que debía ser `755`. Con `700` sólo el dueño (root) puede entrar en la carpeta, y nginx corre con otro usuario así que no puede leer la web y devuelve `403 Forbidden`.

## 5 · Arreglo
Ejecuté `sudo chmod 755 /var/www/provision` para revertir el cambio, la máquina no devolvió nada así que confirmé con `echo $?` que se ejecutó bien. Hecho esto volví a ejecutar `ls -ld /var/www/provision` para confirmar que los permisos volvían a ser 755 `drwxr-xr-x` y `curl -sI -H 'Host: provision.local' http://127.0.0.1 | head -n 1` para asegurarme de que devolvía `HTTP/1.1 200 OK`.

## 6 · Cómo evitarlo
**Detectar**: un chequeo que haga `curl` a ese Host y avise si el código no es 200. `healthcheck.sh` no podría verlo ya que sólo mira que el puerto 80 escuche y ese puerto sigue abierto con la carpeta en `700`, cabría añadir ese chequeo y si se recibe el aviso sabremos que hay que revisar con `ls -ld`.
**Mitigar**: apuntar `sudo chmod 755 /var/www/provision` en un runbook.
**Prevenir**: que `provision.sh` fije los permisos a `755` cada vez que se ejecute.
