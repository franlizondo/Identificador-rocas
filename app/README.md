# app/ — Aplicación Flutter

App para Android (y más adelante iPhone) que identifica rocas a partir de una foto. Funciona **sin internet**.

## Cómo funciona

1. **Inicio:** sacar una foto, elegirla de la galería, o tocar una de las **8 fotos de ejemplo**
   (sirven para probar sin cámara, por ejemplo en un emulador).
2. **Resultado de la foto:** las 3 rocas más probables con su porcentaje.
3. **Preguntas de campo:** ácido, dureza, estructura, brillo, tamaño de grano y raya.
   Primero aparecen las que mejor separan a las 3 candidatas. Abajo se ve en vivo cómo cambia el resultado.
4. **Resultado final:** los porcentajes recalculados con las respuestas (y cuánto daba solo la foto).
5. **Ficha:** tocando cualquier roca.

## Organización del código

```
app/
├── lib/
│   ├── main.dart                    ← arranque de la app (en español)
│   ├── datos/datos_rocas.dart       ← lee fichas y preguntas (JSON)
│   ├── logica/puntaje.dart          ← combina la foto con las respuestas
│   ├── modelo/
│   │   ├── preprocesamiento.dart    ← prepara la foto igual que en el entrenamiento
│   │   └── clasificador.dart        ← ejecuta rocas.tflite
│   └── pantallas/                   ← inicio, resultado, preguntas, ficha
├── assets/
│   ├── datos/fichas.json            ← copia de docs/fichas_rocas.md
│   ├── datos/preguntas.json         ← copia de docs/preguntas_identificacion.md
│   ├── ejemplos/                    ← 8 fotos de ejemplo
│   └── modelo/                      ← se llena al compilar desde modelo/exportado/
└── test/                            ← pruebas automáticas
```

Si cambian `docs/fichas_rocas.md` o `docs/preguntas_identificacion.md`, hay que actualizar también los JSON.

### Cómo se combinan la foto y las respuestas

Se parte del porcentaje del modelo. Por cada respuesta, el puntaje de cada roca se multiplica por
**1,5** si la respuesta es típica de esa roca, **1,0** si es posible y **0,3** si no es esperable
("No sé" no cambia nada; la raya cuenta la mitad). Después se reparte todo para que sume 100 %.
Los factores están en `assets/datos/preguntas.json` y hay que ajustarlos probando con muestras reales.

## Cómo se compila (sin computadora)

Cada vez que cambia algo en `app/` o en `modelo/exportado/`, **GitHub Actions** (archivo
`.github/workflows/app-android.yml`) hace todo solo:

1. Copia `rocas.tflite` y `etiquetas.txt` desde `modelo/exportado/` a la app.
2. Revisa el código y ejecuta las pruebas.
3. Compila el instalador `app-release.apk` (≈ 30–50 MB, sirve para cualquier celular Android).

## Cómo probarla en el iPad con Appetize

[Appetize.io](https://appetize.io) muestra un celular Android virtual dentro del navegador.

**1. Descargar el APK desde GitHub**
1. En github.com/franlizondo/Identificador-rocas, tocá la pestaña **Actions**.
2. Tocá la ejecución más reciente de **"App Android"** que tenga ✅ verde.
3. Abajo de todo, en **Artifacts**, tocá **identificador-rocas-apk**. Se descarga un `.zip`.
4. Abrí la app **Archivos → Descargas** y tocá el `.zip`: se descomprime y aparece `app-release.apk`.

**2. Subirlo a Appetize**
1. Entrá a **appetize.io** y creá una cuenta gratis.
2. Buscá la opción para subir una app (**Upload**) y elegí `app-release.apk` desde Archivos → Descargas.
3. Cuando termine, tocá **Play / Tap to play**: arranca un Android virtual con la app.
4. Probá con las **fotos de ejemplo** (la cámara no funciona en el emulador).

> El plan gratis de Appetize tiene pocos minutos de uso por mes: aprovechalos para recorrer las pantallas.

## Fotos de ejemplo

Las 8 fotos de `assets/ejemplos/` salen del dataset público `udayl/rocks` y se eligieron porque se ven
típicas de cada roca. Son **solo para pruebas**: vienen de internet y sus derechos no están claros, así que
**hay que reemplazarlas por fotos propias antes de publicar la app**. Además, el modelo vio muchas de esas
fotos al entrenar, así que con ellas acierta más que con fotos nuevas.
