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

1. **Respaldo** del volumen `macOS` (Time Machine o clon a otro disco) y de la EFI del USB.
2. **SSH** activo y un teléfono con Termius en la misma red. Durante la instalación y el parche no hay aceleración, y el escritorio puede ir muy lento o quedar en negro.
3. **Descargas** (verifica los sha256):

   | Archivo | Origen | sha256 |
   |---|---|---|
   | Instalador macOS Tahoe 26.7.3 (25G342) | `softwareupdate --fetch-full-installer --full-installer-version 26.7.3` (~18 GB) | — (firmado por Apple) |
   | `Kernel_Debug_Kit_26.7.3_build_25G342.dmg` | [KdkSupportPkg 25G342](https://github.com/dortania/KdkSupportPkg/releases/tag/25G342) | `219f27c7e039b6ab3426496e0d5852d55a31d00b3d3984d855cba04377c5dba0` |
   | `manual.amd.polaris.patch.26V2.py` | [MacHackvery, release EVERYONE](https://github.com/miramwhr-create/MacHackvery/releases/tag/EVERYONE) | `f857807abe6b33b169a9abee4ab7d10dbc43c88838d068ada52716febff5ac26` |
   | `Universal-Binaries.dmg` | [PatcherSupportPkg](https://github.com/dortania/PatcherSupportPkg/releases/latest) | — |

   ```bash
   cd ~/Downloads
   curl -fLO https://github.com/miramwhr-create/MacHackvery/releases/download/EVERYONE/manual.amd.polaris.patch.26V2.py
   curl -fLO https://github.com/dortania/KdkSupportPkg/releases/download/25G342/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   curl -fL https://github.com/dortania/PatcherSupportPkg/releases/latest/download/Universal-Binaries.dmg -o Universal-Binaries.dmg
   shasum -a 256 manual.amd.polaris.patch.26V2.py Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   ```
4. Espacio: el instalador ocupa ~18 GB y la actualización necesita bastante más. Deja **al menos 40 GB libres**.

## 2. EFI de Tahoe

La `config.plist` de esta rama es la de Sonoma más lo de Tahoe ([detalle](02-efi.md#lo-que-añade-tahoe)). Todo lo nuevo está limitado a Darwin 25, así que **Sonoma arranca igual con ella**, salvo que `-amd_no_dgpu_accel` le quita la aceleración.

1. Copia la `config.plist` a la EFI del USB (con tu SMBIOS).
2. Arranca Sonoma una vez con ella. Si llega al escritorio, la EFI está bien.

No ejecutes el `nonmonotomic.sh` original: los 6 parches ya vienen en la config y el script los duplicaría (además, solo acepta 25G241). Si usas otra EFI, está la versión adaptada [`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh), que acepta 25G241, 25G332 y 25G342 y no duplica.

## 3. Actualizar

```bash
sudo "/Applications/Install macOS Tahoe.app/Contents/Resources/startosinstall" --agreetolicense --nointeraction
```

Mantén **todos los núcleos y Hyper-Threading activos en la BIOS** durante la actualización. En cada reinicio elige en OpenCore la entrada `macOS Installer` hasta que desaparezca. Con `-v` ves el progreso en pantalla.

## 4. Primer arranque de Tahoe y parche Polaris

La [guía de miramwh](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26) instala Tahoe en la etapa 2 y, **después**, pide arrancarlo con un solo núcleo en BIOS para ejecutar `nonmonotomic.sh` por SSH. Nuestra EFI **ya incorpora los seis parches para Darwin 25.6.0**, comprobados contra el kernel de 25G342. Por eso probaremos el primer arranque **con los 16 hilos**, sin ejecutar ese script. Es una adaptación aún no probada en Tahoe: si aparece un panic `Non-monotonic time`, entonces prueba temporalmente un núcleo **desde la BIOS**, nunca `cpus=1`, y revisa el log de OpenCore antes de avanzar. Conserva `-amd_no_dgpu_accel` hasta terminar el parche Polaris.

1. Arranca Tahoe y, por SSH desde el teléfono, comprueba la versión:
   ```bash
   sw_vers; uname -r          # 26.7.3 / 25G342, Darwin 25.6.0
   ```
2. Instala el KDK:
   ```bash
   hdiutil attach ~/Downloads/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   sudo installer -pkg "/Volumes/Kernel Debug Kit/KernelDebugKit.pkg" -target /
   ls /Library/Developer/KDKs/      # KDK_26.7.3_25G342.kdk
   ```
3. Parche Polaris (solo macOS 26; necesita el KDK de la misma versión, SIP relajado `03080000` y el volumen raíz sellado):
   ```bash
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py --check   # no cambia nada
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py
   ```
   Si falla, el script revierte el snapshot solo.

## 5. Quitar la configuración de instalación

Solo si el parche terminó con `RESULT: completed with no errors`:

1. En `config.plist`:
   - **Boot-args:** borra `-amd_no_dgpu_accel`. **Deja `npci=0x3000` y `-amfipassbeta`.**
   - **`Kernel > Block`:** desactiva (`Enabled = false`) las 11 entradas `Tahoe install: exclude AMD stack…`. miramwh las marca como «temporalmente sin la pila AMD, hasta el parche Metal»: el parche instala `AMDRadeonX4000`, y si siguen activas OpenCore lo excluye.
2. BIOS: **mantén todos los núcleos y Hyper-Threading**. Si usaste un solo núcleo como contingencia, restáuralos antes de reiniciar.
3. OpenCore: **Espacio → Reset NVRAM** una vez y arranca.
4. Comprueba:
   ```bash
   system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
   sysctl -n hw.ncpu      # 16
   ```

## Si algo sale mal

| Situación | Qué hacer |
|---|---|
| No arranca después del parche | Vuelve a poner `-amd_no_dgpu_accel` y activa los `Kernel > Block`; por SSH: `sudo bless --mount / --bootefi --last-sealed-snapshot && sudo reboot` |
| Panic `Non-monotonic time` | Revisa en `opencore-*.txt` que se aplicaron los 6 parches `Tahoe 25.6.0 non-monotonic` (deben decir `success`) y que la versión es 25G342 |
| Quieres volver a Sonoma | Solo restaurando el respaldo del paso 1 |

## Después de instalar

- Vuelve a apagar las actualizaciones automáticas (los comandos están en el [capítulo 3 de la rama `sonoma`](https://github.com/exo273/x79-opencore-efi/blob/sonoma/docs/es/03-instalacion.md#post-instalación-desde-el-teléfono-por-ssh)). Una actualización a otra versión deja fuera los parches fijados a 25.6.0.
- Mide la frecuencia del CPU ([problema 5](06-problemas-conocidos.md#5-cpu-clavado-a-12-ghz-sin-turbo)): el `SSDT-PM` debería seguir dando ~3,1 GHz con 1 hilo.
