---
tipo_nota: concepto
tema: despliegue
---
# Destilación de conocimiento
**En una frase:** Entrenar un modelo pequeño (alumno) para que imite las salidas o las features de uno grande (profesor), de modo que herede buena parte de su calidad con una fracción del coste.

## Explicación
El alumno no aprende solo de las etiquetas, sino de lo que "piensa" el profesor: probabilidades suaves, mapas de features intermedios o trayectorias completas. Esa señal es más rica que una etiqueta dura (dice también qué clases se parecen) y permite usar datos sin etiquetar. Variantes habituales:

- **De salidas (logits):** la versión clásica de Hinton et al. (2015), con temperatura.
- **De features:** el alumno imita representaciones internas; típico para backbones de detección.
- **De pasos:** en difusión, un alumno de 4 pasos imita a un profesor de 20 o más.

Ejemplos (diciembre de 2026):
- **openpilot 1.0:** Scarab (FastViT-T12, 27,9M parámetros entrenables) se destila de Springbok (ConvNeXt-XL, 375M) y es el que corre en el dispositivo del coche. En AlpaSim hace 8,24 km por incidente culpable frente a 13,81 del profesor y 3,62 de la versión anterior.
- **H2-DETR:** su backbone imita al backbone congelado de ECDet, que a su vez se destiló desde DINOv3.

> [!example] Analogía
> El profesor no solo dice "es un gato"; dice "es un gato, un poco lince y nada coche". El alumno aprende también esos matices.

## Más a fondo

## Apariciones
- [[2026-12-16#🔥 El viral del día]]: Scarab, el modelo de openpilot 1.0 en el coche, destilado de Springbok
- [[2026-12-16#👁️ Visión por computador]]: H2-DETR destila su backbone desde ECDet/DINOv3
- [[2026-12-16#⚡ Despliegue eficiente]]: DreamLite2 destilado de 20 a 4 pasos
