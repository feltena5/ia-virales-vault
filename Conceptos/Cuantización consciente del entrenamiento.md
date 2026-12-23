---
tipo_nota: concepto
tema: despliegue
---
# Cuantización consciente del entrenamiento
**En una frase:** la QAT (*quantization-aware training*) entrena o afina la red simulando el redondeo a pocos bits en la pasada hacia delante, para que los pesos aprendan a convivir con ese error.

## Explicación
Se insertan nodos de "cuantización falsa" (*fake quant*) en pesos y activaciones: cuantizan y descuantizan dentro de FP32, de modo que la red ve el error de redondeo, pero todo sigue siendo diferenciable. Como la derivada del redondeo es cero casi en todas partes, se usa el STE (*straight-through estimator*): en la pasada hacia atrás, el redondeo se trata como la identidad.

Frente a la [[Cuantización post-entrenamiento]] (PTQ), que solo calibra escalas o ajusta el redondeo con unos cientos de muestras, la QAT necesita el dataset (con etiquetas) y horas de entrenamiento, pero aguanta mucho mejor por debajo de 8 bits.

```mermaid
flowchart LR
  W[Pesos FP32] --> FQ1[Fake quant<br/>redondeo simulado]
  FQ1 --> C[Conv / Linear]
  C --> FQ2[Fake quant<br/>activaciones]
  FQ2 --> L[Pérdida]
  L -. "gradiente (STE: redondeo = identidad)" .-> W
```

Ejemplo (HAMP, Texas Instruments, dic 2026): MobileNet-V1 en Visual Wake Words, top-1: FP32 **83,96 %**, PTQ **77,02 %**, QAT a 8 bits **80,86 %**, QAT a 4 bits **80,04 %**, QAT a 2 bits **69,24 %**.

## Más a fondo
- **La QAT uniforme también falla.** En la regresión de carga de una lavadora (HAMP), la QAT de 8 bits uniforme da un R² de **−172** (FP32: 0,99) y la de 4 bits ni siquiera se exporta a ONNX por desbordamiento de escala. El motivo: dos capas (una BatchNorm y una conv) tienen autovalores de la Hessiana ~10³ veces mayores que el resto. Dejarlas en 32 bits devuelve el R² a 0,99. La QAT no arregla una capa que no tolera ningún redondeo: hay que combinarla con [[Precisión mixta]]. [arXiv 2612.35715](https://arxiv.org/abs/2612.35715)

## Apariciones
- [[2026-12-23#🧠 Concepto del día]]: *fake quant*, STE y comparación con PTQ en MobileNet-V1
- [[2026-12-23#📄 Paper]]: HAMP combina la QAT con bits por capa elegidos según la Hessiana
