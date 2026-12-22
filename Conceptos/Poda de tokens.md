---
tipo_nota: concepto
tema: despliegue
---
# Poda de tokens
**En una frase:** quitar o fusionar los tokens visuales que no aportan nada a la pregunta antes de que lleguen al LLM de un VLM, para recortar latencia y memoria sin tocar los pesos.

## Explicación
Un VLM (modelo que entiende imagen y texto) convierte cada fotograma en cientos de tokens visuales: los parches que el ViT pasa a vectores. En vídeo se disparan. En LLaVA-OneVision-7B con 64 fotogramas, el *prefill* (la primera pasada del LLM sobre toda la entrada) se lleva 1.400,5 ms de los 2.192,8 ms hasta el primer token. Se puede podar en tres sitios:

```mermaid
flowchart LR
A[Vídeo] --> B{Antes del encoder<br/>elegir fotogramas}
B --> C[Encoder ViT]
C --> D{Entre encoder y LLM<br/>podar o fusionar tokens}
D --> E[LLM]
E --> F{Dentro del LLM<br/>podar tras la capa k}
```

- **Antes del encoder:** elegir fotogramas o regiones. Es lo que más ahorra, pero decide con menos información.
- **Entre encoder y LLM:** fusionar tokens parecidos o redundantes en el tiempo (FastVID, HoliTom).
- **Dentro del LLM:** podar tras las primeras capas según la atención (estilo FastV). Paga algunas capas completas antes de ahorrar.

A diferencia de la [[Poda estructurada]], el modelo no cambia: cambia la entrada, imagen a imagen.

Ejemplos (diciembre de 2026):
- **ASA-Prune:** con el 10 % de los tokens, el TTFT de LLaVA-OneVision-7B pasa de 2.192,8 a 610,7 ms y la precisión media de 60,5 a 60,8.
- **TileStream:** fusiona regiones baratas según los bits del códec H.265: entre 2,5 y 3,5 veces menos tokens.
- **P2F (NTU):** los tokens de RGB y de térmica compiten por un único presupuesto. Con 48 tokens (¼ de 192) iguala al mejor método de fusión con todos los tokens: 100,25 % en RGB-térmica sobre Qwen2.5-VL-3B.

> [!example] Analogía
> Si te preguntan de qué color era el coche, no relees la película entera: vas a las escenas del coche.

## Más a fondo
- **Elegir pensando en la respuesta, y repartir por la imagen (Ansight, UBC, ICLR 2027).** Un selector pequeño, entrenado con pares imagen-pregunta (DeFacto), predice qué tokens importan *para la respuesta*; luego se fuerza diversidad espacial. En LLaVA-NeXT-7B, con el 5 % de los tokens, conserva el 94,9 % del rendimiento: ×8,6 menos cómputo, −94 % de KV cache y ×2,7 de extremo a extremo en una L40S, contando el selector. Gana en 13 de 15 combinaciones de modelo y presupuesto, aunque por poco frente a SCOPE (94,6) y por detrás de CDPruner en LLaVA-1.5. **Lección de despliegue:** con secuencias cortas apenas acelera (LLaVA-1.5 ×1,37, Qwen2.5-VL ×1,06, Qwen3-VL-2B ×0,98) y en H100 se queda en ×1,84; la poda compensa cuando hay miles de tokens visuales. [arXiv](https://arxiv.org/abs/2612.29796)

## Apariciones
- [[2026-12-17#🧠 Concepto del día]]: dónde podar (antes del encoder, entre encoder y LLM, dentro del LLM)
- [[2026-12-17#⚡ Despliegue eficiente]]: ASA-Prune, 10 % de tokens y TTFT ×3,6 más rápido
- [[2026-12-17#📄 Paper]]: TileStream, teselas guiadas por los bits del códec
- [[2026-12-22#⚡ Despliegue eficiente]]: Ansight, 5 % de tokens con 94,9 % del rendimiento y ×2,7, pero ×0,98 en secuencias cortas
