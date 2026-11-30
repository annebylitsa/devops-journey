# Diario día 18

## Qué aprendí
- Qué es una superficie de ataque.
- Qué son las cuentas de servicio y el mínimo privilegio.
- Qué es un cortafuegos, como funciona y por qué es importante.
- El comando `nmap` y los estados que ve.
- Las reglas del cortafuegos, que deben ir antes de `enable`.


## Práctica
- Hoy he estado practicando entre mis dos máquinas virtuales. En una activé el cortafuegos (que por cierto, viene desactivado por defecto en Ubuntu) y con la otra probaba los comandos `nmap` y `nc` cada vez que establecía o quitaba reglas en la primera.
- He tenido serios problemas para entender las diferencias entre `refused` y `timed out` en los últimos días, pero hoy por fin he podido ver un `RST` en directo al establecer una regla de `reject` en una VM antes de mandar una solicitud `SYN` desde la otra.
- Con todo lo practicado hoy, también he entendido que tengo que establecer las reglas antes de activar el cortafuegos porque puede cortar conexiones SSH y puedo quedarme fuera sin querer.


## Errores y cómo los resolví
- Sin errores destacables.

## Resumen del día
- Descubrir cómo funcionan las cosas que uso a diario en detalle es fascinante. Sabía que el cortafuegos era importante, pero no podría decir por qué hasta ahora. La práctica de hoy ha sido interesante y sencilla. 
