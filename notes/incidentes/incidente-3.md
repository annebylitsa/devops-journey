# Incidente 3 · Conexión *timed out* desde otra máquina

## 1 · Resumen
La máquina `lab2` no era accesible por el puerto 80 desde fuera porque faltaba la regla `allow 80/tcp` y el cortafuegos deniega por defecto, se añadió la regla. Se resolvió en menos de 30 minutos.

## 2 · Síntoma
Se esperaba poder conectar a `lab2` por el puerto `80` · Tras unos segundos de espera el comando devolvía `timed out` · Se reproduce ejecutando `nc -zv -w 3 IP_DE_LAB2 80` desde `lab`

## 3 · Línea de tiempo

| Paso | Qué hice                                                                                         | Qué vi                                                                         | Qué concluí                                                                                          |
| ---- | ------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------- |
| 1    | Ejecuté `nc -zv -w 3 IP_DE_LAB2 80` desde `lab`                                                  | `nc: connect to IP_DE_LAB2 port 80 (tcp) timed out: Operation now in progress` | No se puede conectar a `lab2` por el puerto 80                                                       |
| 2    | Ejecuté en `lab2` el comando `ss -tln \| grep ':80 '` para comprobar si había alguien escuchando | `LISTEN 0      511          0.0.0.0:80     0.0.0.0:*`                          | Hay alguien escuchando en el puerto, el problema debe ser del cortafuegos y su regla `deny incoming` |
| 3    | En `lab2` ejecuté `sudo ufw show added`                                                          | Sólo la regla de `ufw allow 22/tcp`                                            | La regla de `ufw allow 80/tcp` no está                                                     |
| 4    | Ejecuté `sudo ufw allow 80/tcp` y luego otra vez `sudo ufw show added`                           | La regla de `ufw allow 80/tcp` estaba listada                                  | La regla se ha añadido                                                                               |
| 5    | Desde `lab` volví a lanzar `nc -zv -w 3 IP_DE_LAB2 80`                                           | `Connection to IP_DE_LAB2 80 port [tcp/http] succeeded!`                       | Se puede volver a conectar a `lab2`                                                                  |


## 4 · Causa
Al no figurar la regla de `80/tcp` entre las añadidas en `ufw`, el puerto `80` queda inaccesible para externos y el cortafuegos aplica la regla predefinida `deny incoming` no permitiendo la conexión y derivando esto en `timed out`.

## 5 · Arreglo
Ejecuté `sudo ufw allow 80/tcp` para añadir la regla, confirmé con `sudo ufw show added` se había añadido y volví a probar el comando `nc -zv -w 3 IP_DE_LAB2 80` desde `lab` para asegurarme de que ya podía conectarme nuevamente.

## 6 · Cómo evitarlo
**Detectar**: un `nc -zv -w 3 IP_DE_LAB2 80` periódico desde `lab` que avise de la regla borrada, de un cambio de política o de cualquier otra cosa. `healthcheck.sh` puede comprobar si hay alguien escuchando en ese puerto o no, pero eso no demuestra que el cortafuegos no impide la conexión, por lo que este chequeo debe hacerse desde otra máquina.
**Mitigar**: apuntar `sudo ufw allow 80/tcp` en un runbook.
**Prevenir**: limitar quien puede cambiar las normas de `ufw` y que acciones como esta queden documentadas y avisadas.