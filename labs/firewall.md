# Cortafuegos con `ufw` y comprobación con `nmap`

**Entorno:** dos máquinas virtuales Ubuntu Server 24.04 en Proxmox, en la misma red doméstica. **`lab2`** = la máquina protegida (nginx, SSH, `ufw`). **`lab`** = la máquina desde la que escaneo (`nmap`, `nc`). Solo escaneo máquinas mías.

**Objetivo:** que desde fuera solo se alcance lo que quiero (SSH y web) y poder explicar por qué un programa puede **escuchar** y aun así **no ser alcanzable**.

## 1. Política por defecto

```
Default: deny (incoming), allow (outgoing), disabled (routed)
```

- **Entrante: denegar.** Todo lo que ninguna regla permite expresamente queda fuera. 
- **Saliente: permitir.** La VM puede hacer peticiones (`apt`, `curl`). Las respuestas vuelven porque el cortafuegos es **con estado** (ver sección 6).

## 2. Reglas que dejo

| Puerto / protocolo | Quién entra | Por qué | Comando |
|---|---|---|---|
| `22/tcp` | cualquiera de la red | SSH: administrar `lab2` | `sudo ufw allow 22/tcp` |
| `80/tcp` | cualquiera de la red | nginx: la web | `sudo ufw allow 80/tcp` |

Cada regla aparece **dos veces** en `ufw status` (una con `(v6)`): IPv4 e IPv6 son dos conjuntos de reglas.
Uso `22/tcp` y no `22` a secas porque `22` abre **TCP y UDP**.

**Lo que NO está abierto: el 8000.** Lo usé de prueba con un servidor de Python que escucha en `0.0.0.0:8000`. Sigue escuchando (`ss`) con el cortafuegos activo, pero no tiene regla: la política lo deniega y desde fuera no se alcanza.

## 3. Cómo activarlo sin quedarme fuera

Orden que seguí:

1. **Snapshot** de `lab2` en Proxmox (`antes-ufw`).
2. `sudo ufw default deny incoming` y `sudo ufw default allow outgoing` (no cambian nada mientras `ufw` esté apagado).
3. **`sudo ufw allow 22/tcp` antes de activar** (y la del 80).
4. `sudo ufw show added`: **comprobar visualmente que está la del 22**.
5. Dejar **abierta una segunda sesión SSH** y ver la **consola de Proxmox** (no pasa por la red de la VM).
6. `sudo ufw enable` y responder `y`.
7. **Abrir una conexión SSH nueva** y cargar la web: la prueba es entrar, no mirar la configuración.

**Tres redes de seguridad:** snapshot · sesión de reserva · consola de Proxmox.
**Si me quedo fuera:** `sudo ufw disable` desde la sesión de reserva; si no hay sesión, desde la consola; si no, restaurar el snapshot.

**Sesión vieja y sesión nueva no se salvan por lo mismo:** la sesión que ya estaba abierta sobrevive porque `ufw` recuerda la conexión (estado `ESTABLISHED`); las **conexiones nuevas** entran solo porque existe la regla del 22.

## 4. Cómo comprobarlo (hacen falta las dos cosas)

- **En la propia máquina (`lab2`):** `sudo ss -tlnp` dice **qué escucha** y en qué dirección.
- **Desde otra máquina (`lab`):** `nmap IP_LAB2` dice **qué se alcanza**.

Escuchar y ser alcanzable no es lo mismo: un puerto está abierto desde fuera solo si **(1)** un programa escucha, **(2)** en una dirección que no sea solo `127.0.0.1`, **y (3)** el cortafuegos lo deja pasar.

| | Sin cortafuegos | Con `ufw` activo (22 y 80) |
|---|---|---|
| `nmap IP_LAB2` | `open`: 22, 80 y 8000 · `Not shown: 997 closed tcp ports (conn-refused)` | `open`: solo 22 y 80 · `Not shown: 998 filtered tcp ports (no-response)` |
| Duración del escaneo | 0,07 s | 4,84 s |
| `nc -zv -w 3 IP_LAB2 8000` | `succeeded!` | `timed out: Operation now in progress` |
| `ping` a `lab2` | responde | responde (un `ping` que responde **no** prueba que el servicio se alcance) |

El escaneo tarda más porque `nmap` **reintenta** cada puerto que no responde.

## 5. `deny` frente a `reject` (mismo puerto, dos maneras de decir que no)

| Caso | `nc` desde `lab` | `tcpdump` en `lab2` | `nmap -p 8000` |
|---|---|---|---|
| `deny` (política por defecto) | `timed out` (espera los 3 s) | tres `[S]` de `lab`, **sin respuesta** | `filtered` |
| `reject` (`sudo ufw reject 8000/tcp`) | `Connection refused` (al instante) | un `[S]` y la respuesta `[R.]` (RST) de `lab2` | `closed` |

- **`deny` = no llega nada** → `timed out` / `filtered`.
- **`reject` = llega un «no»** → `refused` / `closed`.
- Importante: **un `closed` de `nmap` no prueba que no haya programa**: con `reject` el programa sigue escuchando y `nmap` dice `closed`. Solo `filtered` indica descarte silencioso.
- Un puerto donde **nadie escucha y no hay cortafuegos** también da `refused`: contesta el propio sistema operativo con un RST.

Quitar la regla: `sudo ufw delete reject 8000/tcp` (misma regla que se añadió).

## 6. Con estado: por qué funciona una petición hacia fuera

Con «denegar entrada», `curl -sI https://example.com` desde `lab2` **funciona** (`HTTP/2 200`): la conexión **la abre la propia VM** y el cortafuegos recuerda esa conexión, así que deja pasar los paquetes de vuelta como parte de ella. «Denegar entrada» se aplica a **conexiones nuevas que empiezan fuera**.

## 7. Diagnóstico: síntoma → qué significa → qué miro

| Síntoma | Qué significa | Qué miro |
|---|---|---|
| `timed out` y el servicio **está escuchando** | algo **descarta** los paquetes: casi seguro el cortafuegos (`deny` o política por defecto) | `sudo ufw status` en la máquina destino; luego, si hay uno, el *security group* de la plataforma |
| `Connection refused` / `nmap: closed` | llega un «no»: **nadie escucha** en ese puerto **o** hay un `reject` | `sudo ss -tlnp` (¿escucha?) y `sudo ufw status` (¿hay `reject`?) |
| `nmap: filtered` | no llega respuesta: descarte silencioso | `sudo ufw status` |
| Escucha en `127.0.0.1` | solo se alcanza desde la propia VM | `ss -tlnp`: cambiar la dirección de escucha del programa |
| Funciona el `ping` pero no el puerto | la red va bien; falla el **peldaño 6** (servicio) de la escalera | `ss` + `ufw status` |

**Regla práctica:** si un servicio de `lab2` deja de llegar, **mira `sudo ufw status` antes que nada**.

## 8. Comandos usados

`ufw default`, `ufw allow`, `ufw reject`, `ufw delete`, `ufw show added`, `ufw enable`, `ufw status [verbose|numbered]` · `nmap IP`, `nmap -p PUERTO IP` · `nc -zv -w 3 IP PUERTO` · `ss -tlnp` · `tcpdump -i ens18 -n 'tcp port 8000'` · `ping -c 2`.

## 9. Límites y lo que no hice

- Solo IPv4 en las pruebas; las reglas `(v6)` se crean solas, no las probé.
- `nmap` sin `sudo` (escaneo por `connect()`): no distingue quién dijo «no» (el programa o el cortafuegos).
- No miré la tabla de conexiones (`conntrack`): `/proc/net/nf_conntrack` no existe en mi `lab2`.
- No hice la regla «solo mi PC» para el 22 (opcional).
- Un cortafuegos de **host** no sustituye al *security group* de una plataforma en la nube: son dos capas y se pueden usar a la vez.
