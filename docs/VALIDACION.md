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