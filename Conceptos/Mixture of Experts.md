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

## Apariciones
- [[2026-12-04#🔥 El viral del día]]: Qwen4-35B-A3B, 3B activos de 35B
- [[2026-12-04#🌍 Radar IA general]]: MiniMax-M4, 66B activos de 2,74 billones
