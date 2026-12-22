---
tipo_nota: concepto
tema: vision
---
# Aprendizaje activo
**En una frase:** en vez de etiquetar datos al azar, el modelo actual puntúa los datos sin etiquetar y pide que se etiqueten solo los que más le van a enseñar.

## Explicación
El bucle típico (*pool-based*):
1. Entrenas con una semilla pequeña etiquetada (por ejemplo, un 5 % aleatorio del dataset).
2. El modelo puntúa cada imagen sin etiquetar.
3. Se etiquetan las **k** mejor puntuadas y se añaden al conjunto.
4. Reentrenas y repites hasta agotar el presupuesto (por ejemplo, 4 rondas hasta el 25 %).

```mermaid
flowchart LR
  A[Semilla etiquetada 5 %] --> B[Entrenar detector]
  B --> C[Puntuar imágenes sin etiquetar]
  C --> D[Etiquetar las k mejores]
  D --> B
```

Dos familias de criterios:
- **Incertidumbre:** imágenes en las que el modelo duda (por ejemplo, la entropía de sus probabilidades de clase).
- **Diversidad:** cubrir bien el espacio de *features* (Coreset elige puntos que minimizan la distancia máxima de cualquier imagen a la seleccionada más cercana).

En **detección** es más difícil que en clasificación: cada imagen tiene muchas cajas y hay que resumir sus puntuaciones en una sola. Con **objetos diminutos**, además, el detector no ve lo que se le escapa, así que su incertidumbre no avisa de esos fallos.

Ejemplo (SALT, AAAI 2027): en VisDrone, con el 25 % de las imágenes elegidas por aprendizaje activo, FCOS saca 20,3 de AP frente a 19,9 con el dataset completo.

> [!example] Analogía
> Un estudiante que repasa solo los ejercicios que falla aprende más por hora que uno que hace el libro entero en orden.

## Más a fondo

## Apariciones
- [[2026-12-22#🧠 Concepto del día]]: el bucle semilla → puntuar → etiquetar → reentrenar, incertidumbre frente a diversidad
- [[2026-12-22#📄 Paper]]: SALT puntúa imágenes filtrando en frecuencia la *feature map* P3 y con el 25 % iguala o supera al dataset completo
