# 6. Problemas conocidos

[English](../en/06-known-issues.md) · [Índice](../../README.md)

| # | Problema | Estado |
|---|---|---|
| 1 | RX 580 solo con Metal 2 (drivers de Monterey vía OCLP, CPU sin AVX2) | ⚠️ Funciona; es el límite en Sonoma sin AVX2 |
| 2 | "Información > Memoria" muestra ranuras inconsistentes, avisos y "1 MHz" | 🧪 Tercer intento en prueba |
| 3 | Todo el sistema lento (escribir, abrir apps, cargar iconos) | ✅ Causa encontrada: `UpdateBrainService` |
| 4 | WindowServer ~60 % de CPU con el escritorio casi sin uso | 🔍 En diagnóstico |

## 1. RX 580 con Metal 2

En Sonoma los drivers AMD de Apple usan AVX2 y el E5-2650 v2 no lo tiene. OCLP (non-AVX2) instala los drivers de Polaris de Monterey: carga `AMDRadeonX4000` 4.0.8 con el plugin Metal `AMDMTLBronzeDriver`, 8 GB de VRAM, **Metal 2**. Es aceleración por hardware real (acelerador `AMDRadeonX4000_AMDEllesmereGraphicsAccelerator`), no dibujo por software.

Comprobado en reposo: GPU al 7–12 %, núcleo a ~1400 MHz, la memoria sube de 300 a 1000 MHz con carga, 42–44 °C. Metal 3 queda para Tahoe con el parche de miramwh.

## 2. Memoria en "Acerca de este Mac"

Es **cosmético**: la RAM funciona a 1600 MHz en 4 canales (Linux/EDAC: canales 1 y 3, 2 DIMM cada uno; `system_profiler` en macOS muestra los 4 Samsung `M393B1K70BH1-CH9` a 1600 MHz).

**Causa:** con `MacPro7,1`, macOS dibuja el diagrama de un Mac Pro 2019, que tiene **12 ranuras** (`DIMM 1`…`DIMM 12`). La config original declaraba 4 dispositivos con los nombres de la placa (`Node0_Dimm0..3`) y macOS no sabía ubicarlos: decía "3 ranuras con 4 ocupadas" y marcaba la ranura 3 como configuración no recomendada.

| Intento | Ranuras vacías | Resultado |
|---|---|---|
| 1 | 12 ranuras, vacías con `Size = 0` | 12 ranuras, pero *"más memoria que el límite máximo… solo se usará un módulo"* |
| 2 | `Size = 1`, `Speed = 1`, `EmptyDIMM` (Dortania) | Sin avisos y todas en verde, pero el encabezado dice **"1 MHz DDR3"** |
| 3 | `Size = 1`, `Speed = 1600`, `EmptyDIMM` | 🧪 En prueba: debería decir "1600 MHz DDR3" |

En el intento 2, Información toma la velocidad de la primera ranura (DIMM 1, vacía), por eso decía 1 MHz. Configuración del intento 3 (`PlatformInfo > Memory > Devices`, con `CustomMemory = true`):

```
DIMM 3, 5, 8, 10                = Samsung M393B1K70BH1-CH9, 8192 MB, 1600 MHz
DIMM 1, 2, 4, 6, 7, 9, 11, 12   = EmptyDIMM, Size 1, Speed 1600
DeviceLocator = "DIMM N", BankLocator = "Bank N"
```

El texto "12 ranuras con módulo" no se puede quitar mientras las vacías tengan `Size > 0`, y con `Size = 0` vuelve el aviso del intento 1. La única alternativa es `CustomMemory = false`, que oculta la pestaña Memoria.

> La EFI de esta rama todavía trae la configuración original de 4 módulos. Se actualizará cuando el intento 3 quede confirmado.

## 3. Lentitud general: UpdateBrainService

**Síntoma:** retraso al escribir, al abrir apps y al cargar iconos. Parece un problema de la gráfica, pero no lo es.

**Causa:** la búsqueda automática de actualizaciones seguía activa aunque se había corrido `softwareupdate --schedule off` en la post-instalación. El proceso `com.apple.MobileSoftwareUpdate.UpdateBrainService` (root) llevaba **2 h 22 min usando 266–289 % de CPU**, casi 3 de los 8 núcleos, con 3 actualizaciones pendientes. La carga del sistema estaba cerca de 9.

**Arreglo:**

```bash
sudo killall com.apple.MobileSoftwareUpdate.UpdateBrainService
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool false
```

Y desactivar todo en **Ajustes > General > Actualización de software > Actualizaciones automáticas**.

**Comprobación:** `softwareupdate --schedule` → *Automatic checking for updates is turned off*; `pgrep -fl UpdateBrainService` no devuelve nada.

| Medición | Antes | Después |
|---|---|---|
| `UpdateBrainService` | 266–289 % | no corre |
| Carga (1 min) | ~9 | 4,5 y bajando |
| WindowServer | 72 % | 60 % |
| kernel_task | 25 % | 12 % |

## 4. WindowServer alto

**Medido:** ~60 % de CPU estable (5 muestras: 59–61 %) con Safari y Hermes abiertos. En 4 h 36 min de encendido lleva 33 min de CPU, ~12 % de promedio.

**Lo que se descartó:**
- **Dibujo por software:** usa el acelerador AMD y el plugin Metal Bronze.
- **Errores de GPU o pantalla:** los registros de WindowServer solo muestran cambios de estado de ventanas y ~21 compilaciones de shaders en 30 min. `MTLCompilerService` al 0 %.
- **Disco e indexación:** PM9A1 a PCIe 3.0 x4 (8 GT/s), TRIM activo, SMART *Verified*, 51 GB libres; sin E/S en reposo y sin errores NVMe en el registro. Spotlight (`mds`) al ~3 %. `Sealed: Broken` es normal tras los root patches de OCLP.
- **Transparencia:** la RX 580 tiene potencia de sobra; no se desactiva.

**Hipótesis actual:** WindowServer compone lo que repintan otras apps. En la misma medición, una pestaña de Safari (`WebKit`) usaba ~54 %, otra ~21 % y el proceso gráfico de Hermes ~44 %; WindowServer registró ~67 000 despertares.

**Prueba pendiente:** cerrar Safari y minimizar Hermes ~20 s y medir WindowServer.
- Si baja de ~15 %: el sistema está bien; es el costo de esas apps con Metal 2.
- Si sigue en ~60 % sin nada abierto: revisar pantalla/driver. El monitor (LE22H160, HDMI, 1920×1080 a 60 Hz) usa un framebuffer de **30 bits (ARGB2101010)**; lo siguiente sería forzar 8 bits por canal desde la EFI y revisar el modo HDMI.
