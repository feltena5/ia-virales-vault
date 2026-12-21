---
tipo_nota: concepto
tema: despliegue
---
# Cuantización vectorial
**En una frase:** en vez de redondear cada peso por separado a una rejilla (cuantización escalar, la de INT8 o INT4), se redondea un **bloque** de pesos entero al punto más cercano de un diccionario de vectores (*codebook*) o de una red geométrica (*lattice*).

## Explicación
Con la cuantización escalar, en 2D los puntos posibles forman una cuadrícula. Una disposición hexagonal cubre el plano con menos hueco, así que, con los mismos bits, el error medio de redondeo es menor. En más dimensiones la ventaja crece.

En 24 dimensiones está la red de Leech (Λ24), un empaquetamiento muy denso. LLVQ (Qualcomm, arXiv 2603.11021) y Tetra (arXiv 2609.35465) la usan para comprimir pesos de LLM:
- Cada bloque de **24 pesos** se codifica como un punto de la red más una ganancia, unos **50 bits** por bloque, es decir, unos **2,085 bits por peso**.
- Antes se aplica una rotación aleatoria para que los pesos se parezcan más a una distribución sin direcciones privilegiadas.
- **Pega:** decodificar. La "bola de Leech" de radio 12 completa no se puede leer rápido en GPU tal como se guarda (en LLM había que desempaquetarla a 4,8 bits por peso en memoria). Tetra parte el bloque en **tres octadas de 8** (atadas por un código de Golay) para que sí se pueda leer directamente, a cambio de algo de precisión.

```mermaid
flowchart LR
  A[24 pesos] --> B[Rotación aleatoria]
  B --> C[Punto más cercano<br/>de la red de Leech]
  C --> D["Índice + ganancia<br/>≈50 bits"]
  D --> E[Decodificar en GPU]
```

Ejemplo: en un *world model* JEPA de 18M parámetros (LeWM), a 2 bits por peso, el código Tetra mantiene un 84,5 % de éxito al planificar en PushT, frente al 78,9 % de GPTQ escalar (FP32: 85,8 %).

## Más a fondo

## Apariciones
- [[2026-12-21#🧠 Concepto del día]]: redondear 24 pesos a la vez con la red de Leech
- [[2026-12-21#⚡ Despliegue eficiente]]: un modelo del mundo a 2 bits acumula menos error con Leech que con GPTQ
