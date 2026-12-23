---
tipo_nota: concepto
tema: ia-general
---
# Mixture of Experts
**En una frase:** Arquitectura en la que un router envía cada token solo a unos pocos "expertos" (subredes), de modo que se activa una fracción pequeña de los parámetros totales.

## Explicación
Analogía: un hospital con muchos especialistas en el que cada paciente (token) solo visita a unos pocos. Pagas el cómputo de un modelo pequeño con la capacidad de uno grande, pero **la memoria** tiene que guardar todos los expertos.

Ejemplo (diciembre 2026): Qwen4-35B-A3B activa **3B de 35B** parámetros por token; el checkpoint pesa 57B al sumar una tabla n-grama de 20B y un módulo MTP de 2B. En Q4_K_M ocupa 21,9 GB en memoria según los GGUF de ggml-org.

## Más a fondo
- **Offload de expertos a CPU (ONNX Runtime 1.32, nov 2026).** Como el cómputo por token es pequeño pero la memoria guarda todos los expertos, tiene sentido dejar en la GPU solo los que caben y mandar el resto a la CPU. ONNX Runtime lo hace con un planificador de sesión (opciones `session.moe.offload.*`, presupuesto de memoria) para modelos QMoE en NVFP4, INT4, INT3, INT2 o anchos mixtos, con almacenamiento de expertos mapeado en memoria (`FileExpertStore`). No publican cifras de velocidad: el precio es la latencia de los expertos que se ejecutan en CPU. [Release](https://github.com/microsoft/onnxruntime/releases/tag/v1.32.0)
- **Muchos expertos pequeños y activación distinta en prefill y decode (DeepSeek V4.1-Flash-1214, dic 2026).** Según MarkTechPost, cada capa MoE tiene **1 experto compartido + 384 enrutados**, de los que se usan **6 por token**. El modelo activa **8B** parámetros al procesar el prompt (prefill) y **16B** al generar (decode), de un total de 763B. Los expertos van en MXFP4 y el resto de pesos en MXFP8: como los expertos son la mayor parte de la memoria, son los primeros que se cuantizan más fuerte. Aun así, vLLM pide 614 GB de VRAM como mínimo. [Hugging Face](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214) · [MarkTechPost](https://www.marktechpost.com/2026/12/14/deepseek-v4-1-flash-1214-computer-use/)
- **Más expertos, más finos, y entrenados con NVIDIA (Mistral 5 Flash y Nano, dic 2026).** Según Sulat y CellCog, cada token va a **10 de 512** expertos enrutados más uno compartido. Flash tiene 422,1B en total y 24,1B activos (**5,7 %**); Nano, 95,2B y 6,7B activos (**7,0 %**). La proporción de activos baja a medida que crece el modelo: la tendencia es tener muchos expertos pequeños y activar una fracción cada vez menor. Lectura práctica: el cuello de botella para desplegar ya no es el cómputo sino la memoria, y por eso Nano se distribuye en MXFP4 para caber en una H100. Otra vía para ahorrar en un MoE ya entrenado: NuXS (Perceptron, dic 2026) deja que cada token elija expertos "nulos" que devuelven cero y no cuestan nada, y con un 50 % de rutas nulas recorta entre un 34,1 % y un 43,6 % la latencia de la capa. [Sulat](https://news.sulat.com/2026/12/18/mistral-5/) · [NuXS](https://arxiv.org/abs/2612.27681)
- **Un checkpoint, varios presupuestos de memoria (Nested-MoE, Fudan, StepFun, CUHK y SII, dic 2026).** Si la memoria de todos los expertos es el problema, otra salida es tener submodelos con menos expertos (128 o 64: M_128, M_64) anidados dentro del modelo completo. Qwen3.5-35B-A3B pasa de 65,4 GiB en BF16 a **35,4 GiB** (mitad, 97,1 % de la precisión del modelo original) o **20,4 GiB** (cuarto, 82,9 %). Un solo checkpoint sustituye a 8 que sumaban 238 GiB (−73 % de almacenamiento), y la recuperación solo usa 16K muestras y 125 pasos de AdamW. DeepSeek-V4.1-Flash conserva el 98,4 % ahorrando 134,5 GiB (28,8 %). Encaja con la cuantización: primero eliges cuántos expertos caben y luego en cuántos bits. [arXiv 2612.37744](https://arxiv.org/abs/2612.37744) · [Código](https://github.com/Transl9/Nested-MoE)

## Apariciones
- [[2026-12-04#🔥 El viral del día]]: Qwen4-35B-A3B, 3B activos de 35B
- [[2026-12-04#🌍 Radar IA general]]: MiniMax-M4, 66B activos de 2,74 billones
- [[2026-12-14#🛠️ Herramientas]]: ONNX Runtime 1.32 descarga expertos cuantizados a la CPU cuando no caben en la GPU
- [[2026-12-15#🔥 El viral del día]]: DeepSeek V4.1-Flash-1214, 384 expertos con 6 por token, 8–16B activos de 763B
- [[2026-12-18#🔥 El viral del día]]: Mistral 5 Flash (24B activos de 422B) y Nano (6,7B de 95B), 10 de 512 expertos por token
- [[2026-12-23#⚡ Despliegue eficiente]]: Nested-MoE, un checkpoint con submodelos anidados para varios presupuestos de memoria
