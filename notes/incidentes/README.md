# Incidentes: seis averías diagnosticadas a ciegas

**Entorno:** `devops-lab2` (Ubuntu Server 24.04 en Proxmox). Cada avería la aplicó `sorteo.sh` sin decir cuál era (sin repetir). Para cada una: chequeo fijo de 10 órdenes comparado con el estado «Normal», diagnóstico y arreglo en 30 minutos como máximo (con **un solo cambio** a mano) y un informe de incidente de seis partes, sin culpar a nadie.

## Resumen de las seis

| Escenario | Síntoma | Causa | ¿Cabía en 30 min? | Pista (0–3) | ¿`healthcheck.sh` la habría visto? |
|---|---|---|---|---|---|
| [1](incidente-1.md) | Los nombres no se resuelven (`getent ahosts` no devuelve nada) | DNS cambiado a `192.0.2.1`, que no contesta | sí | 0 | No: no comprueba la resolución de nombres |
| [2](incidente-2.md) | `curl` devuelve `403 Forbidden` | La carpeta de la web pasó a `700` y nginx (`www-data`) no puede leerla | sí | 0 | No: el puerto 80 sigue escuchando |
| [3](incidente-3.md) | Desde otra máquina, `timed out` en el puerto 80 | Faltaba la regla `allow 80/tcp` en `ufw`; la política `deny incoming` descarta en silencio | sí | 0 | No: mide por dentro y por dentro funciona |
| [4](incidente-4.md) | `df -h` muestra `/dev/loop0` al 98 % en `/mnt/datos` | Disco de 64 MB con un `relleno.bin` de 50 MB | sí | ? | No: solo mide una ruta |
| [5](incidente-5.md) | `systemctl is-active nginx` devuelve `inactive` | `nginx` detenido y deshabilitado | sí | ? | Sí con `-s nginx -p 80`; no con los valores por defecto |
| [6](incidente-6.md) | `uptime` muestra la carga subiendo (1.10, 0.27, 0.09) | Dos procesos `yes` consumiendo la CPU | sí | ? | Tarde: mide el promedio de 5 minutos |

## Qué me ha enseñado esto

- **(a) La fila del chequeo que más me sirvió:** el chequeo fijo de 10 órdenes: comparar con «Normal» me llevó en cada avería a la fila que cambiaba (`getent` en la 1, `ls -ld` en la 2, `nc` desde `lab` en la 3, `df -h` en la 4, `systemctl is-active` en la 5, `uptime` en la 6).
- **(b) Qué averías no habría visto `healthcheck.sh` y qué le añadiría:** no habría visto la 1, la 2, la 3 ni la 4. Le añadiría: recorrer **todos los discos montados** (mide una sola ruta), una comprobación de **resolución de nombres**, un `curl` con el `Host` correcto y una **sonda periódica desde otra máquina** (`nc -zv`). Con la CPU, un umbral más bajo para que avise antes.
- **(c) Qué haría distinto otra vez:** ejecutar `findmnt` y `losetup -a` antes de decidir, en lugar de guiarme por los scripts de rotura que escribí yo, y contar en el informe solo lo que hice y vi.

## Nota de honestidad
Los scripts de rotura los escribí yo, así que sabía qué arreglos existían. El «a ciegas» es parcial, no sabía cuál de las seis tocaba, pero sí cuáles podían tocar.