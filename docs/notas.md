# Notas del proyecto

Registro de decisiones, resultados y cosas aprendidas. Agregá lo nuevo arriba de todo.

---

## 2026-12-04 — Entrenamiento 2: se agrega el cuarzo (9 clases)

- Pedido: agregar el **cuarzo**. Es un **mineral**, no una roca; se aclara en la ficha (`es_mineral: true`).
- Datos: etiqueta `quartz` del dataset (198 fotos → 195 sin repetidas). Casi todas son cristales de colección y piedras
  pulidas: para el cuarzo "de campo" (vetas, cuarzo lechoso) hacen falta fotos propias. No se usó `Silica`.
- El notebook buscaba etiquetas por texto y "quartz" coincidía con "quartzite": ahora usa expresiones regulares.
- Entrenado por Claude en CPU con `modelo/entrenamiento.ipynb` **sin cambios** (≈1 h; la fase 1 paró en la época 9 y
  la fase 2 en la 15). Separación: 1808 entrenamiento / 387 validación / 388 prueba (ahora reproducible).
- **Resultados en prueba:** exactitud **55,4 %**, top 3 **87,1 %** (antes, con 8 clases: 52,1 % y 85,0 %).
  Cuarzo: encontró 29 de 29 (recall 1,00), precisión 0,69 (a veces confunde caliza blanca con cuarzo).
  Peores: andesita y gneis (4 y 5 fotos de prueba: muy pocas para medir), basalto (recall 0,24), esquisto.
  Confusiones principales: cuarcita → caliza (18), caliza → granito (18), cuarcita → arenisca (12), basalto → andesita (11).
- **Hallazgo importante:** cómo se achica la foto a 224 × 224 cambia la exactitud ~3 puntos. El modelo aprendió con el
  bilineal de TensorFlow (sin suavizado). Se corrigió:
  - la **app** (`preprocesamiento.dart`) ahora achica exactamente como TensorFlow: con las 388 fotos de prueba pasó de
    54,6 % / 87,1 % a **56,2 % / 88,1 %**;
  - el **Paso 17 y 18** del notebook, que usaban otro método y daban una exactitud del `.tflite` más baja que la real.
- Examen a ciegas de la app: 18 fotos **del grupo de prueba** (nunca vistas): 9/18 en 1.er puesto, 15/18 entre los 3.
- Verificado: pruebas de la app (16), versión web en Chromium (carga, cuarzo de ejemplo 98 %, ficha de mineral).

---

## 2026-11-27 — Versión web (para iPhone y cualquier navegador)

- Misma app Flutter compilada para web; solo cambia el clasificador: `clasificador_web.dart` + LiteRT.js 2.6.0
  (motor WebAssembly de Google para `.tflite`). La versión de celular no cambió.
- Problema: LiteRT.js exige tamaño de entrada fijo y el modelo tenía `[-1, 224, 224, 3]` → se genera al compilar una
  copia con `[1, 224, 224, 3]` (`modelo/herramientas/modelo_para_web.py`, mismos pesos y mismos resultados).
- Problema: el service worker de Flutter se borra a sí mismo → arranque propio (`web/flutter_bootstrap.js`) y
  service worker propio (`web/sw.js`): red primero, copia guardada si no hay internet.
- Letra Roboto incluida y emojis reemplazados por íconos, para que sin internet no falten caracteres.
- Verificado en Chromium (pantalla de iPhone): carga, ejemplos, galería y modo sin internet funcionan; resultados
  iguales a Python (hasta 1,3 puntos de diferencia). **Falta probar en un iPhone real** (Safari usa la versión
  "compat" del motor, que no se pudo probar acá).
- Publicación: GitHub Pages con `.github/workflows/app-web.yml`.

---

## 2026-11-27 — Primera versión de la app

- App Flutter en `app/` (Flutter 3.47.9, `tflite_flutter` 0.12.1). Pantallas: inicio, resultado,
  preguntas de campo y ficha. Fichas y preguntas en `app/assets/datos/*.json`.
- Sin celular Android por ahora: se prueba en **Appetize** (Android virtual en el navegador del iPad).
  Para eso la app trae **8 fotos de ejemplo** (solo para pruebas; reemplazar por fotos propias).
- GitHub Actions compila el APK; el modelo se copia desde `modelo/exportado/` (un solo lugar).
- Se comprobó que la app prepara la foto igual que el notebook: con las 8 fotos de ejemplo,
  el modelo elige la misma roca en los dos casos (diferencias de 1 a 6 puntos en los porcentajes).
- Problema resuelto: `tflite_flutter` compila Java 11 y Kotlin 17 → `kotlin.jvm.target.validation.mode=warning`.
- **Probada en Appetize (Android virtual) desde el iPad: funcionó todo** (carga del modelo, fotos de ejemplo,
  resultado, preguntas y fichas). GitHub Actions sube cada APK a Appetize con el secreto `APPETIZE_TOKEN`.
- Se agregaron 16 fotos para un "examen a ciegas" (13/16 aciertos en 1.er puesto, 14/16 entre los 3 primeros;
  optimista porque el modelo pudo haber visto algunas).
- Ojo: la separación entrenamiento/prueba de Colab no se puede reproducir exactamente (el orden de las carpetas
  no estaba fijo en el entrenamiento 1; ya está corregido en el notebook).
- Pendiente: probar en un celular real (cámara), y ajustar los factores 1,5 / 1,0 / 0,3 con muestras reales.

---

## 2026-11-27 — Entrenamiento 1 (primer modelo)

- Datos: `udayl/rocks` (2.388 fotos sin repetidas → 1.671 entrenamiento / 358 validación / 359 prueba).
- Modelo: MobileNetV2 + transfer learning, exportado a `modelo/exportado/rocas.tflite` (2,5 MB).
- **Exactitud prueba (top 1): 52,1 %**
- **Top 3 prueba: 85,0 %**
- Verificación del `.tflite` fuera de Colab: carga bien, entrada `[1, 224, 224, 3]` float32 (0–255),
  salida `[1, 8]` con probabilidades que suman 1.
- Pasada sobre **todas** las 2.388 fotos (incluye las de entrenamiento, así que es optimista): exactitud 63,8 %, top 3 90,7 %.
  Acierto por roca en esa pasada: arenisca 92 %, andesita 82 %, gneis 76 %, caliza 69 %, esquisto 59 %,
  granito 58 %, cuarcita 47 %, basalto 41 %.
- Confusiones más grandes: **cuarcita → caliza / arenisca**, **caliza → arenisca**, **basalto → caliza / esquisto / andesita**.
  Además el modelo dice "andesita" demasiado seguido (140 veces para 27 andesitas reales): los pesos por clase
  quizás son demasiado fuertes.
- Lectura: el top 3 (85 %) alcanza para empezar la app, porque la app muestra 3 opciones y después hace preguntas
  (el ácido separa caliza; la dureza separa cuarcita de caliza). El top 1 hay que mejorarlo.
- Ideas para el entrenamiento 2: pesos por clase más suaves (raíz cuadrada), ajuste fino con más capas y
  learning rate 1e-4, probar EfficientNetB0, y sobre todo **fotos propias**.
- Para la app: redimensionar la foto a 224×224 con interpolación **bilineal** (como en el entrenamiento).

---

## 2026-11-26 — Corrección: error al cargar el dataset en Colab

- **Síntoma:** en Colab, el Paso 3 (`load_dataset("udayl/rocks")`) descargaba los zip pero fallaba en
  "Generating train split 0%" con `DatasetGenerationError`.
- **Causa:** las versiones nuevas de la biblioteca `datasets` leen mal las carpetas de este dataset y
  toman `rocks@5ffc27f…` como si fuera una etiqueta (`ValueError: Invalid string class label`).
- **Solución:** el notebook ya no usa `load_dataset`. Baja los dos `.zip` con `hf_hub_download`,
  los descomprime y toma la etiqueta del **nombre de la carpeta** de cada foto. Las cantidades por clase
  coinciden con las de la revisión anterior.
- **Fotos repetidas:** al quitar duplicados exactos quedaron: andesita 27, arenisca 363, basalto 216,
  caliza 919, cuarcita 497, esquisto 92, gneis 37, **granito 107** (de 214: la mitad eran copias entre
  las dos colecciones). Granito pasa a ser otra clase con pocas fotos.

---

## 2026-11-26 — Sesión 1: estructura, notebook y fichas

### Qué se hizo
- Estructura del repositorio, README, instrucciones de datos y planilla de etiquetas.
- Notebook de Colab `modelo/entrenamiento.ipynb` (MobileNetV2 + transfer learning → TensorFlow Lite).
- Borradores de `fichas_rocas.md` y `preguntas_identificacion.md` (**pendiente: revisión de un geólogo**).

### Revisión del dataset `udayl/rocks`
- La descripción dice "7 clases", pero en realidad tiene **98 etiquetas** y **10.787 fotos**.
  Junta dos colecciones (`rock-classification.zip` e `igneous-metamorphic-sedimentary-rocks-and-minerals.zip`).
- Incluye minerales y metales (pirita, oro, malaquita, uranio…), que descartamos.
- Las **8 rocas** están, pero algunas con nombres repetidos en mayúscula/minúscula. Mapeo usado:
  ver la tabla en `datos/README.md` (está repetido en el Paso 5 del notebook).
- **Desbalance fuerte:** caliza 968 fotos, cuarcita 517 … gneis 37, andesita 27.
- Puede haber **fotos duplicadas** entre las dos colecciones: el notebook las detecta y quita.

### Decisiones
- **MobileNetV2**: liviano, rápido en celulares y se convierte bien a TFLite.
- El modelo recibe píxeles **0–255** y normaliza adentro → la app no tiene que preprocesar (solo redimensionar a 224×224).
- **Cuantización de rango dinámico** al exportar → ≈3 MB.
- Separación **70 / 15 / 15** estratificada; **pesos por clase** para el desbalance.
- Se informa la **exactitud top 1** y la **top 3** (la app muestra 3 opciones).
- Se agregó una pregunta extra sugerida (**estructura: bandas/lajas**) porque es la mejor para separar granito, gneis y esquisto.

### Verificación
- El notebook se ejecutó completo en un entorno de prueba (TensorFlow 2.21) con un dataset falso chiquito con la misma estructura de etiquetas: descarga simulada → filtrado → quitar duplicados → separación → entrenamiento → matriz de confusión → exportación a TFLite → comprobación del TFLite. Todo funcionó.
- **Todavía no se ejecutó con el dataset real en Colab** (no hay resultados de exactitud reales todavía).

### Pendiente
- [ ] Ejecutar el notebook en Colab y anotar acá exactitud, top 3 y confusiones principales.
- [ ] Subir `rocas.tflite`, `etiquetas.txt` y `rocas_info.json` a `modelo/exportado/`.
- [ ] Revisión geológica de `docs/`.
- [ ] Conseguir fotos propias, sobre todo de gneis y andesita.

---

## Plantilla para anotar un entrenamiento

```
## AAAA-MM-DD — Entrenamiento N
- Datos: udayl/rocks [+ fotos propias: N fotos]
- Exactitud prueba (top 1): __ %
- Top 3 prueba: __ %
- Rocas con peor resultado: __
- Confusiones más frecuentes: __ ↔ __
- Cambios respecto al anterior: __
```
