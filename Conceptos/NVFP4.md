---
tipo_nota: concepto
tema: despliegue
---
# NVFP4
**En una frase:** Formato de 4 bits de NVIDIA: valores FP4 (E2M1) con una escala FP8 (E4M3) por cada bloque de 16 valores y una escala FP32 por tensor.

## Explicación
Con 4 bits solo hay un puñado de valores representables (E2M1: 1 bit de signo, 2 de exponente y 1 de mantisa; máximo 6), así que un único outlier destroza la precisión si la escala es global. NVFP4 aplica *microscaling*: cada bloque de **16** valores tiene su propia escala FP8 E4M3, y además hay una escala FP32 por tensor.

- **MXFP4**, su primo, usa escalas E8M0 (solo potencias de dos), que degradan más la precisión.
- Hardware nativo: GPU **NVIDIA Blackwell**, que exige que los dos operandos de la multiplicación estén cuantizados.

```mermaid
flowchart LR
  W[Pesos FP16] --> B[Bloques de 16]
  B --> S[Escala FP8 E4M3 por bloque]
  B --> Q[Valores FP4 E2M1]
  T[Escala FP32 por tensor] --> D
  S --> D[Descuantizar: q × s × t]
  Q --> D
```

Ejemplo: en Qwen3.5-9B a NVFP4, optimizar códigos y escalas a la vez (CHALICE) baja la perplejidad en WikiText-2 de 9,28 a 8,81 sin cambiar el formato.

## Más a fondo

## Apariciones
- [[2026-12-04#🧠 Concepto del día]]: qué es, bloques de 16 con escala E4M3 y diferencia con MXFP4
- [[2026-12-04#⚡ Despliegue eficiente]]: CHALICE optimiza códigos y escalas a la vez
