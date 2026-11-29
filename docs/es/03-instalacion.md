# 3. De Sonoma a Tahoe 26.7.3

[English](../en/03-install.md) · [Índice](../../README.md)

Tahoe **no se instala de cero**: se actualiza un Sonoma que ya funciona. Es la ruta de miramwh ([guía de Tahoe](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26)), adaptada a esta placa y a **26.7.3 (25G342)** en lugar de 26.7.1 (25G241).

> [!IMPORTANT]
> Antes de empezar necesitas Sonoma funcionando con la EFI de la [rama `sonoma`](https://github.com/exo273/x79-opencore-efi/tree/sonoma) (16 hilos, aceleración, SSH). No hay vuelta atrás a Sonoma sin un respaldo.

## Compatibilidad de parches en 26.7.3

Los 6 parches non-monotonic de miramwh se hicieron para 25G241. Se comprobaron contra el kernel x86_64 de los KDK de 25G241, 25G332 y 25G342 (todos Darwin 25.6.0). El kernel y el binario IOPCIFamily de 25G342 son idénticos byte a byte a los de 25G332; los de 25G241 son de otro xnu (`…700.19~2` frente a `…701.48~2`):

| Parche | 25G241 | 25G332 | 25G342 |
|---|---|---|---|
| `quantum_expire`, `check_monotonic`, `thread_unblock`, `block_reason1`, `block_reason2`, `thread_dispatch` | 1 coincidencia cada uno | 1 coincidencia cada uno (desplazados `0x300`) | 1 coincidencia cada uno (igual que 25G332) |
| IOPCIFamily Sonoma+ (`4584e4754b`) | 2 | 2 | 2 |

OpenCore busca por bytes, así que los parches sirven tal cual. Lo único fijado a 25G241 era la comprobación de `nonmonotomic.sh`.

## 1. Preparar (en Sonoma)

1. **Respaldo recomendado** del volumen `macOS` y de la EFI del USB. En esta instalación se respaldó la EFI, pero se omitió voluntariamente el respaldo completo de Sonoma: no había restauración sencilla al sistema anterior.
2. **SSH** activo y un teléfono con Termius en la misma red. Durante la instalación y el parche no hay aceleración, y el escritorio puede ir muy lento o quedar en negro.
3. **Prepara SSH antes de actualizar** (el escritorio de Tahoe sin aceleración resultó casi inusable). Los archivos del parche **se descargaron después de llegar al login de Tahoe**, por SSH; comandos y hashes en el paso 4.
4. Espacio: el instalador ocupa ~18 GB. En esta actualización había ~32,5 GB libres en el contenedor APFS; Actualización de software completó la instalación. **40 GB era un margen recomendado, no un requisito oficial.**

## 2. EFI de Tahoe

La `config.plist` de esta rama es **la que arrancó Tahoe ya parcheado**: se derivó de la EFI de Sonoma ([detalle](02-efi.md#lo-que-añade-tahoe)), sin el flag de instalación y con el SMBIOS anonimizado. La config activa del USB se copió y se verificó como `config-tahoe-FUNCIONA-polaris-26V2.plist`. Antes de actualizar se arrancó Sonoma una vez con la variante `config-tahoe-26.7.3-instalar.plist` del USB, que **sí** llevaba `-amd_no_dgpu_accel`. Ambas variantes siguen guardadas en ese USB, no en el repo.

No ejecutes el `nonmonotomic.sh` original: los 6 parches ya vienen en la config y el script los duplicaría (además, solo acepta 25G241). Si usas otra EFI, está la versión adaptada [`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh), que acepta 25G241, 25G332 y 25G342 y no duplica.

## 3. Actualizar

Se abrió **Ajustes > General > Actualización de software**, se eligió **macOS Tahoe 26.7.3 (25G342)** y se ejecutó el instalador desde la interfaz. **No** se usó `startosinstall`. El USB OPENCORE con la variante de instalación estaba conectado y se reinició hasta llegar al login de macOS.

Mantén **todos los núcleos y Hyper-Threading activos en la BIOS** durante la actualización. Se reinició hasta llegar al login. No se registró qué entrada se eligió en cada reinicio de OpenCore; no se presenta eso como un paso observado.

## 4. Primer arranque de Tahoe y parche Polaris

La [guía de miramwh](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26) separa instalar Tahoe (etapa 2) de aplicar los parches por SSH (etapa 3); en esta última menciona arrancar con un núcleo en BIOS antes de ejecutar `nonmonotonic.sh`. **No se instaló Tahoe con un núcleo.** Esta EFI ya incorporaba los seis parches non-monotonic para Darwin 25.6.0, comprobados contra el kernel de 25G342: Tahoe arrancó con **16 hilos sin cambiar la BIOS**, y el log de OpenCore registró `Success` para los seis parches. No se ejecutó `nonmonotonic.sh` después de instalar. Se conservó `-amd_no_dgpu_accel` hasta terminar el parche Polaris.

1. Al llegar al login, **no intentes trabajar desde el escritorio sin aceleración**: fue prácticamente inusable. Conéctate por SSH desde el teléfono. Desde esa sesión se descargaron los tres archivos del parche en `~/Downloads` (no se usaron las copias del USB):
   ```bash
   cd ~/Downloads
   curl -fLO https://github.com/miramwhr-create/MacHackvery/releases/download/EVERYONE/manual.amd.polaris.patch.26V2.py
   curl -fLO https://github.com/dortania/KdkSupportPkg/releases/download/25G342/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   curl -fL https://github.com/dortania/PatcherSupportPkg/releases/latest/download/Universal-Binaries.dmg -o Universal-Binaries.dmg
   shasum -a 256 manual.amd.polaris.patch.26V2.py Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   ```
   SHA-256 esperado del script: `f857807abe6b33b169a9abee4ab7d10dbc43c88838d068ada52716febff5ac26`; del KDK: `219f27c7e039b6ab3426496e0d5852d55a31d00b3d3984d855cba04377c5dba0`. **No se conservaron las salidas de `shasum` de la sesión SSH**; las sumas anteriores se verificaron en copias del USB. macOS se comprobó después del reinicio con `sw_vers` y `uname -r`: 26.7.3 (25G342, Darwin 25.6.0).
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
   Si falla, detente y conserva la salida del script y los logs antes de intentar recuperarlo; no se comprobó aquí una reversión automática.

## 5. Quitar la configuración de instalación

Tras ejecutar el parche, se arrancó CachyOS, se quitó `-amd_no_dgpu_accel` de la EFI y se volvió a arrancar Tahoe. **No se conserva aquí la salida final del script**; la carga efectiva de los kexts Polaris y Metal 2 comprueba el resultado en este arranque.

1. En `config.plist`:
   - **Boot-args:** borra `-amd_no_dgpu_accel`. **Deja `npci=0x3000` y `-amfipassbeta`.**
   - **`Kernel > Block`:** las 11 entradas `Tahoe install: exclude AMD stack…` **quedaron `Enabled = true`**. En el log de este arranque OpenCore informó `Not Found` para las 11, mientras `AMDSupport`, `AMDFramebuffer` y `AMDRadeonX4000` cargaron y hay Metal 2. **No fue necesario desactivarlas**; no cambiarlas sin una prueba separada.
2. BIOS: **mantén todos los núcleos y Hyper-Threading**.
3. Se arrancó Tahoe sin hacer Reset NVRAM; los boot-args efectivos ya no contienen el flag.
4. Comprueba:
   ```bash
   system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"   # RX 580, 8 GB, Metal 2
   sysctl -n hw.ncpu      # 16
   ```
   `kmutil showloaded` confirma `AMDRadeonX4000` 4.0.8, `AMDSupport` y `AMDFramebuffer`; el `SSDT-PM` entrega 3,21 GHz con 1 hilo y 2,76 GHz con 8.

## Si algo sale mal

| Situación | Qué hacer |
|---|---|
| No arranca después del parche | Revisa primero el log de OpenCore y la salida guardada del parche. Si el cambio fue quitar el flag, restaura temporalmente `-amd_no_dgpu_accel` desde CachyOS. No ejecutes `bless --last-sealed-snapshot` a ciegas: identifica y valida antes el snapshot que se restauraría. |
| Panic `Non-monotonic time` | Revisa en `opencore-*.txt` que se aplicaron los 6 parches `Tahoe 25.6.0 non-monotonic` (deben decir `success`) y que la versión es 25G342 |
| Quieres volver a Sonoma | En esta instalación se omitió el respaldo completo de Sonoma; la EFI respaldada no restaura macOS |

## Después de instalar

- Vuelve a apagar las actualizaciones automáticas (los comandos están en el [capítulo 3 de la rama `sonoma`](https://github.com/exo273/x79-opencore-efi/blob/sonoma/docs/es/03-instalacion.md#post-instalación-desde-el-teléfono-por-ssh)). Una actualización a otra versión deja fuera los parches fijados a 25.6.0.
- La frecuencia del CPU ya se midió en Tahoe: ~3,21 GHz con 1 hilo y ~2,76 GHz con 8 ([problema 5](06-problemas-conocidos.md#5-cpu-clavado-a-12-ghz-sin-turbo)).
