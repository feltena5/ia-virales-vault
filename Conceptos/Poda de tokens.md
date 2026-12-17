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

## Apariciones
- [[2026-12-17#🧠 Concepto del día]]: dónde podar (antes del encoder, entre encoder y LLM, dentro del LLM)
- [[2026-12-17#⚡ Despliegue eficiente]]: ASA-Prune, 10 % de tokens y TTFT ×3,6 más rápido
- [[2026-12-17#📄 Paper]]: TileStream, teselas guiadas por los bits del códec
