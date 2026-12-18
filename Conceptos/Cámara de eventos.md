---
tipo_nota: concepto
tema: vision
---
# Cámara de eventos
**En una frase:** Sensor en el que cada píxel, de forma independiente y asíncrona, emite un evento (x, y, instante, polaridad +/−) cuando el logaritmo de su brillo cambia más que un umbral; no produce fotogramas.

## Explicación
Una cámara convencional muestrea toda la escena a ritmo fijo (cada 33 ms a 30 FPS), cambie algo o no. Una cámara de eventos (también llamada DVS, *dynamic vision sensor*) solo transmite los cambios, con marcas de tiempo de resolución de **microsegundos**.

Según el survey de referencia de Gallego, Scaramuzza y otros (IEEE TPAMI, 2022):
- **Latencia:** unos **10 µs** en laboratorio y por debajo del milisegundo en condiciones reales.
- **Rango dinámico:** **más de 120 dB** (el abstract da 140 dB), frente a unos **60 dB** de una buena cámara de fotogramas.
- **Bajo consumo**, porque una escena quieta casi no genera datos.

Ventajas prácticas: no hay desenfoque de movimiento y no se deslumbra al salir de un túnel. Inconveniente: la salida es una nube de puntos en espacio-tiempo, no una imagen, así que las CNN y los ViT de siempre no la entienden directamente. Las dos soluciones habituales son acumular los eventos en "imágenes" (histogramas o *voxel grids*) o reconstruir intensidad con una red como E2VID.

```mermaid
flowchart LR
  A[Píxel: cambia el log del brillo] -->|supera el umbral| B["Evento (x, y, t, ±)"]
  B --> C[Flujo asíncrono, µs]
  C --> D[E2VID: reconstruye una imagen]
  D --> E[Red normal: pose, detección...]
```

Ejemplo (TORVIC, dic 2026): para seguir la pose 6D de objetos nuevos en movimiento rápido, se usan los eventos para añadir una segunda actualización de pose entre dos fotogramas RGB. En Event6D, la versión solo con eventos (TORVIC-E) saca 68,9 de ADD-S AUC, y en el 20 % de fotogramas más rápidos llega a 76,1, el mejor de los seguidores pasivos. [arXiv 2612.27560](https://arxiv.org/abs/2612.27560)

## Más a fondo

## Apariciones
- [[2026-12-18#🧠 Concepto del día]]: qué es, latencia de µs y >120 dB de rango dinámico, y por qué hay que reconstruir imágenes
- [[2026-12-18#👁️ Visión por computador]]: TORVIC sigue la pose 6D con RGB y eventos, sin sensor de profundidad
