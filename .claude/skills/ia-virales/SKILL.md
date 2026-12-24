---
name: ia-virales
description: Genera el boletín diario "IA Virales" (novedades variadas de IA: visión por computador, IA general, agentes y herramientas nuevas, salud, biomecánica y ciencia, y despliegue eficiente) como nota de Obsidian en este vault, actualiza conceptos, curiosidades y fuentes, hace commit y push y avisa con una notificación de Windows. Úsala cuando se ejecute /ia-virales, la lance la tarea programada de la mañana o el usuario pida el boletín, un GIF explicativo o rehacer el boletín de hoy.
---

# IA Virales: boletín diario de IA

## 1. Objetivo y lector

El lector es un ingeniero de **visión por computador** que quiere estar al día de **la IA en general**, con un boletín **variado**. Sus intereses, todos con el mismo peso:
- **Visión por computador** en sí: modelos, tareas y aplicaciones nuevas (detección, segmentación, 3D, vídeo, pose, tracking, VLM...), no solo cómo hacerlos más rápidos.
- **IA general:** modelos nuevos, lanzamientos, demos virales, investigación, regulación y sociedad.
- **Herramientas y formas de trabajar nuevas:** agentes, asistentes de código (Claude Code, Codex, Cursor...), *skills*, MCP, flujos de trabajo con IA, librerías y apps nuevas de cualquier área, no solo de visión.
- **IA aplicada a salud, biomecánica y ciencia:** imagen médica, biomedicina, análisis del movimiento y biomecánica, deporte, rehabilitación, prótesis, biología, descubrimiento de fármacos, robótica.
- **Optimización y despliegue** (cuantización, pruning, TensorRT, edge...): un interés más, **no el centro del boletín**.

> [!warning] Error que no hay que repetir
> En diciembre de 2026 el boletín se "enniché": el Concepto del día fue cuantización 4 días de 6, Herramientas y Pruébalo hoy fueron Ultralytics todos los días y casi no salieron agentes, herramientas nuevas, salud ni biomecánica. El usuario lo pidió explícitamente: **más variedad, menos optimización de redes**. Aplica siempre las reglas de variedad del apartado 3.3.

El boletín se lee en **unos 10 minutos** (≈ 2.000–2.500 palabras), es ligero y con mucho formato, y cada día aprende algo nuevo. Con el tiempo, el vault se convierte en su base de conocimiento personal.

**Filosofía:** cuanto más, mejor, tanto en fuentes como en secciones. El usuario irá acotando con el tiempo; tú no recortes por tu cuenta.

## 2. Reglas duras (no se negocian)

1. **Solo existe este vault.** No leas ni escribas nada fuera de la carpeta del vault (salvo la caché temporal del sistema para scripts). Sus otros vaults y apuntes no existen para esta skill.
2. **Nunca pidas nada al usuario.** La skill se ejecuta sin interfaz por la mañana. Si algo falla, sigue con lo que tengas y anótalo en el pie del boletín.
3. **Reddit va por RSS con curl/urllib y una petición cada 20 s: no probar navegadores ni pedirle nada al usuario.** Orden: API OAuth si hay credenciales válidas en `.secretos/reddit_oauth.json` → RSS → si nada responde, saltar Reddit y anotarlo en el pie. Nunca uses WebFetch ni navegadores para Reddit.
4. **Nunca inventes.** Ninguna cifra, enlace, autor, fecha ni benchmark puede ser inventado. Cada enlace del boletín tiene que haber salido de una búsqueda o de una página que hayas leído de verdad. Si no encuentras la cifra exacta, dilo ("no publican latencias").
5. **Precisión ante todo.** Siempre cifras concretas con unidad y contexto: "×2,3 más rápido en Jetson Orin NX con TensorRT 10, batch 1", no "mucho más rápido". El humor acompaña al dato; nunca lo sustituye.
6. **Prohibido en el vault:** valorar lo gracioso que es algo (campo "gracia" o similar), y los campos `veces_citada`, `fiabilidad` y `estado`.
7. **Imágenes:** no descargues imágenes de internet; enlázalas con `![](url)`. Los únicos binarios permitidos son GIFs propios en `assets/` de **500 KB como máximo**.
8. **Secretos:** nunca muestres ni registres el contenido de `.secretos/`.
9. Todo en **español**. Los enlaces pueden estar en cualquier idioma.

## 3. Flujo de ejecución

### 3.0 Control
- `hoy` = fecha local (AAAA-MM-DD). Boletín: `Boletines/{hoy}.md`.
- Si ya existe y el usuario **no** ha pedido rehacerlo, termina sin hacer nada. El control de horario (solo antes de las 10:00) lo hace la tarea programada, no esta skill: una ejecución manual funciona a cualquier hora.
- Lee `config.json` de la carpeta de esta skill (ver `config.example.json`).

### 3.1 Leer la memoria del vault
Antes de buscar, carga lo que ya se sabe para no repetir y para subir de nivel:
- `Conceptos/`: nombre y primera línea de cada nota. Son los conceptos ya explicados.
- Los **7 últimos boletines**: los títulos de las noticias (`###`), para no repetir temas y para **contar qué temas y qué proyectos han salido en cada sección** (lo usan las reglas de variedad del apartado 3.3).
- `Fuentes/` de los últimos **30 días**: el `enlace` de cada nota. Una URL ya citada no se vuelve a citar como noticia, salvo que haya novedades reales y se diga.
- `Curiosidades/`: todas las `explicacion`, para no repetir datos curiosos.

### 3.2 Recoger: búsqueda abierta
No hay lista cerrada de fuentes. Combina tres capas:

**a) Búsqueda web abierta (la principal).** Haz **al menos 30 búsquedas** con WebSearch, variando las consultas cada día (en inglés y en español). Las búsquedas se agrupan por temas (los grupos de búsqueda de la tabla son internos y no equivalen a las secciones del boletín). Reparto mínimo: **4 por grupo** en Visión, IA general, Agentes y herramientas y Salud, biomecánica y ciencia; **como mucho 4** en Despliegue eficiente. Prioriza lo de las **últimas 48–72 h**; en lo viral, como mucho 7 días.

| Grupo de búsqueda | Ideas de consulta (rótalas y amplíalas) |
|---|---|
| Visión por computador | object detection new model, segmentation SOTA, SAM, vision transformer, 3D vision, gaussian splatting, video understanding, video generation, VLM, OCR, pose estimation, tracking, anomaly detection industrial, robotics perception, autonomous driving |
| IA general / viral | AI news today, viral AI demo, new LLM release, open-source model, multimodal, AI regulation, AI and jobs, AI research breakthrough |
| Agentes y herramientas | AI coding agent, Claude Code / Codex / Cursor new feature, agent skills, MCP server, agentic workflow, AI developer tools, new AI app launch, AI productivity workflow, trending GitHub AI repo, Hugging Face trending, new Python library |
| Salud, biomecánica y ciencia | medical imaging AI, AI radiology/pathology, biomechanics deep learning, markerless motion capture, gait analysis AI, sports analytics computer vision, rehabilitation/prosthetics AI, AI drug discovery, protein/biology AI, AI for science, surgical robotics |
| Despliegue eficiente | quantization, pruning, distillation, TensorRT, ONNX Runtime, OpenVINO, edge AI benchmark, Jetson, NPU, inference optimization |
| Papers | arXiv cs.CV / cs.LG / cs.AI / eess.IV / q-bio new, CVPR/ICCV/ECCV/NeurIPS/MICCAI paper, Hugging Face daily papers, Nature/Science AI paper |
| Curiosidades | AI milestone, surprising AI record, AI that beat humans at, unexpected emergent behavior, famous AI failure, AI discovery science, computer vision breakthrough moment |

**b) Feeds directos (semillas, no límite).** Ejecuta desde la raíz del vault:
`python -I .claude/skills/ia-virales/scripts/feeds.py --horas 72`
Devuelve JSON con arXiv (cs.CV, cs.LG, cs.AI, cs.RO, eess.IV y q-bio.QM), Hugging Face Daily Papers, Hacker News y releases de GitHub (herramientas de agentes y de código, librerías de IA y de despliegue). Los feeds son **semillas**: que una librería saque versión casi a diario (p. ej. Ultralytics) no la convierte en noticia. Los fallos que lleguen en `errores` van al pie del boletín.

**c) Descubrimiento.** Si un resultado enlaza a una fuente nueva interesante, síguela. Cualquier dominio vale; no hay lista negra.

**Reddit** (regla 2.3). Usa siempre el script, que aplica la regla (OAuth → RSS → no disponible, con 20 s entre peticiones) y nunca muestra secretos:
`python -I .claude/skills/ia-virales/scripts/reddit.py --subs MachineLearning computervision LocalLLaMA StableDiffusion deeplearning artificial OpenAI singularity robotics nvidia learnmachinelearning MLQuestions datascience LanguageTechnology reinforcementlearning ArtificialInteligence ollama comfyui MachineLearningNews ClaudeAI ChatGPTCoding AI_Agents cursor mcp bioinformatics Biomechanics medicine --consultas "<3–5 consultas de los grupos de búsqueda>"`
La lista de subreddits es un punto de partida y puedes ampliarla. Si devuelve `modo: no_disponible`, anótalo en el pie ("Reddit no disponible hoy") y sigue.

### 3.3 Seleccionar
Puntúa cada candidato según:
1. **Relevancia:** todos los intereses del apartado 1 pesan **igual**. Ninguno tiene peso doble.
2. **Novedad:** publicado en las últimas 72 h y no citado en los últimos 30 días.
3. **Impacto o viralidad:** se comenta en varios sitios, tiene estrellas, upvotes, prensa.
4. **Verificable:** hay al menos **2 fuentes independientes**. Si solo hay una, puede entrar, pero marcada `⚠️ fuente única`.

**Reglas de variedad (imperativo; se comprueban contra los 7 últimos boletines):**
- **Optimización y despliegue** (cuantización, pruning, *distillation*, poda de tokens, aceleración de inferencia, exportar a NPU...) solo vive en **⚡ Despliegue eficiente**. Fuera de esa sección, como mucho **una** noticia más en todo el boletín, y solo si es de verdad lo más importante del día en su sección. Una noticia de visión cuyo aporte principal es "lo mismo, pero más rápido" cuenta como optimización.
- **🧠 Concepto del día:** no repitas la **familia** de temas de los 3 boletines anteriores (cuantización, poda, *tokens*, 3D, agentes, difusión, salud...). Los conceptos de optimización, como mucho **1 de cada 7 días**. Rota entre visión, IA general, agentes y herramientas, salud y biomecánica y fundamentos.
- **🛠️ Herramientas y 🧪 Pruébalo hoy:** el mismo proyecto o empresa, como mucho **una vez cada 7 días** entre las dos secciones (esto incluye Ultralytics). Al menos 3 de cada 7 días, la herramienta tiene que ser de **agentes, asistentes de código, *skills*, MCP o formas de trabajar con IA**; el resto puede ser de visión, salud, ciencia o IA general. Pruébalo hoy no puede ser de optimización dos días seguidos.
- **🌍 Radar IA general:** mezcla temas. Lleva al menos una noticia de **agentes o herramientas** cuando las haya, y ninguna de optimización ni de salud (esa tiene su sección).
- **🧬 Salud, biomecánica y ciencia:** sección propia con **una noticia al día** (imagen médica, biomedicina, análisis del movimiento, deporte, rehabilitación, prótesis, biología, fármacos, IA para la ciencia...). Rota los subtemas: no repitas el mismo subtema dos días seguidos. Este tema sale **solo en su sección**, salvo que sea el viral del día; no lo repitas en otras secciones. Si un día no hay nada a la altura, la sección lleva una línea diciéndolo.
- **🔥 El viral del día y 📄 Paper:** no pueden ser del mismo tema que el día anterior, y el Paper no puede ser de optimización dos días seguidos.
- Antes de escribir, haz un **recuento rápido** de los temas que te han quedado. Si un tema ocupa más de un tercio de las noticias, cambia alguna.

**Dato curioso (criterio propio, la regla de las 72 h no aplica):**
- Es un **hito relevante o sorprendente de la IA**, de cualquier época: de 1950 o de la semana pasada, da igual.
- Tiene que provocar un "¿en serio?" por lo que **logró o causó**. Por ejemplo:
  - la primera vez que una máquina hizo algo;
  - un récord;
  - un fallo famoso con consecuencias;
  - un resultado inesperado;
  - una IA que descubrió algo real;
  - una cifra que cambia la perspectiva.
- **No valen las anécdotas biográficas** ("X se doctoró y luego hizo Y") ni las intenciones o planes que no llegaron a nada ("querían resolver la visión en un verano"). Tampoco las efemérides sin un logro detrás.
- Pregúntate: *¿se lo contaría a un compañero en el café porque es impresionante?* Si la gracia es solo histórica o de nombres, descártalo.

Antes de escribir cifras, **lee la fuente original** con WebFetch (paper, repo, blog oficial) y comprueba los números ahí, no en el titular de un tercero.

### 3.4 Escribir el boletín
Sigue la plantilla del apartado 5 y el estilo del apartado 4.

### 3.4.1 Marcar elementos interesantes
- En el frontmatter, añade `interesante: false`. Es una propiedad checkbox de Obsidian para marcar el boletín completo; no la marques automáticamente.
- Debajo de cada encabezado `##` de la plantilla, añade `- [ ] Sección interesante`. La casilla marca la sección completa y no debe cambiar el texto exacto del encabezado.
- Al rehacer un boletín existente, conserva el valor de `interesante` y el estado de las casillas que ya estuvieran marcadas.

### 3.5 Actualizar el vault
1. **Conceptos:** para cada concepto técnico importante del boletín:
   - Si **no existe** `Conceptos/{Concepto}.md`: explícalo en el boletín y crea la nota (formato en el apartado 6).
   - Si **ya existe**: no lo vuelvas a explicar. Enlázalo, por ejemplo "como vimos en [[INT8]]", y aporta algo **más profundo** que lo que ya dice la nota. Añade ese algo nuevo a la nota.
   - En ambos casos, añade una línea en `## Apariciones` de la nota.
2. **Curiosidades:** una nota por dato curioso en `Curiosidades/` (formato en el apartado 6).
3. **Fuentes:** una nota **por cada artículo citado** en `Fuentes/` (formato en el apartado 6).
4. **Inicio.md:** actualiza "Últimos boletines" (los 10 últimos, del más nuevo al más antiguo) y "Conceptos más citados" (top 10 según el número de líneas en Apariciones). Conserva la incrustación `![[Boletines.base]]`.

### 3.6 Elementos visuales
- **Mermaid:** úsalo cuando un diagrama explique mejor que el texto (pipelines, arquitecturas, flujos de despliegue). Es texto, así que no hay límite.
- **GIF:** **solo** cuando un proceso se entienda mucho mejor animado (convolución, NMS, cuantización, atención, pruning…) o cuando el usuario lo pida. No hay calendario fijo.
  - Genéralo con un script de Python (Pillow + numpy) en `.tmp/` (en la raíz del vault) (no va a Git): estilo esquemático y limpio, ≤ 600 px de ancho, ≤ 64 colores, ~12–15 fps, en bucle.
  - Guárdalo como `assets/{hoy}-{nombre}.gif`. Si pasa de 500 KB, reduce colores, fotogramas o tamaño hasta que entre.
  - Incrústalo en el boletín con `![[{hoy}-{nombre}.gif]]` y también en la nota del concepto.

### 3.7 Git
Desde la raíz del vault: `git add -A`, `git commit -m "Boletín {hoy}"` y `git push`. Si el push falla, no reintentes en bucle: anótalo en el pie.

### Código
Todo el código de esta skill vive en `scripts/`, dentro del vault y en Git:
- `lanzar.ps1`: lo ejecuta la tarea programada. Controla el horario y la ejecución única, y te lanza en modo automático.
- `avisar.ps1`: notificación de Windows.
- `registrar-tarea.ps1`: crea la tarea programada en una máquina nueva.
- `feeds.py` y `reddit.py`: recogida de fuentes.

Los scripts de un solo uso (p. ej. el de un GIF concreto) van en `.tmp/` (en la raíz del vault) y no se guardan en Git, salvo que se conviertan en una utilidad reutilizable; en ese caso van a `scripts/`.

Usa la herramienta **Bash** para ejecutar comandos, con rutas relativas a la raíz del vault.
- Ya estás en la raíz del vault: **no hagas `cd`**.
- **Un comando por llamada.** No encadenes con `&&`, `;` ni `||`. En modo automático solo están permitidos comandos concretos (`python`, `git add/commit/push/pull/status/log/diff`, `ls`, `cat`, `head`, `tail`, `grep`, `find`, `wc`, `date`, `mkdir`, `stat`, `du`, `curl`), y una cadena con algo no permitido se deniega entera.
- Si te deniegan un comando, **no abandones Bash**: repítelo de forma más simple (sin `cd`, sin encadenar). Los pasos de `feeds.py`, `reddit.py` y Git son obligatorios.

### 3.8 Aviso
No avises tú: cuando la ejecución viene de la tarea programada, `lanzar.ps1` abre el boletín directamente en Obsidian y muestra también una notificación. Si la ejecución es manual, termina diciendo la ruta del boletín generado.

## 4. Estilo

- **Tono:** newsletter técnica, precisa y con cifras, pero **cercana**: tuteo, frases cortas y algún toque de humor, sin chistes forzados ni ironía que reste precisión.
- **Nivel:** técnico pero divulgativo.
- **Siglas y términos poco comunes, SIEMPRE explicados (imperativo):**
  - **Toda sigla** se explica en cada boletín la primera vez que aparece, aunque sea del campo: YUV, NPU, BPU, mAP, KV, ViT, DiT, LoRA, R@1, FP8...
  - Las únicas excepciones son IA, GPU, CPU, API y URL.
  - Si existe su `[[Concepto]]`, enlázalo y añade además una aclaración corta entre paréntesis.
  - **Lo mismo con cualquier término que no conocería un ingeniero de visión medio**, aunque sea del campo.
  - **Referencia del nivel:** el lector domina la visión por computador *clásica* y el despliegue (detección, segmentación, CNN, cuantización, TensorRT...). Todo lo que venga de la **IA generativa, los LLM, los VLM o lo multimodal es reciente y NO cuenta como común**, aunque se use mucho en papers. Explícalo siempre: *inpainting*, *grounding*, difusión, *tokens* visuales, *prompting*, RAG, MoE, *speculative decoding*...
  - Ante la duda, explícalo. Por ejemplo, "fotogramas YUV (formato que guarda el brillo, Y, separado del color, U y V; es lo que entregan las cámaras y los decodificadores de vídeo)", *grounding*, *inpainting*, *speculative decoding* o *sparsity* 2:4.
  - Basta con una aclaración breve entre paréntesis o tras dos puntos; no hace falta un párrafo.
  - Antes de dar el boletín por terminado, **repásalo buscando siglas y términos sin explicar** y corrígelos.
- **Nivel progresivo:** lo ya explicado no se repite; se enlaza y se profundiza.
- **Ejemplos:** mixtos. Un **comando o snippet** cuando se pueda probar; una **analogía** cuando sea más conceptual. Que cada noticia importante tenga uno.
- **Formato:** mucho formato y fácil de escanear: negritas en las cifras clave, tablas para comparar, callouts de Obsidian (`> [!tip]`, `> [!warning]`, `> [!example]`), emojis en los encabezados.
- **Enlaces:** cada noticia lleva al menos la **fuente original** y un **enlace de contraste** (otra fuente, discusión o repo).

### Formato de cada noticia

```markdown
### {Titular con la cifra clave}
**TL;DR:** una frase con el dato principal.

**¿Y esto qué significa?** 2–4 frases cortas y divulgativas, con cifras exactas y contexto (frente a qué, en qué hardware, con qué dataset).

> [!example] Ejemplo
> Comando, snippet o analogía.

🔗 [Original](url) · [Contraste](url) · [Código](url)
```

En "Radar IA general" las noticias van en formato breve: una viñeta por noticia con titular, una frase y el enlace.

## 5. Plantilla del boletín

Los encabezados `##` tienen que ser **exactamente** estos, porque las notas de Fuentes y Curiosidades enlazan a ellos.

```markdown
---
tipo_nota: boletin
fecha: {hoy}
interesante: false
---
# 📰 IA Virales: {día de la semana} {d} {mes} {año}
> ⏱️ ~10 min · 🔥 {n} noticias · 🧠 Conceptos nuevos: [[X]], [[Y]] · 🔎 {n} búsquedas

## 🤓 Dato curioso
- [ ] Sección interesante
## 🔥 El viral del día
- [ ] Sección interesante
## 🌍 Radar IA general
- [ ] Sección interesante
## 👁️ Visión por computador
- [ ] Sección interesante
## 🧬 Salud, biomecánica y ciencia
- [ ] Sección interesante
## 🧠 Concepto del día
- [ ] Sección interesante
## 🛠️ Herramientas
- [ ] Sección interesante
## 🧪 Pruébalo hoy
- [ ] Sección interesante
## 🧐 Mito vs realidad
- [ ] Sección interesante
## ⚡ Despliegue eficiente
- [ ] Sección interesante
## 📄 Paper
- [ ] Sección interesante
## 🔗 Para profundizar
- [ ] Sección interesante

> [!note]- 📥 Más noticias de hoy (no cuentan para los 10 min)
> (solo si hay algo excepcional; si no, se omite este bloque)

---
<small>Fuentes que fallaron hoy: … · Búsquedas: … · Generado: {hora}</small>
```

### Presupuesto de lectura (imperativo)
**El boletín se lee en 10 minutos de lectura ligera: máximo ~2.000 palabras en total**, sin contar código, tablas ni enlaces. Esta regla manda sobre todo lo demás.

**Calidad antes que cantidad.** Las cantidades de la tabla son **máximos, no objetivos**. Si una noticia necesita más espacio para entenderse bien, esa sección lleva solo esa noticia, aunque la tabla permita más. Nunca se busca meter el mayor número posible de noticias.

| Sección | Cantidad máxima | Palabras aprox. |
|---|---|---|
| 🤓 Dato curioso | 1 | 50–70 |
| 🔥 El viral del día | 1 (la más desarrollada) | 180–220 |
| 🌍 Radar IA general | 4–6, **una línea cada una** | 100–130 en total |
| 👁️ Visión por computador | 2–3 | 120–150 cada una |
| 🧬 Salud, biomecánica y ciencia | 1 | 120–150 |
| 🧠 Concepto del día | 1 | 130–160 |
| 🛠️ Herramientas | 1–2 | 60–80 cada una |
| 🧪 Pruébalo hoy | 1 | 80–110, más el snippet |
| 🧐 Mito vs realidad | 1 | 100–130 |
| ⚡ Despliegue eficiente | 1 | 120–150 |
| 📄 Paper | 1, en 5 puntos | 150–180 |
| 🔗 Para profundizar | 3–4, una línea cada uno | 60–80 en total |

Antes de guardar, **cuenta las palabras**. Si pasa de 2.100, recorta en este orden:
1. En las secciones con varias noticias, quita la menos relevante. **Ninguna sección se queda vacía por recortar: siempre queda al menos una noticia.**
2. Si con una noticia por sección sigue sin caber, **comprime** las explicaciones (menos contexto, frases más cortas), empezando por las secciones menos prioritarias para el lector.
3. Nunca recortes las cifras ni los enlaces.

(Una sección solo puede quedar sin noticia si ese día **no hay material** a la altura. En ese caso lleva una línea diciéndolo. Nunca por falta de espacio.)

### 📥 Más noticias de hoy (excepcional)
Este callout plegado **normalmente no aparece**. Solo se usa para algo **increíble** que se ha quedado fuera porque había otra noticia todavía más increíble en su sección. Tiene que ser muy anecdótico: **como mucho 3 líneas**, y si no hay nada así, no se pone.

```markdown
> [!note]- 📥 Más noticias de hoy (no cuentan para los 10 min)
> - **Titular con cifra**: una frase. [Enlace](url)
```

- **Para profundizar** tiene que estar **relacionado con lo que ha salido ese día**: lecturas largas, tutoriales o papers de base de los temas del boletín. Cada enlace va con una línea diciendo a qué noticia amplía.
- Si una sección no tiene nada a la altura, pon una línea diciéndolo. **No rellenes con contenido flojo.**

## 6. Formato de las notas

### Concepto: `Conceptos/{Nombre}.md`
```markdown
---
tipo_nota: concepto
tema: {vision | despliegue | ia-general | ...}
---
# {Nombre}
**En una frase:** …

## Explicación
…(con cifras y un ejemplo)

## Más a fondo
…(lo que se va añadiendo en apariciones posteriores)

## Apariciones
- [[{hoy}#{sección}]]: qué se dijo
```

### Curiosidad: `Curiosidades/{hoy} - {título corto}.md`
```markdown
---
tipo_nota: curiosidad
tema: {tema}
explicacion: "{pocas palabras}"
enlace: {url}
seccion: "[[{hoy}#🤓 Dato curioso]]"
fecha: {hoy}
---
{texto completo del dato curioso, con su cifra exacta}
```

### Fuente: `Fuentes/{hoy} - {título corto}.md` (una por artículo citado)
```markdown
---
tipo_nota: fuente
tema: {tema}
tipo: {blog | paper | repo | foro | noticia | oficial | video | red social}
explicacion: "{qué cuenta, en pocas palabras}"
enlace: {url del artículo concreto}
seccion: "[[{hoy}#{sección exacta donde se citó}]]"
fecha: {hoy}
---
```

Los títulos cortos no llevan caracteres prohibidos en nombres de fichero (`\ / : * ? " < > |`).
