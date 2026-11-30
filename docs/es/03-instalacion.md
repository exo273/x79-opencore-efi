# 3. De Sonoma a Tahoe 26.7.3

[English](../en/03-install.md) · [Índice](../../README.md)

Tahoe **no se instala de cero**: actualicé un Sonoma que ya funcionaba. Es la ruta de miramwh ([guía de Tahoe](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26)), adaptada a esta placa y a **26.7.3 (25G342)** en lugar de 26.7.1 (25G241).

> [!IMPORTANT]
> Antes de empezar necesitas Sonoma funcionando con la EFI de la [rama `sonoma`](https://github.com/exo273/x79-opencore-efi/tree/sonoma) (16 hilos, aceleración, SSH). Sin un respaldo no hay vuelta atrás a Sonoma.

## Compatibilidad de parches en 26.7.3

Los 6 parches non-monotonic de miramwh se hicieron para 25G241. Los comprobé contra el kernel x86_64 de los KDK de 25G241, 25G332 y 25G342 (todos Darwin 25.6.0). El kernel y el binario IOPCIFamily de 25G342 son idénticos byte a byte a los de 25G332; los de 25G241 son de otro xnu (`…700.19~2` frente a `…701.48~2`):

| Parche | 25G241 | 25G332 | 25G342 |
|---|---|---|---|
| `quantum_expire`, `check_monotonic`, `thread_unblock`, `block_reason1`, `block_reason2`, `thread_dispatch` | 1 coincidencia cada uno | 1 coincidencia cada uno (desplazados `0x300`) | 1 coincidencia cada uno (igual que 25G332) |
| IOPCIFamily Sonoma+ (`4584e4754b`) | 2 | 2 | 2 |

OpenCore busca por bytes, así que los parches sirven tal cual. Lo único que estaba fijado a 25G241 era la comprobación de `nonmonotomic.sh`.

## 1. Preparar (en Sonoma)

1. **Respaldo recomendado** del volumen `macOS` y de la EFI del USB. En esta instalación respaldé la EFI, pero no hice respaldo completo de Sonoma: no tenía una restauración sencilla al sistema anterior.
2. **SSH** activo y un teléfono con Termius en la misma red. Durante la instalación y el parche no hay aceleración, y el escritorio puede ir muy lento o quedar en negro.
3. **Prepara SSH antes de actualizar**: el escritorio de Tahoe sin aceleración me resultó casi inusable. Los archivos del parche **los descargué después de llegar al login de Tahoe**, por SSH; comandos y hashes en el paso 4.
4. Espacio: el instalador ocupa ~18 GB. En esta actualización tenía ~32,5 GB libres en el contenedor APFS y Actualización de software completó la instalación. **40 GB era un margen recomendado, no un requisito oficial.**

## 2. EFI de Tahoe

La `config.plist` de esta rama es **la que arrancó Tahoe ya parcheado**: la derivé de la EFI de Sonoma ([detalle](02-efi.md#lo-que-añade-tahoe)), sin el flag de instalación y con el SMBIOS anonimizado. Copié la config activa del USB y la verifiqué como `config-tahoe-FUNCIONA-polaris-26V2.plist`. Antes de actualizar arranqué Sonoma una vez con la variante `config-tahoe-26.7.3-instalar.plist` del USB, que **sí** llevaba `-amd_no_dgpu_accel`. Las dos variantes siguen en ese USB, no en el repo.

No ejecutes el `nonmonotomic.sh` original: los 6 parches ya vienen en la config y el script los duplicaría (además, solo acepta 25G241). Si usas otra EFI, tienes la versión adaptada [`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh), que acepta 25G241, 25G332 y 25G342 y no duplica.

## 3. Actualizar

Abrí **Ajustes > General > Actualización de software**, elegí **macOS Tahoe 26.7.3 (25G342)** y ejecuté el instalador desde la interfaz. **No** usé `startosinstall`. El USB OPENCORE con la variante de instalación estaba conectado y reinicié hasta llegar al login de macOS.

Deja **todos los núcleos y Hyper-Threading activos en la BIOS** durante la actualización. No anoté qué entrada elegí en el menú de OpenCore en cada reinicio, así que no lo presento como un paso observado.

## 4. Primer arranque de Tahoe y parche Polaris

La [guía de miramwh](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26) separa instalar Tahoe (etapa 2) de aplicar los parches por SSH (etapa 3); en esta última menciona arrancar con un núcleo en BIOS antes de ejecutar `nonmonotonic.sh`. **No instalé Tahoe con un núcleo.** Esta EFI ya traía los seis parches non-monotonic para Darwin 25.6.0, comprobados contra el kernel de 25G342: Tahoe arrancó con **16 hilos sin cambiar la BIOS**, y el log de OpenCore registró `Success` para los seis parches. No ejecuté `nonmonotonic.sh` después de instalar. Mantuve `-amd_no_dgpu_accel` hasta terminar el parche Polaris.

1. Al llegar al login, **no intentes trabajar desde el escritorio sin aceleración**: me resultó prácticamente inusable. Conéctate por SSH desde el teléfono. En esa sesión descargué los tres archivos del parche en `~/Downloads` (no usé las copias del USB):
   ```bash
   cd ~/Downloads
   curl -fLO https://github.com/miramwhr-create/MacHackvery/releases/download/EVERYONE/manual.amd.polaris.patch.26V2.py
   curl -fLO https://github.com/dortania/KdkSupportPkg/releases/download/25G342/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   curl -fL https://github.com/dortania/PatcherSupportPkg/releases/latest/download/Universal-Binaries.dmg -o Universal-Binaries.dmg
   shasum -a 256 manual.amd.polaris.patch.26V2.py Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   ```
   SHA-256 esperado del script: `f857807abe6b33b169a9abee4ab7d10dbc43c88838d068ada52716febff5ac26`; del KDK: `219f27c7e039b6ab3426496e0d5852d55a31d00b3d3984d855cba04377c5dba0`. **No guardé las salidas de `shasum` de la sesión SSH**; las sumas anteriores las verifiqué en copias del USB. Después del reinicio comprobé macOS con `sw_vers` y `uname -r`: 26.7.3 (25G342, Darwin 25.6.0).
2. Instala el KDK:
   ```bash
   hdiutil attach ~/Downloads/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   sudo installer -pkg "/Volumes/Kernel Debug Kit/KernelDebugKit.pkg" -target /
   ls /Library/Developer/KDKs/      # KDK_26.7.3_25G342.kdk
   ```
3. Ejecuta `--check` y luego el parche Polaris desde SSH (solo macOS 26; necesita el KDK de la misma versión):
   ```bash
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py --check   # no cambia nada
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py
   ```
   Si falla, detente y guarda la salida del script y los logs antes de intentar recuperarlo; aquí no comprobé una reversión automática.

## 5. Quitar la configuración de instalación

Tras ejecutar el parche, arranqué CachyOS, quité `-amd_no_dgpu_accel` de la EFI y volví a arrancar Tahoe. **No conservo la salida final del script**; la carga efectiva de los kexts Polaris y Metal 2 comprueba el resultado en este arranque.

1. En `config.plist`:
   - **Boot-args:** borra `-amd_no_dgpu_accel`. **Deja `npci=0x3000` y `-amfipassbeta`.**
   - **`Kernel > Block`:** las 11 entradas `Tahoe install: exclude AMD stack…` **quedaron `Enabled = true`**. En el log de este arranque OpenCore informó `Not Found` para las 11, mientras `AMDSupport`, `AMDFramebuffer` y `AMDRadeonX4000` cargaron y tengo Metal 2. **No hizo falta desactivarlas**; no las cambies sin una prueba aparte.
2. BIOS: **mantén todos los núcleos y Hyper-Threading**.
3. Arranqué Tahoe sin hacer Reset NVRAM; los boot-args efectivos ya no contienen el flag.
4. Comprueba:
   ```bash
   system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"   # RX 580, 8 GB, Metal 2
   sysctl -n hw.ncpu      # 16
   ```
   `kmutil showloaded` confirma `AMDRadeonX4000` 4.0.8, `AMDSupport` y `AMDFramebuffer`; el `SSDT-PM` entrega 3,21 GHz con 1 hilo y 2,76 GHz con 8.

## Si algo sale mal

| Situación | Qué hacer |
|---|---|
| No arranca después del parche | Mira primero el log de OpenCore y la salida guardada del parche. Si el cambio fue quitar el flag, restaura temporalmente `-amd_no_dgpu_accel` (en mi caso lo hacía desde CachyOS; sin Linux, desde el USB OPENCORE). No ejecutes `bless --last-sealed-snapshot` a ciegas: identifica y valida antes el snapshot que se restauraría. |
| Panic `Non-monotonic time` | Revisa en `opencore-*.txt` que se aplicaron los 6 parches `Tahoe 25.6.0 non-monotonic` (deben decir `success`) y que la versión es 25G342 |
| Quieres volver a Sonoma | En esta instalación no hice respaldo completo de Sonoma; la EFI respaldada no restaura macOS |

## Después de instalar

- Vuelve a apagar las actualizaciones automáticas (los comandos están en el [capítulo 3 de la rama `sonoma`](https://github.com/exo273/x79-opencore-efi/blob/sonoma/docs/es/03-instalacion.md#post-instalación-desde-el-teléfono-por-ssh)). Una actualización a otra versión deja fuera los parches fijados a 25.6.0.
- En Tahoe ya medí la frecuencia del CPU: ~3,21 GHz con 1 hilo y ~2,76 GHz con 8 ([problema 5](06-problemas-conocidos.md#5-cpu-clavado-a-12-ghz-sin-turbo)).
