[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-Hans.md) · **Español** · [Português](README.pt.md)

<img align="right" width="108" src="Resources/Owl.png" alt="RedEyes">

# RedEyes

Mantén tu MacBook activo mientras Codex trabaja o cargas un Android por USB, incluso con la tapa cerrada.

**[Descargar para Apple Silicon](https://github.com/cnc-club/RedEyes/releases/latest/download/RedEyes-Mac-arm64.zip)** · [SHA-256](https://github.com/cnc-club/RedEyes/releases/latest/download/SHA256SUMS.txt) · [0BSD](LICENSE)

| Sesiones activas | Temporizador de carga |
| :---: | :---: |
| <img src="docs/screenshots/es-active.png" width="348" alt="Sesiones activas"> | <img src="docs/screenshots/es-phone.png" width="348" alt="Temporizador de carga"> |

Las capturas de la aplicación usan datos de ejemplo.

## Primeros pasos

1. Necesitas un MacBook con chip de Apple (M1 o posterior) y macOS 14 o posterior. Descomprime el ZIP y mueve RedEyes.app a Aplicaciones. La compilación tiene firma local y carece de notarización de Apple. macOS puede pedir confirmación. También puedes compilar el código.
2. Pulsa el búho del Dock o de la barra de menús. Pulsa **Configurar** y autoriza una vez el servicio en macOS. Espera a ver **Ya puedes cerrar la tapa**.
3. Inicia una tarea local de Codex. Se excluyen las tareas programadas, pestañas inactivas y tareas finalizadas o interrumpidas. Al terminar la última tarea, RedEyes permite el reposo si la carga no está activa.
4. Conecta el Android por USB antes de cerrar la tapa y comprueba la carga en el teléfono. Si el cable solo carga o no se reconoce el teléfono, usa el **Temporizador de carga** de 30 minutos a 4 horas. Un teléfono detectado mantiene activo el Mac hasta que lo desconectas, incluso al 100 %. El temporizador es independiente. RedEyes no controla la potencia USB ni lee la batería del teléfono.
5. Cambia el idioma desde el engranaje. El inicio automático está activado por defecto. Cerrar la ventana deja RedEyes en ejecución. Apaga el interruptor principal o sal con ⌘Q para permitir el reposo. Otras apps pueden impedirlo.

## Energía y privacidad

Mantén el Mac ventilado y fuera de la mochila mientras funciona. RedEyes permite el reposo con una temperatura crítica o al 10 % de batería o menos sin alimentación externa. Al cerrar la tapa, RedEyes apaga la pantalla integrada si sigue encendida. Si hay un monitor externo, macOS gestiona las pantallas.

RedEyes consulta estados y bloqueos de sesiones locales de Codex y descriptores USB. No lee mensajes, no realiza solicitudes de red y no requiere depuración USB. El formato interno de Codex puede cambiar. Si no hay información de estado, comprueba el funcionamiento antes de cerrar la tapa.

Solo el servicio se ejecuta como administrador. Cambia temporalmente SleepDisabled y lo restaura si se interrumpe la conexión o la app se bloquea. El servicio se conserva tras reiniciar. Para desinstalar, desactiva el inicio automático, elige **Eliminar servicio** en el engranaje, sal y mueve la app a la papelera.

## Compilación y pruebas

Instala las herramientas de línea de comandos de Apple y ejecuta estos comandos en la carpeta del proyecto.

```sh
./build.sh
./test.sh
open RedEyes.app
```

## Licencia

[Zero-Clause BSD](LICENSE) · [cnc-club/RedEyes](https://github.com/cnc-club/RedEyes)

Si distribuyes o modificas RedEyes, se agradece un enlace al proyecto original. Es totalmente opcional.
