# 6. Problemas conocidos

[English](../en/06-known-issues.md) · [Índice](../../README.md)

> Dejo los problemas de Sonoma abajo como referencia. **Tahoe 26.7.3 (25G342) ya está instalado**: arrancó con 16 hilos y Metal 2 tras el parche Polaris de miramwh. El login sin aceleración me resultó prácticamente inusable; trabajé por SSH. No desactivé las 11 entradas `Kernel > Block` de AMD: OpenCore informó `Not Found` y los drivers Polaris cargaron igual. WindowServer funciona bien; no lo vuelvo a medir.

| # | Problema | Estado |
|---|---|---|
| 1 | RX 580 solo con Metal 2 (drivers de Monterey vía OCLP, CPU sin AVX2) | ⚠️ Funciona; es el límite en Sonoma sin AVX2 |
| 2 | "Información > Memoria" muestra ranuras inconsistentes, avisos y "1 MHz" | ✅ Resuelto (intento 3, incluido en la EFI) |
| 3 | Todo el sistema lento (escribir, abrir apps, cargar iconos) | ✅ Dos causas: `UpdateBrainService` ([3](#3-lentitud-general-updatebrainservice)) y CPU clavado a 1,2 GHz ([5](#5-cpu-clavado-a-12-ghz-sin-turbo)) |
| 4 | WindowServer ~60 % de CPU medido antes de corregir el turbo | ✅ Funciona bien; no repito la medición |
| 5 | CPU clavado a ~1,2 GHz incluso con carga (sin turbo) | ✅ Resuelto: `SSDT-PM` propio para el E5-2650 v2 |
| 6 | Discos en SATA II con timeouts; AppleRAID/ZFS fallan (Tahoe) | ✅ Resuelto: `CtlnaAHCIPort` para `1d02` + ALPM desactivado en BIOS ([6](#6-discos-sata-ii-timeouts-y-raid-imposible)) |

## 1. RX 580 con Metal 2

En Sonoma los drivers AMD de Apple usan AVX2 y el E5-2650 v2 no lo tiene. OCLP (non-AVX2) instala los drivers de Polaris de Monterey: carga `AMDRadeonX4000` 4.0.8 con el plugin Metal `AMDMTLBronzeDriver`, 8 GB de VRAM, **Metal 2**. Es aceleración por hardware real (acelerador `AMDRadeonX4000_AMDEllesmereGraphicsAccelerator`), no dibujo por software.

En reposo medí esto en **Sonoma**: GPU al 7–12 %, núcleo a ~1400 MHz, memoria de 300 a 1000 MHz con carga, 42–44 °C. En **Tahoe 26.7.3**, tras el parche Polaris `26V2`, `system_profiler` confirma RX 580 8 GB y **Metal 2**, no Metal 3. Los kexts `AMDRadeonX4000` 4.0.8, `AMDSupport` y `AMDFramebuffer` cargan y el escritorio ya se puede usar.

## 2. Memoria en "Acerca de este Mac"

Es **cosmético**: la RAM funciona a 1600 MHz en 4 canales (Linux/EDAC: canales 1 y 3, 2 DIMM cada uno; `system_profiler` en macOS muestra los 4 Samsung `M393B1K70BH1-CH9` a 1600 MHz).

**Causa:** con `MacPro7,1`, macOS dibuja el diagrama de un Mac Pro 2019, que tiene **12 ranuras** (`DIMM 1`…`DIMM 12`). La config original declaraba 4 dispositivos con los nombres de la placa (`Node0_Dimm0..3`) y macOS no sabía ubicarlos: decía "3 ranuras con 4 ocupadas" y marcaba la ranura 3 como configuración no recomendada.

| Intento | Ranuras vacías | Resultado |
|---|---|---|
| 1 | 12 ranuras, vacías con `Size = 0` | 12 ranuras, pero *"más memoria que el límite máximo… solo se usará un módulo"* |
| 2 | `Size = 1`, `Speed = 1`, `EmptyDIMM` (Dortania) | Sin avisos y todas en verde, pero el encabezado dice **"1 MHz DDR3"** |
| 3 | `Size = 1`, `Speed = 1600`, `EmptyDIMM` | ✅ Dice "1600 MHz DDR3", sin avisos |

En el intento 2, Información toma la velocidad de la primera ranura (DIMM 1, vacía), por eso decía 1 MHz. Configuración del intento 3 (`PlatformInfo > Memory > Devices`, con `CustomMemory = true`):

```
DIMM 3, 5, 8, 10                = Samsung M393B1K70BH1-CH9, 8192 MB, 1600 MHz
DIMM 1, 2, 4, 6, 7, 9, 11, 12   = EmptyDIMM, Size 1, Speed 1600
DeviceLocator = "DIMM N", BankLocator = "Bank N"
```

El texto "12 ranuras con módulo" no se puede quitar mientras las vacías tengan `Size > 0`, y con `Size = 0` vuelve el aviso del intento 1. La única alternativa es `CustomMemory = false`, que oculta la pestaña Memoria.

> La EFI de esta rama ya trae la configuración del intento 3.

## 3. Lentitud general: UpdateBrainService

**Síntoma:** retraso al escribir, al abrir apps y al cargar iconos. Parecía un problema de la gráfica y no lo era.

> Esta fue la primera de dos causas. Con `UpdateBrainService` apagado la lentitud bajó, pero no desapareció: la otra causa era el CPU a 1,2 GHz ([problema 5](#5-cpu-clavado-a-12-ghz-sin-turbo)).

**Causa:** la búsqueda automática de actualizaciones seguía activa aunque había corrido `softwareupdate --schedule off` en la post-instalación. El proceso `com.apple.MobileSoftwareUpdate.UpdateBrainService` (root) llevaba **2 h 22 min usando 266–289 % de CPU**, casi 3 de los 8 núcleos, con 3 actualizaciones pendientes. La carga del sistema estaba cerca de 9.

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

**Lo que medí:** ~60 % de CPU estable (5 muestras: 59–61 %) con Safari y Hermes abiertos. En 4 h 36 min de encendido llevaba 33 min de CPU, ~12 % de promedio.

**Lo que descarté:**
- **Dibujo por software:** usa el acelerador AMD y el plugin Metal Bronze.
- **Errores de GPU o pantalla:** los registros de WindowServer solo muestran cambios de estado de ventanas y ~21 compilaciones de shaders en 30 min. `MTLCompilerService` al 0 %.
- **Disco e indexación:** PM9A1 a PCIe 3.0 x4 (8 GT/s), TRIM activo, SMART *Verified*, 51 GB libres; sin E/S en reposo y sin errores NVMe en el registro. Spotlight (`mds`) al ~3 %. `Sealed: Broken` es normal tras los root patches de OCLP.
- **Transparencia:** la RX 580 tiene potencia de sobra; no la desactivo.

**Hipótesis:** WindowServer compone lo que repintan otras apps. En la misma medición, una pestaña de Safari (`WebKit`) usaba ~54 %, otra ~21 % y el proceso gráfico de Hermes ~44 %; WindowServer registró ~67 000 despertares.

**Estado actual:** WindowServer funciona bien con la CPU a velocidad normal; no repito la medición ni toco la transparencia o el framebuffer de 30 bits por cifras antiguas tomadas con el CPU a 1,2 GHz ([problema 5](#5-cpu-clavado-a-12-ghz-sin-turbo)).

## 5. CPU clavado a 1,2 GHz (sin turbo)

**Síntoma:** el mismo del problema 3 (retraso al escribir, abrir apps y cargar iconos), que seguía después de apagar `UpdateBrainService`. **No era la GPU: era el CPU**, que funcionaba a menos de la mitad de su frecuencia base.

**Cómo lo medí (sin sudo):** un programa en C con un bucle de `add` dependientes (1 por ciclo) dividido por el reloj de pared. El TSC no sirve para esto porque siempre marca la frecuencia nominal; comprobé que da 2,600 GHz contra el reloj del sistema, así que la medición es fiable.

| Hilos con carga | Original (con `esc-SSDT-PLUG`) | Sin `esc-SSDT-PLUG` | Con `SSDT-PM-2650v2` |
|---|---|---|---|
| 1 | 1,08–1,17 GHz | 1,14–1,20 GHz | **3,11 GHz** |
| 2–4 | — | — | **2,95 GHz** |
| 8 | 1,10 GHz | 1,09 GHz | **2,91 GHz** |
| 16 | 0,91 GHz | 0,91 GHz | **2,48 GHz** |

Con 16 hilos la cifra es por hilo: cada núcleo reparte su capacidad entre 2 hilos (Hyper-Threading), así que el núcleo va más rápido de lo que indica. El turbo de 3,4 GHz es solo con un núcleo y el resto en reposo.

**Causa:** el Ivy Bridge-EP no usa XCPM (`machdep.xcpm.mode: 0`). Su gestor de energía es `AppleIntelCPUPowerManagement` (lo reinstala OCLP), que espera las tablas en el formato de Apple. La tabla `CpuPm` del firmware sí declara las frecuencias (`_PSS` de 1200 a 2600 MHz más una entrada de turbo a 2601 MHz, multiplicador 34), pero junta todo el turbo en una sola entrada y no usa los nombres de Apple. Resultado: macOS dejaba el CPU en el P-state más bajo. En el registro del kernel aparece `X86PlatformPlugin::publishACPIStates - Failed to get max non-turbo PState. Set max non-turbo PState to default value 1`.

**Lo que no me bastó:**
- **Quitar `esc-SSDT-PLUG.aml`** (`plugin-type = 1`, de la EFI de esctech): el CPU siguió a 1,2 GHz. Con `MacPro7,1` el `X86PlatformPlugin` carga igual.
- **La BIOS:** `Turbo Mode` ya estaba activado, los límites de potencia en automático y `Energy Performance` en *Performance*. `pmset -g therm` no mostraba ningún límite (`CPU_Speed_Limit = 100`).

**Arreglo:** un `SSDT-PM` generado con [ssdtPRGen.sh](https://github.com/Piker-Alpha/ssdtPRGen.sh) 21.5 para el E5-2650 v2 exacto.

```bash
git clone --depth 1 https://github.com/Piker-Alpha/ssdtPRGen.sh
cd ssdtPRGen.sh && chmod +x ssdtPRGen.sh
TERM=xterm ./ssdtPRGen.sh -p 'E5-2650 v2' -b Mac-F60DEB81FF30ACF6 -c 0   # escribe ~/Library/ssdtPRGen/ssdt.dsl
# editar ssdt.dsl: "plugin-type", One  ->  "plugin-type", Zero
unzip Tools/iasl.zip -d Tools/iasl
Tools/iasl/iasl -p SSDT-PM-2650v2.aml ~/Library/ssdtPRGen/ssdt.dsl
```

- **`-b Mac-F60DEB81FF30ACF6`** (MacPro6,1): ssdtPRGen rechaza el board-id del MacPro7,1 para un Ivy Bridge. El board-id solo se usa en esa comprobación; el SMBIOS sigue siendo `MacPro7,1`.
- **`plugin-type` a `Zero`:** el valor 1 activa el gestor de CPU moderno (XCPM/`X86PlatformPlugin`), que no corresponde a Ivy Bridge.
- **Qué declara:** `APSS` con 23 frecuencias de 1200 a 3400 MHz (8 de turbo, 2700–3400), `APLF`/`APSN` y `ACST` con C1, C3 y C6, en `\_SB.SCK0.C000` a `C00F`.
- **Convive con la `CpuPm` del firmware:** usa los nombres de Apple (`APSS`, `ACST`), no `_PSS` ni `_CST`, así que no hace falta borrar ninguna tabla.
- El fuente está en [`EFI/OC/ACPI/src/SSDT-PM-E5-2650v2.dsl`](../../EFI/OC/ACPI/src/SSDT-PM-E5-2650v2.dsl). Dejé `esc-SSDT-PLUG.aml` fuera de la EFI.

> **Con otro CPU hay que regenerarlo.** No sirve el `SSDT-PM.aml` de esctech: está hecho para un E5-1650 v2 (lo dice su cabecera, `target processor: E5-1650 v2`).

## 6. Discos SATA II: timeouts y RAID imposible

**Síntoma.** El HDD en el puerto SATA III (`CHN1`) funcionaba bien, pero los tres de los puertos SATA II fallaban al crear un AppleRAID u OpenZFS. `diskutil eraseDisk` terminaba con `-69825: Wiping volume data to prevent future accidental probing failed`. Desde CachyOS los discos estaban sanos, y SMART decía *Verified*.

**Qué vi en el registro del kernel.** `IOAHCIBlockStorage` repetía `CommandTimeout`, `NormalCompletion … 0xe0030004`, `SetUltraDMAMode::2565: exiting with failure: 0xE0030004`, COMRESET y `RequestCallback … 0xE00002CA` en `PRT2`–`PRT4`. El timeout con `LBA = 0x0`, `Block Count = 0x0` y `fis[0]=0xAAEF8027` es un ATA **SET FEATURES** (activar lectura anticipada), no una escritura en el sector 0; por eso descarté la idea de que macOS no pudiera escribir los primeros o últimos sectores.

**Causa.** Tahoe no tiene una personalidad AHCI para el X79/C602 (`pci8086,1d02`) y usa la genérica `AppleAHCI`. Además, la BIOS tenía activado **Aggressive Link Power Management** en SATA.

| Prueba (una cosa por arranque, desde el USB) | Resultado |
|---|---|
| `CtlnaAHCIPort` original de Dortania | Arranca, pero no se asocia: sigue `AppleAHCIPort` |
| Personalidad propia `CtlnaAHCI` | **No arranca** |
| Copia de `Intel7SeriesAHCI` con `IONameMatch = pci8086,1d02` | Arranca; `CtlnaIntelPchSeriesAHCI` toma `CHN1` y `PRT2`–`PRT4`, pero siguen los timeouts |
| Lo anterior + **ALPM desactivado en BIOS** | `AHCI Port ALPM = False` en los 4 puertos, 0 errores AHCI al arrancar y `eraseDisk` del WD10PURZ en `PRT2` termina rápido y sin errores |

**Arreglo.**
1. BIOS: SATA en AHCI y **Aggressive Link Power Management = Disabled**.
2. EFI: `CtlnaAHCIPort.kext` 341.0.2 de la [guía de Dortania](https://dortania.github.io/OpenCore-Install-Guide/extras/big-sur/#known-issues) con **una sola** personalidad añadida, `X79C602AHCI`. Las demás quedan intactas:

```xml
<key>X79C602AHCI</key>
<dict>
  <key>CFBundleIdentifier</key><string>com.apple.driver.CtlnaAHCIPort</string>
  <key>IOClass</key><string>CtlnaIntelPchSeriesAHCI</string>
  <key>IONameMatch</key><array><string>pci8086,1d02</string></array>
  <key>IOProbeScore</key><integer>2000</integer>
  <key>IOProviderClass</key><string>IOPCIDevice</string>
</dict>
```

En `Kernel > Add` va con `MinKernel = 25.0.0` y `MaxKernel = 25.99.99`, así que **Sonoma no lo carga**. Después de probarlo desde el USB lo copié a la ESP del PM9A1 y Tahoe arrancó sin USB. Para comprobarlo:

```bash
kextstat | grep -E 'CtlnaAHCIPort|AppleAHCIPort'   # deben salir los dos
ioreg -p IOService -w0 -c CtlnaIntelPchSeriesAHCIPort | grep CtlnaIntelPchSeriesAHCIPort
```

**El RAID.** Con el arreglo armé un RAID 10 de OpenZFS 2.4.1 (`Aphelion`), pero el WD10JPVX de `PRT4` quedó `REMOVED` y el pool en `DEGRADED`, con errores `RequestCallback` en ese puerto. Ese enlace negociaba a 3 Gbit/s como los demás, así que forzar todo a SATA II en BIOS no explicaba el fallo. Destruí el pool (estaba vacío) y lo rehíce como **RAIDZ1** con el Toshiba MQ01ABD100 y los dos WD10PURZ, sin el WD10JPVX: `ONLINE`, 0 errores de lectura, escritura y checksum, ~1,75 TB disponibles, `ashift=12`, `lz4`.

> Pendiente: una prueba de escritura y lectura larga en el RAIDZ1, un `zpool scrub`, comprobarlo tras reiniciar y averiguar si el problema de `PRT4` es el disco, el cable o el puerto.
