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
- **Destilar para cambiar la arquitectura, no solo para encoger.** UniBody (EPFL, diciembre de 2026) inicializa el alumno desde el profesor (Fast SAM 3D Body), le quita el decodificador de manos y la regla de fusión de muñecas, y lo entrena para reproducir la *salida final* del pipeline completo. Solo añade unos 8.000 parámetros nuevos. Las imágenes (COCO y MPII) se usan sin sus etiquetas: las cajas y las muñecas las pone el propio detector del pipeline. Coste: unas 14 horas de GPU y como mucho 6,8 kWh, que según los autores se amortizan tras unos 1,8 millones de inferencias de una persona en A100 (unas 17 h de vídeo a 30 fps). Resultado: de 101 a 57 ms con una persona en A100 y de 29,61 a 29,86 mm de PA-PVE en EHF.
- **Supervisar al alumno con renders, no solo con latentes (FLiTo, Apple, ICLR 2027).** Para pasar un generador imagen→3D de 25 pasos (LiTo, 5,0 s en B200) a 1 paso (67,5 ms en B200, 2,4 s en MacBook Pro M5 Max), el alumno no se limita a imitar los latentes del profesor: se decodifica y renderiza su forma 3D y se puntúan las imágenes. FID en vistas nuevas: 13,14 (1 paso) y 10,21 (4 pasos), frente a 10,06 del profesor y 24,92 de MDT-dist. El precio se paga en entrenamiento, que es más caro por los renders. [arXiv](https://arxiv.org/abs/2612.29504)

## Apariciones
- [[2026-12-16#🔥 El viral del día]]: Scarab, el modelo de openpilot 1.0 en el coche, destilado de Springbok
- [[2026-12-16#👁️ Visión por computador]]: H2-DETR destila su backbone desde ECDet/DINOv3
- [[2026-12-16#⚡ Despliegue eficiente]]: DreamLite2 destilado de 20 a 4 pasos
- [[2026-12-17#👁️ Visión por computador]]: UniBody destila Fast SAM 3D Body sin etiquetas en un solo decodificador
- [[2026-12-22#⚡ Despliegue eficiente]]: FLiTo destila un generador 3D de 25 pasos a 1 supervisando con renders
