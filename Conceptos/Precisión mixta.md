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
- **No solo en los pesos: también en el estado recurrente (UMass Lowell, dic 2026).** En modelos híbridos con capas Mamba-2 o Gated DeltaNet, guardar el estado en bf16 con redondeo al más cercano hace que el factor de olvido (algo menor que 1) se pierda: si 1−a < 2^−(p+1), con p bits de mantisa, el producto redondea al valor anterior. En bf16 (p=8) les pasa a las cabezas que recuerdan más de unos 2^9 tokens, cerca de un tercio. Qwen3.5 9B pierde 19,8 puntos en MathArena. Dejar en FP32 solo el **10 %** de cabezas más lentas elimina el **88 %** del exceso de respuestas que agotan el límite; un 10 % al azar, solo el 2 %. Lección: la precisión mixta se decide por **dónde se acumula el error**, no solo por sensibilidad de la capa. [arXiv 2612.29580](https://arxiv.org/abs/2612.29580)
- **Elegir bits con la Hessiana y empezar desde abajo (HAMP, Texas Instruments, dic 2026).** En vez de partir de 8 bits y bajar, HAMP pone **todas** las capas a 2 bits y sube de forma voraz las más sensibles, medidas con el mayor autovalor de la Hessiana. Una búsqueda binaria fija la media de bits, y después afina con [[Cuantización consciente del entrenamiento]]. Admite {2, 4, 8, 32} bits: lo que queda en 32 bits corre en la CPU del microcontrolador, no en la NPU. Resultado en MobileNet-V1 / Visual Wake Words: **81,88 %** con 4,0 bits de media, frente a 80,86 % con QAT de 8 bits. El precio de una capa en 32 bits es real: en un caso el modelo va a **×0,21** de la velocidad de QAT-8. Lección: la tabla de bits por capa debe incluir la opción "no cuantizar" y su coste en latencia. [arXiv 2612.35715](https://arxiv.org/abs/2612.35715)

## Apariciones
- [[2026-12-04#🧐 Mito vs realidad]]: 4 bits no implica más velocidad en CPU
- [[2026-12-16#🧐 Mito vs realidad]]: en GPU, INT4 solo reduce a la mitad la latencia de FP16 por las operaciones de alrededor
- [[2026-12-21#⚡ Despliegue eficiente]]: el 10 % de cabezas recurrentes en FP32 evita que los modelos híbridos dejen de olvidar en bf16
- [[2026-12-23#📄 Paper]]: HAMP reparte 2, 4, 8 o 32 bits por capa según la Hessiana en microcontroladores de TI
