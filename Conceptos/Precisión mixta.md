---
tipo_nota: concepto
tema: despliegue
---
# Precisión mixta
**En una frase:** Cuantizar cada capa con un número de bits distinto según su sensibilidad, en vez de usar los mismos bits en toda la red.

## Explicación
Algunas capas (las primeras, las depthwise) son muy sensibles a la cuantización; otras toleran pocos bits. La precisión mixta reparte el presupuesto de bits capa a capa, a menudo con programación dinámica.

Ejemplo: en EfficientNet-B0 (ImageNet, 50.000 imágenes), 4 bits uniformes dejan el top-1 en 23,03 %, pero un modelo mixto de ~3,56 bits llega a 67,94 % tras PTQ y a 68,98 % con 1 época de QAT. Ojo: en CPU, sin kernels sub-byte nativos, el modelo mixto de 4 bits tarda 15,43 ms frente a 6,65 ms en INT8.

## Más a fondo

## Apariciones
- [[2026-12-04#🧐 Mito vs realidad]]: 4 bits no implica más velocidad en CPU
