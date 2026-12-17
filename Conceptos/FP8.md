---
tipo_nota: concepto
tema: despliegue
---
# FP8
**En una frase:** Formato de coma flotante de 8 bits, en dos variantes principales: E4M3 (4 bits de exponente, 3 de mantisa; más precisión) y E5M2 (5 y 2; más rango), con soporte nativo en los Tensor Cores de NVIDIA desde Hopper y en GPU de AMD como MI300.

## Explicación
Frente a INT8, FP8 reparte los bits entre exponente y mantisa, así que tolera mejor valores con rangos muy distintos (activaciones con outliers), a cambio de menos resolución cerca del cero. Suele necesitar una **escala** (por tensor o por bloque) para encajar los valores en su rango. Es también el formato de las escalas por bloque de [[NVFP4]] (E4M3).

Ejemplo (vLLM, docs v0.32.0): atención del encoder de visión de Qwen3-VL-30B-A3B en GB200 con 3 imágenes por petición. En HD, FP8 va **más lento** (×0,87: 31,77 → 36,39 ms); en 4K, más rápido (×1,18: 543,44 → 460,31 ms). Cuantizar Q/K/V al vuelo cuesta 3 lanzamientos de kernel más quitar el padding, y en secuencias cortas ese peaje se come la ganancia. La precisión en ChartQA no cambia (0,780 → 0,780 con escalas estáticas).

## Más a fondo
- **El mismo encoder puede ir más rápido o más lento según el runtime.** Con TensorRT, un encoder CLIP en FP8 va ×1,39 más rápido en una RTX 6000 Ada (blog de NVIDIA). En cambio, un encoder SigLIP en INT8 con BitsAndBytes va ×3,86 más lento en Jetson Orin NX (arXiv 2607.08029). Lo que manda es que exista un kernel fusionado para ese formato en ese hardware.

## Apariciones
- [[2026-12-14#🧐 Mito vs realidad]]: FP8 en la atención del ViT solo acelera a partir de QHD
- [[2026-12-14#🧠 Concepto del día]]: cuantizar la KV cache a FP8 para ahorrar memoria
- [[2026-12-17#🧐 Mito vs realidad]]: CLIP en FP8 con TensorRT, ×1,39, frente a SigLIP en INT8 con BitsAndBytes, ×3,86 más lento
