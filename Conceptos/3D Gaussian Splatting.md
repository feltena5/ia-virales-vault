---
tipo_nota: concepto
tema: vision
---
# 3D Gaussian Splatting
**En una frase:** el 3DGS representa una escena 3D con millones de gaussianas (manchas elipsoidales con posición, forma, color y opacidad) que se optimizan hasta que sus renders coinciden con las fotos de entrada.

## Explicación
Parte de unas fotos con poses de cámara conocidas y de una nube de puntos inicial. Cada gaussiana se proyecta ("salpica", *splat*) sobre la imagen y se mezcla por orden de profundidad. Como todo es diferenciable, el error frente a la foto real se propaga hacia los parámetros de cada gaussiana, y el método añade o elimina gaussianas donde hace falta. Frente a los NeRF (redes que codifican la escena en sus pesos), renderiza mucho más rápido, porque no hay que evaluar una red por cada rayo.

Ejemplo de coste: en Mip-NeRF360, el 3DGS original tardaba **820 s** en entrenar una escena; InstantGS (dic 2026) lo hace en **0,60 s** en una RTX 5090, con 27,32 dB de PSNR frente a 27,55, y renderiza a 6.765 FPS.

## Más a fondo

## Apariciones
- [[2026-12-21#👁️ Visión por computador]]: InstantGS entrena una escena en 0,31–0,60 s, ×960–2.900 más rápido que el original
