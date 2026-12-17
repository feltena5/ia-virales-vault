---
tipo_nota: concepto
tema: despliegue
---
# Cuantización post-entrenamiento
**En una frase:** La PTQ (*post-training quantization*) pasa un modelo ya entrenado a pocos bits usando solo unos cientos de muestras de calibración, sin etiquetas y sin volver a entrenar.

## Explicación
Hay dos niveles:

- **Calibración:** solo elige escalas (y, si acaso, puntos cero). El rango de cada tensor, por canal o por tensor, se reparte entre los 256 valores de INT8 o los 16 de INT4. Para INT8 suele bastar.
- **Reconstrucción:** bloque a bloque, decide qué pesos redondean hacia arriba y cuáles hacia abajo para que la **salida** del bloque se parezca a la original. Redondear al más cercano minimiza el error de cada peso por separado, pero no el de la salida, porque los errores de pesos vecinos se suman o se compensan a través de las activaciones correlacionadas. Es la idea de AdaRound (ICML 2020), que deja una ResNet a 4 bits con menos de 1 % de pérdida sin reentrenar.

Frente a la QAT (*quantization-aware training*), la PTQ no necesita el dataset de entrenamiento ni horas de GPU, pero a 3–4 bits pierde más precisión.

```mermaid
flowchart LR
A[Modelo FP32] --> B[Calibración<br/>escalas por canal]
B --> C{¿Bits bajos?}
C -- INT8 --> D[Listo]
C -- "4 bits o menos" --> E[Reconstrucción por bloques<br/>¿arriba o abajo?]
E --> D
```

Ejemplo: en ViT-S W4A4 sobre ImageNet, PD-Quant (reconstrucción) tarda 282 min y llega a 72,95 % de top-1; con FastRound, 15,5 min y 75,55 % (FP32: 81,39 %).

## Más a fondo
- **El formato no basta: importa quién ejecuta los bits.** ETRI (arXiv 2607.08029, julio de 2026) cuantizó a INT8 con BitsAndBytes el encoder SigLIP de varios VLM en Jetson (JetPack 6.2.1). Con PaliGemma2, la codificación de imagen pasó de 311,9 a 1.203,5 ms en Orin NX (×3,86 más lenta) y de 98,5 a 459,1 ms en AGX Orin (×4,66), sin perder precisión. Kosmos-2.5, que no usa SigLIP, solo empeoró ×1,15. Según los autores, el kernel INT8 de BitsAndBytes fragmenta la ejecución del ViT en lugar de sustituir el GEMM por uno más rápido. Moraleja: mide siempre la latencia en el dispositivo y con el runtime final (TensorRT, ONNX Runtime…), no solo la precisión.

## Apariciones
- [[2026-12-16#🧠 Concepto del día]]: calibración frente a reconstrucción y por qué redondear al más cercano no basta
- [[2026-12-16#⚡ Despliegue eficiente]]: FastRound acelera la reconstrucción ×13,5–21,3 con SignSGD
- [[2026-12-16#🧪 Pruébalo hoy]]: ajustar el redondeo de una capa INT4 con el signo del gradiente
- [[2026-12-17#🧐 Mito vs realidad]]: INT8 con BitsAndBytes hace el encoder SigLIP ×3,86 más lento en Jetson Orin NX
