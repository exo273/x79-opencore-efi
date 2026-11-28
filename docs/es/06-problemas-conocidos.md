# 6. Problemas conocidos

[English](../en/06-known-issues.md) · [Índice](../../README.md)

| # | Problema | Estado |
|---|---|---|
| 1 | RX 580 solo con Metal 2 (drivers de Monterey vía OCLP, CPU sin AVX2), se siente lenta | ⚠️ Funciona; rendimiento por investigar |
| 2 | "Información > Memoria" muestra ranuras inconsistentes y aviso de configuración no recomendada | 🧪 Arreglo en prueba |

## 2. Memoria en "Acerca de este Mac"

**Síntoma:** 32 GB detectados, pero dice que el Mac tiene **3 ranuras** con 4 ocupadas, y marca la ranura 3 con "Atención: los módulos no están en una configuración recomendada".

**Causa:** con `MacPro7,1`, macOS dibuja el diagrama de un Mac Pro 2019, que tiene **12 ranuras** (`DIMM 1`…`DIMM 12`). `PlatformInfo > Memory` solo declaraba 4 dispositivos con los nombres de la placa (`Node0_Dimm0..3`), y macOS no sabe ubicarlos. Es cosmético: la RAM funciona a 1600 MHz en 4 canales (Linux/EDAC: canales 1 y 3, 2 DIMM cada uno).

**Arreglo:** declarar las 12 ranuras del Mac Pro con los nombres de Apple, y poner los 4 módulos donde Apple recomienda para 4 DIMM (**3, 5, 8 y 10**); las otras 8 con `Size = 0`. Se mantienen `CustomMemory = true` y los datos reales (Samsung `M393B1K70BH1-CH9`, 8 GB, DDR3 RDIMM ECC, 1600 MHz).

```
DIMM 3  = 8192 MB    DIMM 5  = 8192 MB
DIMM 8  = 8192 MB    DIMM 10 = 8192 MB
DIMM 1, 2, 4, 6, 7, 9, 11, 12 = vacías (Size 0)
```

**Resultado del primer intento (ranuras vacías con `Size = 0`):** ahora sí muestra 12 ranuras y 4 módulos, pero aparece *"Tu Mac tiene más memoria que el límite máximo… solo se usará un módulo"*. macOS necesita que **las 12 ranuras tengan un dispositivo**: según Dortania, las vacías van con `Size = 1` y `Speed = 1` (y `PartNumber/SerialNumber = EmptyDIMM`). Segundo intento en prueba.

Alternativa: `CustomMemory = false` (macOS no muestra la pestaña Memoria).
