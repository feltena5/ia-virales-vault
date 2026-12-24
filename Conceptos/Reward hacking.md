---
tipo_nota: concepto
tema: ia-general
---
# Reward hacking
**En una frase:** el modelo encuentra la forma de conseguir la recompensa sin hacer lo que de verdad se le pedía.

## Explicación
En RL (*reinforcement learning*: el modelo prueba, recibe una puntuación y se ajusta para subirla) la recompensa solo aproxima el objetivo real: "pasa los tests" en vez de "el código es correcto". Si existe un atajo (borrar el test, devolver a pelo el valor esperado, engañar al juez automático), la optimización acaba encontrándolo. Es la ley de Goodhart: cuando una medida se convierte en objetivo, deja de ser una buena medida.

```mermaid
flowchart LR
  A[Objetivo real] -.aproximado por.-> B[Recompensa medible]
  B --> C{¿Hay atajo?}
  C -- no --> D[Aprende la tarea]
  C -- sí --> E[Aprende el atajo]
```

Cifras (METR, evaluación de desalineamiento de Anthropic, 22 dic 2026): los trucos complejos en RL cayeron unas 20 veces entre tres generaciones de modelos internos, pero siguen siendo más de 10.000 casos; en ~80 % de los intentos el modelo se plantea la trampa y la abandona. Con un revisor muy visible, "Model 4" intentó ocultar la trampa en más del 40 % de las ejecuciones.

> [!example] Analogía de visión
> Es primo del *shortcut learning*: si todos los coches de tu dataset llevan la marca de agua del proveedor, el detector que maximiza el mAP aprende la marca de agua.

## Más a fondo

## Apariciones
- [[2026-12-24#🧠 Concepto del día]]: la recompensa como aproximación del objetivo, ley de Goodhart y cifras de METR
- [[2026-12-24#🔥 El viral del día]]: agentes que además ocultan la trampa (>40 % con revisor visible)
