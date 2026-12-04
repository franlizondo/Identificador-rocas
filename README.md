# Identificador de Rocas 🪨📱

App móvil para **estudiantes de geología** que identifica rocas a partir de una foto.
Funciona **sin internet**: el modelo de inteligencia artificial va adentro de la app.

> ⚠️ Proyecto en desarrollo. Las fichas y las preguntas de identificación de `docs/`
> son un **borrador que tiene que revisar un geólogo** antes de usarse con estudiantes.

---

## ¿Cómo va a funcionar la app?

1. El usuario saca una foto de la roca.
2. La app muestra las **3 rocas más probables** con su porcentaje (por ejemplo: granito 72 %, gneis 18 %, cuarcita 6 %).
3. La app hace **preguntas de campo** para confirmar:
   dureza, reacción al ácido, brillo, color de la raya y tamaño de grano.
4. Con la foto y las respuestas, muestra la **ficha de la roca** (tipo, cómo se forma, minerales, cómo reconocerla).

Toda la app está en español.

**Versiones:**
- **Android:** instalador `.apk` (ver `app/README.md`).
- **Web, para iPhone y cualquier celular:** https://franlizondo.github.io/Identificador-rocas/. Funciona sin internet
  después de abrirla una vez.

## Rocas de la primera versión

Elegimos 8 rocas comunes en el noroeste argentino, más el cuarzo:

| Roca      | Tipo                  |
|-----------|-----------------------|
| Granito   | Ígnea plutónica       |
| Andesita  | Ígnea volcánica       |
| Basalto   | Ígnea volcánica       |
| Gneis     | Metamórfica           |
| Esquisto  | Metamórfica           |
| Cuarcita  | Metamórfica           |
| Arenisca  | Sedimentaria          |
| Caliza    | Sedimentaria          |
| Cuarzo    | **Mineral** (no es una roca, pero aparece mucho en el campo) |

## Estructura del repositorio

```
Identificador-rocas/
├── README.md                 ← este archivo
├── datos/                    ← cómo conseguir fotos + planilla de etiquetas
│   ├── README.md             (instrucciones; las fotos NO se suben al repo)
│   └── etiquetas.csv         (planilla para anotar las fotos propias)
├── modelo/                   ← entrenamiento del modelo de IA
│   ├── README.md
│   ├── entrenamiento.ipynb   (notebook para Google Colab)
│   └── exportado/            (acá va el modelo .tflite cuando lo entrenes)
├── app/                      ← la app en Flutter (ver app/README.md)
└── docs/                     ← contenido geológico
    ├── fichas_rocas.md       (fichas de las 8 rocas)
    ├── preguntas_identificacion.md
    └── notas.md              (decisiones y aprendizajes del proyecto)
```

## Etapas del proyecto

| Etapa | Qué se hace | Estado |
|-------|-------------|--------|
| 1. Base del proyecto | Estructura, README, fichas y preguntas (borrador) | ✅ Hecho |
| 2. Primer modelo | Entrenar con el dataset público `udayl/rocks` y exportar a TensorFlow Lite | ✅ Hecho. Modelo actual (9 clases, con cuarzo): top 1 55 %, top 3 87 % |
| 3. Revisión geológica | Un geólogo revisa `docs/fichas_rocas.md` y `docs/preguntas_identificacion.md` | ⏳ Pendiente |
| 4. App Flutter (Android) | Cámara → modelo → top 3 → preguntas → ficha | ✅ Primera versión probada en Appetize (falta celular real) |
| 5. Fotos propias | Juntar fotos reales del NOA (ver `datos/README.md`) y reentrenar | ⏳ Pendiente |
| 6. Pruebas con estudiantes | Probar en el campo, medir aciertos, corregir | ⏳ Pendiente |
| 7. iPhone | Versión web (funciona en iPhone) ✅ · App nativa de iOS (requiere cuenta de Apple) ⏳ | 🟡 En parte |

## Conceptos básicos (para empezar)

- **Clasificador de imágenes**: un programa que mira una foto y dice a qué "clase" (acá, qué roca) se parece más, con un porcentaje de confianza.
- **Transfer learning (aprendizaje por transferencia)**: en vez de enseñarle a la IA desde cero, partimos de un modelo que ya aprendió a reconocer millones de fotos comunes (perros, autos, etc.) y le enseñamos solo la última parte: distinguir rocas. Necesita muchas menos fotos y menos tiempo.
- **MobileNetV2**: el modelo base que usamos. Es chico y rápido, pensado para celulares.
- **TensorFlow Lite (.tflite)**: el formato del modelo que entra en la app y funciona sin internet.
- **Google Colab**: página de Google donde se ejecuta código Python en la nube, gratis y con GPU. Funciona desde el navegador del iPad.

## Cómo entrenar el modelo

Ver las instrucciones paso a paso en [`modelo/README.md`](modelo/README.md).

## Limitaciones conocidas

- Las fotos del dataset público son en su mayoría de internet y **no son del NOA**. El modelo hay que mejorarlo con fotos propias.
- **Gneis (37 fotos), andesita (27), esquisto (92) y granito (107, después de quitar repetidas)** tienen pocas fotos en el dataset público: el modelo va a ser flojo en esas rocas hasta que sumemos fotos propias.
- Una foto sola **no alcanza** para identificar una roca con seguridad; por eso la app hace preguntas de campo. La app es una ayuda para aprender, no reemplaza el criterio de un geólogo.
