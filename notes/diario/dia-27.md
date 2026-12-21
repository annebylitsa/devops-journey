# Diario día 27

## Qué aprendí
- Qué es la **infraestructura reproducible**: que una máquina se pueda rehacer igual desde cero con una orden guardada en un repo, en lugar de acordarme de los pasos.
- Que antes de cerrar la contraseña de SSH hay que **comprobar que la clave está**, y hacerlo **al principio** del script: si falta, sale con `3` y la máquina no queda a medias.
- Que con `sudo`, `$USER` es `root` y `~` es `/root`; el usuario que lanzó el script está en `$SUDO_USER`.
- Que los archivos de **systemd** van por secciones entre corchetes (`[Unit]`, `[Service]`, `[Timer]`, `[Install]`) y que `systemctl` busca las unidades **por su nombre** (`copia-web.timer`), no por la ruta del archivo.
- Que `sshd -t` comprueba toda la configuración de SSH a la vez, y `sshd -T` enseña la que vale de verdad.
- Que Git solo guarda si un archivo es ejecutable; el resto de permisos los pone la `umask` de cada máquina.
- Qué es un **diagrama de arquitectura**: cajas, el límite de la máquina y flechas con protocolo y puerto.
- Que una snapshot de Proxmox con RAM vuelve con la máquina encendida, como si despertara.

## Práctica
- Volví `devops-lab2` a su instalación limpia, autoricé mi clave siguiendo mi guía `labs/vm-setup.md` y guardé la snapshot `vacia-con-clave`.
- Amplié `provision.sh`: comprueba la clave al principio (sale con `3` si falta), deja SSH solo con clave, programa una copia de la web cada noche (`copia-web.timer` a las 3:00 → `backup.sh`) y al final comprueba el sitio y el timer. `shellcheck` sin avisos.
- Lo subí a GitHub, lo cloné en `lab2` y lo lancé dos veces: la primera, 1 `CREADO` y 8 `ASEGURADO`; la segunda, solo cambió la línea del usuario a `YA ESTABA`.
- Lo comprobé desde fuera con una tabla de 9 filas: nginx, `ufw`, SSH, el timer, la página desde `lab`, un puerto cerrado, entrar con clave, entrar con contraseña (rechazado) y una copia hecha a mano.
- Hice el diagrama en Excalidraw y el README de `proyecto-final/`.
- **Respuesta al «Hecho cuando»:** desde la snapshot vacía, `git clone` + `sudo ./devops-journey/scripts/provision.sh` salió con **0** en **22 segundos**; desde fuera, la página contesta, la contraseña de SSH está cerrada, el cortafuegos está activo y la copia se hizo; lanzado dos veces da lo mismo; el diagrama y el README están en `proyecto-final/`.

## Errores y cómo los resolví
- Escribí los archivos de systemd con llaves, como el sitio de nginx. Los cambié a secciones `[Unit]`, `[Service]`, `[Timer]` e `[Install]`.
- En la comprobación del sitio puse `> /dev/null` antes de `| grep`: `grep` no recibía nada y la comprobación habría fallado siempre. Lo quité.
- La comprobación del timer estaba al revés y usaba la ruta del archivo en lugar del nombre de la unidad. La arreglé con `!` y `copia-web.timer`.
- Puse `sshd -t` con un archivo detrás; lo dejé en `sshd -t` solo.
- `scp` a `devops-lab` dio `Could not resolve hostname`: `lab` no tiene alias en mi `.ssh/config`. Usé la entrada que sí tiene.

## Resumen del día
- Ha sido fructífero aprender lo útil que es tener un script que te deja preparado un servidor web listo para ser utilizado. Puedo ver por qué es necesario y lo mucho que ayuda poder tenerlo listo en una orden. El día de hoy ha sido interesante como poco, pero también me he dado cuenta al retocar el script `provision.sh` de que se me han olvidado algunas cosas que debería repasar (sobre todo comandos).