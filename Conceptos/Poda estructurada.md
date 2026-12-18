---
tipo_nota: concepto
tema: despliegue
---
# Poda estructurada
**En una frase:** Eliminar de una red entrenada piezas completas (canales, filtros, cabezas de atención, capas) en vez de pesos sueltos, para que el tensor resultante sea más pequeño y el hardware denso vaya más rápido de verdad.

## Explicación
- **Poda no estructurada:** pone a cero pesos individuales. La matriz conserva su tamaño y una GPU normal hace las mismas multiplicaciones, así que casi nunca acelera sin kernels dispersos especiales.
- **Poda estructurada:** quita canales o filtros enteros. Los MACs de una convolución son H × W × C_in × C_out × k²: cortar el 25 % de C_out ahorra un 25 % en esa capa **y** en la siguiente, que recibe un 25 % menos de canales de entrada.
- **Semi-estructurada (2:4):** de cada 4 pesos consecutivos, 2 son cero. Los Sparse Tensor Cores de NVIDIA (desde Ampere) la aprovechan para hasta 2× de cómputo.

**La trampa de la alineación:** los kernels calculan en bloques de canales. Según el paper de poda de YOLO de diciembre de 2026, los kernels INT8 de TensorRT trabajan con vectores de 32 canales: dejar 44 canales es, a efectos prácticos, pagar por más de los que usas. Hay que podar en múltiplos del bloque del kernel.

![[2026-12-15-poda-canales.gif]]

Ejemplo (YOLOv6-N, VOC, Jetson TX2, FP16, 512 px): podar con máscaras aprendidas baja de 3,68 a 3,24 GMACs y de 8,23 a 7,73 ms (−6,1 %), con una caída de 63,5 a 62,1 mAP. [arXiv 2612.06692](https://arxiv.org/abs/2612.06692)

```mermaid
flowchart LR
  A[Red entrenada] --> B[Medir importancia por canal]
  B --> C[Cerrar los menos importantes]
  C --> D[Alinear a múltiplos del kernel]
  D --> E[Eliminar canales y reajustar la siguiente capa]
  E --> F[Recuperar: fine-tuning o distillation]
  F --> G[Medir en el dispositivo final]
```

## Más a fondo
- **Podar no siempre gana a un modelo más pequeño.** En el mismo paper, YOLOv6-N sin podar a 384 px (5,89 ms, 61,2 mAP) supera en las dos cosas al N podado a 416 px (6,62 ms, 60,8 mAP), y "un M podado queda dominado por un S normal".
- **Las puertas dinámicas (una máscara por imagen) no compensan en tiempo real:** la red que las calcula cuesta 2,6 veces YOLOv6-N.
- **Prima dinámica: la [[Poda de tokens]].** En los transformers de visión, la alternativa a quitar canales es quitar tokens de entrada, distintos en cada imagen. No cambia los pesos ni necesita alinear canales, y el ahorro escala con la longitud de la secuencia: con el 10 % de los tokens, ASA-Prune pasa de 119,8 a 17,1 TFLOPs en LLaVA-OneVision-7B.
- **Elegir qué comprimir por el rango efectivo, y la misma trampa de los kernels (MTL, dic 2026).** En vez de quitar canales, se puede sustituir una convolución por tres matrices pequeñas aplicadas a la activación (alto, ancho y canales). Para decidir qué capas, se hace una SVD de los pesos de cada conv reshaped a O×k²C y se calcula el rango efectivo r_eff = exp(−Σ pᵢ log pᵢ), con pᵢ = σᵢ/Σσⱼ: si es bajo, la capa es redundante. En YOLOv11x sobre DOTA: 53,43 mAP@50 frente a 53,15 y −28,2 % de latencia. Pero con −85,2 % de MACs en ResNet-50 la latencia sube un 132,1 %: Conv2d tiene kernels cuDNN optimizados y las capas nuevas van por llamadas BLAS genéricas. Es la misma lección que la alineación de canales: lo que cuenta es el kernel que ejecuta, no los MACs. [arXiv 2612.27737](https://arxiv.org/abs/2612.27737)

## Apariciones
- [[2026-12-15#🧠 Concepto del día]]: qué es, diferencia con la no estructurada y la trampa de alinear canales
- [[2026-12-15#⚡ Despliegue eficiente]]: poda aprendida de YOLOv6 medida en RTX 5090, Jetson Orin Nano y TX2
- [[2026-12-15#🧐 Mito vs realidad]]: podar frente a bajar la resolución o usar un modelo más pequeño
- [[2026-12-17#🧠 Concepto del día]]: contraste con la poda de tokens, que no toca el modelo
- [[2026-12-18#⚡ Despliegue eficiente]]: capas multilineales elegidas por rango efectivo; menos MACs no siempre es menos latencia
