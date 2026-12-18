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
- **Llevar el microscaling al extremo: una escala por peso (ASIQ, dic 2026).** Si NVFP4 da una escala a cada bloque de 16, ASIQ da a **cada peso** una escala discreta, con una escala base compartida por matriz. Solo sale a cuenta en hardware de computación en memoria (CIM), donde la escala vive en el propio chip: la mantisa entera en una celda RRAM y la escala en un estado de umbral de un FeFET. A 4 bits, ViT-Base en ImageNet pasa de 76,11 % (INT) a 77,75 %; a 5 bits, el error L2 de cuantización baja un 24,5 % frente a INT5. Resultados simulados (45 nm, 200 MHz). [arXiv 2612.16186](https://arxiv.org/abs/2612.16186)
- **MXFP4 en producción para los expertos de un MoE (DeepSeek V4.1-Flash-1214, dic 2026).** Pese a que sus escalas E8M0 (potencias de dos) degradan más que las E4M3 de NVFP4, DeepSeek publica sus expertos enrutados en **MXFP4**, con los pesos no-expertos en MXFP8 y embeddings y cabeza de salida en BF16, según VentureBeat. Lectura práctica: los expertos son la mayor parte de la memoria de un MoE, así que es donde más rinde bajar a 4 bits; y MXFP4 es un formato estándar del OCP (Open Compute Project), no solo de NVIDIA. [VentureBeat](https://venturebeat.com/technology/deepseek-v4-1-flash-1214-arrives-as-open-weights-under-mit-license-with-autonomous-desktop-control)
- **NVFP4 también para generar datos de entrenamiento, no solo para servir (openpilot 1.0, dic 2026).** comma entrena el refuerzo de su política de conducción dentro de un *world model* de vídeo (un DiT de 3,91B). En inferencia, ese simulador está cuantizado y corre en precisión mixta `fp8_nvfp4`, muestreando cada fotograma en 30 pasos. Lectura práctica: cuando el modelo grande solo sirve para fabricar experiencia para uno pequeño, 4 bits abaratan cada *rollout* y el coste de calidad se diluye, porque al coche solo llega el alumno (Scarab, 27,9M parámetros). [Ficha del modelo](https://blog.comma.ai/1.0release-model-card/)
- **4 bits como requisito para caber en una GPU (Mistral 5 Nano, dic 2026).** Nano (95,2B parámetros en total) se distribuye en **MXFP4** y por eso se puede servir en una sola H100 o H200, según las fichas que citan Sulat y CellCog. Las cuentas: 95B pesos a 4 bits son unos 48 GB más las escalas, mientras que en BF16 serían unos 190 GB, más del doble de los 80 GB de una H100. Ojo: la H100 (Hopper) no tiene unidades FP4 nativas, así que ahí el formato ahorra memoria y ancho de banda, pero el cálculo se hace tras descuantizar; la aceleración FP4 de verdad llega con Blackwell. Ambos modelos se entrenaron en MXFP8. [Sulat](https://news.sulat.com/2026/12/18/mistral-5/)

## Apariciones
- [[2026-12-04#🧠 Concepto del día]]: qué es, bloques de 16 con escala E4M3 y diferencia con MXFP4
- [[2026-12-04#⚡ Despliegue eficiente]]: CHALICE optimiza códigos y escalas a la vez
- [[2026-12-14#⚡ Despliegue eficiente]]: ASIQ, una escala por peso en hardware de computación en memoria
- [[2026-12-14#🛠️ Herramientas]]: ONNX Runtime 1.32 admite expertos MoE en NVFP4 con offload a CPU
- [[2026-12-15#🔥 El viral del día]]: DeepSeek V4.1-Flash-1214 publica sus expertos en MXFP4, el primo de NVFP4
- [[2026-12-16#🔥 El viral del día]]: el world model de openpilot 1.0 corre en `fp8_nvfp4` para entrenar por refuerzo
- [[2026-12-18#🔥 El viral del día]]: Mistral 5 Nano se distribuye en MXFP4 para caber en una sola H100
