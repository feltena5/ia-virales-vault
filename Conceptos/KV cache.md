---
tipo_nota: concepto
tema: despliegue
---
# KV cache
**En una frase:** Memoria en la que un transformer guarda las *keys* y *values* (K y V) de todos los tokens anteriores para no recalcularlos al generar cada token nuevo; ahorra cómputo, pero crece con la longitud de la secuencia.

## Explicación
Al generar, cada token nuevo calcula su *query* (Q) y la compara con las K de todos los tokens previos, y luego mezcla sus V. Recalcular K y V de toda la historia en cada paso sería cuadrático, así que se guardan.

Tamaño por token = **2 (K y V) × capas × cabezas KV × dimensión de cabeza × bytes por valor**.

Ejemplo: 32 capas, 8 cabezas KV, dimensión 128, FP16 → 2 × 32 × 8 × 128 × 2 B = **128 KiB por token**. Con 256 tokens por imagen (cifra ilustrativa) serían 32 MiB por frame; a 1 FPS, casi 1,9 GiB por minuto de vídeo.

Formas de contenerlo: GQA (menos cabezas KV que de query), cuantizar la caché ([[FP8]], INT8), ventanas deslizantes, o no meter ciertos tokens en la caché (como hace MIRAGE con las imágenes vía *cross-attention*).

```mermaid
flowchart LR
  T[Token nuevo] --> Q[Query]
  C[(KV cache: K,V de todos los tokens previos)] --> A[Atención]
  Q --> A
  A --> O[Salida]
  T -- "añade su K,V" --> C
```

## Más a fondo
- **Caché en FP4 + compresión en algunas capas (DeepSeek V4.1-Flash-1214, dic 2026).** Según MarkTechPost, guardar la caché en FP4 deja la caché global en **890 bytes por token**, frente a los 128 KiB/token del ejemplo de arriba (unas 147 veces menos, aunque son modelos distintos). VentureBeat añade que cada capa usa una ventana deslizante local de 128 tokens y que solo algunas capas (2, 8, 14 y 20) comprimen la KV. Combinar ventana local, pocas capas globales y pocos bits es lo que permite 1M de contexto. [MarkTechPost](https://www.marktechpost.com/2026/12/14/deepseek-v4-1-flash-1214-computer-use/) · [VentureBeat](https://venturebeat.com/technology/deepseek-v4-1-flash-1214-arrives-as-open-weights-under-mit-license-with-autonomous-desktop-control)

- **Los tokens visuales también llenan la caché (Ansight, dic 2026).** En un VLM, cada token visual que entra al LLM deja sus K y V en la caché durante toda la respuesta. Quedarse con el 5 % de los tokens visuales en LLaVA-NeXT-7B recorta la KV cache un 94 %: la memoria se ahorra antes del LLM, no cuantizando la caché. [arXiv](https://arxiv.org/abs/2612.29796)

## Apariciones
- [[2026-12-14#🧠 Concepto del día]]: qué es, fórmula de tamaño por token y ejemplo con vídeo a 1 FPS
- [[2026-12-14#🔥 El viral del día]]: MIRAGE saca las imágenes de la caché y crece ~21 MiB/min frente a ~570–650 MiB/min de sus rivales
- [[2026-12-15#🔥 El viral del día]]: DeepSeek V4.1-Flash-1214 guarda la caché en FP4, 890 bytes por token
- [[2026-12-22#⚡ Despliegue eficiente]]: Ansight recorta un 94 % la KV cache quitando tokens visuales
