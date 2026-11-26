# modelo/ — Entrenamiento del modelo

| Archivo | Qué es |
|---------|--------|
| `entrenamiento.ipynb` | Notebook para Google Colab: descarga las fotos, entrena y exporta el modelo |
| `exportado/` | Acá se suben `rocas.tflite`, `etiquetas.txt` y `rocas_info.json` cuando termina el entrenamiento |

## Qué hace el notebook, en resumen

1. Descarga el dataset público **`udayl/rocks`** de Hugging Face (dos `.zip`, ≈530 MB) y lo descomprime.
2. Revisa qué etiquetas tiene **de verdad** (son 98, no 7) y se queda solo con nuestras 8 rocas.
3. Quita fotos repetidas y las separa en entrenamiento (70 %), validación (15 %) y prueba (15 %).
4. Entrena **MobileNetV2** con *transfer learning*, en dos fases.
5. Muestra la **exactitud**, el **top 3** y la **matriz de confusión** (en qué rocas se equivoca).
6. Exporta a **TensorFlow Lite** (≈3 MB) y comprueba que el `.tflite` da los mismos resultados.
7. Te deja probar con una foto tuya y guarda todo en Google Drive.

## Cómo abrirlo y ejecutarlo desde el iPad

1. Abrí **Safari** (o Chrome) e iniciá sesión en tu cuenta de Google.
2. Entrá a **https://colab.research.google.com**.
   - **Atajo más fácil:** abrí directamente este enlace (el repositorio es público):
     `https://colab.research.google.com/github/franlizondo/Identificador-rocas/blob/claude/sleepy-euler-h6ltlx/modelo/entrenamiento.ipynb`
3. Si preferís buscarlo: la página de inicio nueva de Colab no muestra la pestaña GitHub. Tocá **+ Nuevo notebook**,
   después **Archivo → Abrir notebook**, y ahí elegí la pestaña **GitHub**.
   - Si el repositorio es **privado**, tildá **"Incluir repositorios privados"** y autorizá a Colab a ver tu GitHub.
   - Escribí `franlizondo/Identificador-rocas`, elegí la **rama** donde está el notebook y tocá `modelo/entrenamiento.ipynb`.
   - Cuando el trabajo se una a `main`, en el enlace de arriba cambiá `claude/sleepy-euler-h6ltlx` por `main`.
4. **Guardá una copia propia:** menú **Archivo → Guardar una copia en Drive**. Así podés modificarlo sin tocar el original.
5. Activá la GPU: **Entorno de ejecución → Cambiar tipo de entorno de ejecución → GPU T4 → Guardar**.
6. Ejecutá: **Entorno de ejecución → Ejecutar todas**, o tocá ▶️ en cada celda, en orden.
   - Si aparece "Este notebook no fue creado por Google", tocá **Ejecutar de todos modos**.
   - Cuando pida permiso para **Google Drive** (Paso 19), aceptá; se abre una ventana de Google para autorizar.
7. **Mientras entrena, no cambies de app ni bloquees el iPad** (Ajustes → Pantalla y brillo → Bloqueo automático → Nunca).
   Si se desconecta, hay que volver a ejecutar todo desde arriba.
8. Al final, los archivos quedan en **Google Drive → `identificador_rocas_modelo/`**.
   Subí `rocas.tflite`, `etiquetas.txt` y `rocas_info.json` a `modelo/exportado/` desde github.com
   (**Add file → Upload files**; en el selector de archivos del iPad elegí **Drive**).

⏱️ Con GPU, todo tarda entre 20 y 30 minutos. Colab gratis tiene un límite de uso diario de GPU; si se agota, esperá unas horas.

## Qué resultados esperar

Todavía no lo ejecutamos con el dataset real, así que no hay números confirmados. Con tan pocas fotos de
**gneis (37)** y **andesita (27)**, lo más probable es que esas dos tengan muchos errores. Anotá los resultados en
`docs/notas.md`.
