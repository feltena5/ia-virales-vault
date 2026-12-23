---
tipo_nota: concepto
tema: despliegue
---
# Esparsidad semiestructurada
**En una frase:** patrón de poda N:M en el que, en cada grupo de M pesos consecutivos, como mucho N son distintos de cero; el caso típico es 2:4 (la mitad de ceros), que aceleran los Sparse Tensor Cores de NVIDIA.

## Explicación
Es un término medio entre la poda no estructurada (pesos sueltos a cero en cualquier sitio, que el hardware denso no aprovecha) y la [[Poda estructurada]] (quitar canales enteros). El hardware guarda solo los valores no nulos y unos índices de 2 bits que dicen su posición dentro del grupo, y sus Tensor Cores se saltan los ceros: el techo teórico es **×2** en la GEMM (multiplicación de matrices) con 2:4.

Ejemplo de los límites (2026): al afinar Qwen3 con 2:4, la media en razonamiento cae de **54,0 %** (denso) a **15,3 %**; con 6:8 (25 % de ceros) se queda en **51,6 %**. A cambio, el techo de 6:8 es N/(N−1) = 4/3: SlideSparse mide **×1,33** en Qwen2.5-7B (A100, INT8, carga limitada por cómputo).

## Más a fondo
- **El ×2 es de la GEMM, no del modelo.** Según SpenseGPT (Snowflake y Universidad Nacional de Seúl, jun 2026), en una B200 la GEMM dispersa apenas gana o incluso pierde frente a la densa cuando M es pequeño (pocos *tokens*, como al generar texto o con batch 1), y solo se acerca a ×2 con M grande. Con 25 % de esparsidad en FP8, SlideSparse se queda en **×1,04** en generación, porque su expansión de activaciones añade trabajo fuera de la GEMM. Moraleja para visión: la esparsidad N:M rinde en capas grandes y con lotes grandes; en inferencia de batch 1, mide antes de podar. [SlideSparse](https://arxiv.org/abs/2603.05232) · [SpenseGPT](https://arxiv.org/html/2606.10445)

## Apariciones
- [[2026-12-23#🧐 Mito vs realidad]]: 2:4 no es "×2 gratis": la calidad cae y el ×2 solo vale para la GEMM
