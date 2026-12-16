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
- **Tampoco en GPU: la ley de Amdahl (FastRound, dic 2026).** En un ViT W4A4 en una RTX A6000, la multiplicación INT4 es solo el **23,3 %** de la latencia; las operaciones de alrededor (descuantizar, bias, residual, GELU, recuantizar) se llevan el **61,9–69,6 %**. Fusionándolas en el epílogo del kernel (CUTLASS), la latencia baja a la mitad de la de FP16, no a la cuarta parte. Consecuencia para la precisión mixta: elegir bits por capa solo según sensibilidad no basta; hay que mirar qué fracción del tiempo ocupa la matmul de esa capa, porque bajar bits donde domina la memoria o el elementwise apenas acelera. [arXiv 2612.16476](https://arxiv.org/abs/2612.16476)

## Apariciones
- [[2026-12-04#🧐 Mito vs realidad]]: 4 bits no implica más velocidad en CPU
- [[2026-12-16#🧐 Mito vs realidad]]: en GPU, INT4 solo reduce a la mitad la latencia de FP16 por las operaciones de alrededor
