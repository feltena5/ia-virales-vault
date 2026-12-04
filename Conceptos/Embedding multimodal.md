---
tipo_nota: concepto
tema: vision
---
# Embedding multimodal
**En una frase:** Vector que representa texto, imágenes o vídeo en un mismo espacio, de modo que contenidos equivalentes de distinta modalidad quedan cerca.

## Explicación
Permite buscar imágenes o fragmentos de vídeo con una frase (recuperación cruzada) comparando vectores con similitud coseno. CLIP es el ejemplo clásico para imagen y texto.

Ejemplo: Mistral Multimodal Embed (Clipstral), 1,24B parámetros, vectores de 1.024 dimensiones normalizados L2 y vídeo en bloques de 16 frames a 224 px; 64,0 de R@1 medio en 5 benchmarks de recuperación de vídeo (cifra de Mistral).

## Más a fondo

## Apariciones
- [[2026-12-04#👁️ Visión por computador]]: Clipstral, imagen + vídeo + texto en 1.024 dimensiones
