# 6. Problemas conocidos

[English](../en/06-known-issues.md) · [Índice](../../README.md)

| # | Problema | Estado |
|---|---|---|
| 1 | Sin aceleración gráfica en la RX 580 (OCLP no la habilita) | ❌ Pendiente, ver [próximos pasos](05-proximos-pasos.md) |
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

Alternativa: `CustomMemory = false` (macOS no muestra la pestaña Memoria).
