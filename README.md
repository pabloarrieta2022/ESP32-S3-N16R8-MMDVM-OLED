<h1 align="center">MMDVM Hotspot</h1>

<h3 align="center">
  ESP32-S3 N16R8 + MMDVM + OLED
</h3>

<p align="center">
  <img src="https://img.shields.io/badge/ESP32--S3-N16R8-red">
  <img src="https://img.shields.io/badge/Flash-16MB-blue">
  <img src="https://img.shields.io/badge/PSRAM-8MB-green">
  <img src="https://img.shields.io/badge/Display-OLED-orange">
  <img src="https://img.shields.io/badge/Mode-DMR-purple">
  <img src="https://img.shields.io/badge/Build-PlatformIO-orange">
</p>

<p align="center">
  Hotspot digital autonomo sin Raspberry Pi ni Pi-Star.
</p>

Adaptación independiente y guía DIY del proyecto [esp32_mmdvm_hotspot](https://github.com/javastraat/esp32_mmdvm_hotspot). Etapa 1 · diciembre de 2026.

El ESP32-S3 ejecuta el firmware original, gestiona el módem y la conexión WiFi; la OLED presenta información. No requiere Raspberry Pi ni Pi-Star. Esta publicación documenta la selección del perfil y el procedimiento de construcción; no es un fork ni una redistribución del firmware.

<h2 align="center">Prototipo en funcionamiento</h2>

<p align="center">
  <b>ESP32-S3 N16R8 + MMDVM + OLED</b>
</p>

<div align="center">


https://github.com/user-attachments/assets/83f85bcc-0c30-43ff-8400-c778ac754b4f


</div>

<p align="center">
  <i>Primera etapa funcional - Diciembre de 2026</i>
</p>

---


## Materiales
| Componente | Especificación |
|---|---|
| ESP32-S3 genérico | N16R8: Flash 16 MB, PSRAM OPI 8 MB |
| Módem | MMDVM_HS_Hat compatible, con antena |
| Pantalla | OLED I2C compatible con el perfil original |
| Accesorios | Cable USB de datos, cables Dupont, fuente adecuada |
| Pruebas | PC Windows y radio DMR |

## Hardware utilizado

<table>
  <tr>
    <td align="center">
      <img src="assets/esp32.jpg" width="220">
    </td>
    <td align="center">
      <img src="assets/mmdvm.jpg" width="220">
    </td>
    <td align="center">
      <img src="assets/oled.jpg" width="220">
    </td>
  </tr>
  <tr>
    <td align="center"><b>ESP32-S3 N16R8</b></td>
    <td align="center"><b>MMDVM_HS_Hat</b></td>
    <td align="center"><b>OLED I2C</b></td>
  </tr>
  <tr>
    <td align="center">16 MB Flash / 8 MB PSRAM</td>
    <td align="center">Modem digital RF</td>
    <td align="center">Display de estado</td>
  </tr>
</table>

![Arquitectura](assets/arquitectura.png)

El esquema es funcional, no una fotografía del montaje.

## Conexiones de referencia

![Conexiones](assets/conexiones.png)

| ESP32-S3 | Destino |
|---|---|
| GPIO43 TX / GPIO44 RX | MMDVM RXD / TXD |
| GPIO4 / GPIO13 | MMDVM BOOT0 / RESET, según perfil |
| GPIO17 / GPIO18 | OLED SDA / SCL |
| GND | Masa común |

Asignaciones recogidas en la guía anterior del perfil BOARD_S3_OLED (src/boards/board_s3_oled.h). Confirmar en la revisión descargada antes de cablear. No se ha confirmado el modelo físico exacto de OLED ni del módulo genérico.

Cablear sin alimentación. Verificar tensión de alimentación de cada módulo, niveles UART de 3,3 V y dirección I2C (referencia 0x3C). No conectar 5 V a GPIO. Evitar GPIO35–37 reservados para PSRAM OPI. Conectar antena antes de transmitir. Revisar RESET/BOOT0 según el módem y la configuración; no improvisar conexiones.

## Instalar herramientas

Instalar Python desde https://www.python.org/downloads/ y Git desde https://git-scm.com/ (opcional si se descarga ZIP). Abrir CMD.

```bat
python --version
python -m pip install platformio==6.2.0
python -m platformio --version
```

Entorno de la prueba: Python 3.14, PlatformIO 6.2.0, Arduino ESP32 3.3.8. Si pio no está en PATH, usar python -m platformio.

## Descargar el código original

```bat
cd /d "%USERPROFILE%\Documents"
git clone https://github.com/javastraat/esp32_mmdvm_hotspot.git
cd esp32_mmdvm_hotspot
dir platformio.ini
```

Alternativa: Code > Download ZIP en GitHub, extraer y abrir CMD en la carpeta con platformio.ini. Registrar el commit utilizado con git rev-parse HEAD cuando sea posible. La revisión exacta de la prueba histórica no está disponible.

## Seleccionar perfil OPI

```bat
findstr /n /i "s3-oled-16mb-opi" platformio.ini
type boards\mmdvm.json
python -m platformio project config
```

Comprobar Flash 16 MB y memory_type qio_opi. El perfil s3-oled-16mb-opi utiliza board=mmdvm, boards/s3_oled_16MB.csv, máximo de aplicación 6291456 y BOARD_S3_OLED. Conservar las opciones heredadas. No sustituir el perfil por uno QSPI ni de 8 MB.

## Compilación

```bat
python -m platformio run -e s3-oled-16mb-opi
```

Resultado histórico: SUCCESS, 35 min 4 s. RAM interna: 85.960 / 327.680 bytes (26,2 %). Aplicación: 2.930.379 / 6.291.456 bytes (46,6 %). El límite de aplicación no equivale a la Flash total.

```bat
dir .pio\build\s3-oled-16mb-opi\*.bin
python -m platformio device list
```

firmware.bin es la aplicación; firmware.factory.bin es la imagen combinada si la compilación la genera. No grabar firmware.bin en 0x0000.

## Grabación segura

```bat
python -m platformio run -e s3-oled-16mb-opi -t upload --upload-port COM19
python -m platformio device monitor -p COM19 -b 115200
```

COM19 es un ejemplo. Si no entra en modo de carga, mantener BOOT, pulsar y soltar RESET, soltar BOOT y reintentar. Cerrar monitor con Ctrl+C antes de grabar nuevamente.

## Direcciones de memoria: verificar antes de cambiar

El registro histórico disponible muestra boot_app0.bin en 0xE000 y firmware.bin en 0x20000. En la documentación posterior se propuso 0x1E000 para boot_app0, pero no se conserva evidencia suficiente de esa corrección. No aplicar automáticamente ese cambio. Contrastar la tabla de particiones y el comando de carga de la revisión instalada. Preferir la carga gestionada por PlatformIO y no mezclar binarios de compilaciones distintas.

## Configurar el hotspot

Reiniciar y comprobar en consola Flash 16 MB, PSRAM 8 MB, OLED y módem. Buscar el procedimiento de configuración WiFi del firmware original; utilizar el SSID e IP que indique la consola o la documentación de la revisión. Configurar el servidor DMR y los parámetros de radio.

| Parámetro | Ejemplo (ajustar a la red) |
|---|---|
| Servidor | IP o DNS de HBlink4 |
| Puerto | 62031, si corresponde |
| Identidad | DMR ID, indicativo y contraseña propios |
| Frecuencia | 434.300 MHz RX/TX, solo si autorizada |
| Modo | Simplex, Color Code 1, slot 2 según red |

## Problemas frecuentes

- PSRAM no detectada: revisar perfil OPI y definición de placa.
- OLED sin imagen: revisar alimentación, SDA/SCL, dirección y controlador.
- Módem sin respuesta: comprobar masa, UART cruzada, niveles y configuración de control.
- Sin conexión DMR: revisar WiFi, DNS, UDP, identidad, contraseña y servidor.
- Fallo de arranque: revisar tabla de particiones y log de grabación; no borrar Flash sin respaldo.

## Estado de validación

- [x] Compilación del perfil OPI y generación de binarios documentadas.
- [ ] Confirmar registro de arranque y detección física de PSRAM en esta placa genérica.
- [ ] Registrar funcionamiento OLED, módem, WiFi y servidor.
- [ ] Registrar pruebas RX/TX RF y estabilidad prolongada.

La primera etapa fue considerada satisfactoria por el usuario. Los registros conservados permiten acreditar la compilación; no se atribuyen a esta placa las pruebas de otros prototipos.


## Créditos y referencias

- Firmware original: https://github.com/javastraat/esp32_mmdvm_hotspot
- Firmware del módem: https://github.com/juribeparada/MMDVM_HS
- PlatformIO: https://platformio.org/
- Python: https://www.python.org/
- Espressif: https://www.espressif.com/

Respetar las licencias del proyecto original y sus dependencias. No se asigna una licencia al firmware ajeno. Antes de publicar modificaciones de código, revisar la licencia upstream y conservar avisos de autoría.

Fuente de resultados: registro de compilación del 13/12/2026 y guía previa del proyecto N16R8. Diagramas propios de referencia; no fotografías del prototipo.

## Scripts incluidos

Ejecutar `scripts/Compilar.bat`, `scripts/Grabar.bat` o `scripts/Monitor.bat` e indicar la carpeta del código original.
