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

## Versión web (iPhone y cualquier navegador)

La misma app también se publica como página web en
**https://franlizondo.github.io/Identificador-rocas/** (archivo `.github/workflows/app-web.yml`).

- Se abre con un enlace desde cualquier celular: iPhone, Android, iPad o computadora.
- "Sacar una foto" abre la **cámara real** del celular.
- Después de abrirla **una vez con internet, funciona sin internet** (la página guarda todo en el celular).
- En el iPhone: Safari → botón Compartir → **"Agregar a pantalla de inicio"**, y queda como una app más.
- La primera vez descarga unos 15–20 MB (el motor que ejecuta el modelo y el dibujo de la app).

Cómo funciona por dentro (solo cambia la parte que ejecuta el modelo; todo lo demás es el mismo código):

| | Celular (APK) | Web |
|---|---|---|
| Ejecuta el modelo con | `tflite_flutter` (`lib/modelo/clasificador_movil.dart`) | LiteRT.js (`lib/modelo/clasificador_web.dart` + `web_litert/puente.js`) |
| Archivo del modelo | `rocas.tflite` tal cual | copia con tamaño de entrada fijo, generada al compilar (`modelo/herramientas/modelo_para_web.py`) |
| Sin internet | siempre | después de abrirla una vez (`web/sw.js`) |

Se comprobó en Chromium que la web da los mismos resultados que Python (diferencias de hasta 1,3 puntos
porcentuales), que la galería funciona y que abre y analiza fotos sin conexión.

**Para activarla (una sola vez):** en GitHub, **Settings → Pages → Source: "GitHub Actions"**.

## Organización del código

```
app/
├── lib/
│   ├── main.dart                    ← arranque de la app (en español)
│   ├── datos/datos_rocas.dart       ← lee fichas y preguntas (JSON)
│   ├── logica/puntaje.dart          ← combina la foto con las respuestas
│   ├── modelo/
│   │   ├── preprocesamiento.dart    ← prepara la foto igual que en el entrenamiento
│   │   ├── clasificador.dart        ← elige la versión según dónde corre la app
│   │   ├── clasificador_movil.dart  ← celular: ejecuta rocas.tflite con tflite_flutter
│   │   └── clasificador_web.dart    ← navegador: ejecuta rocas.tflite con LiteRT.js
│   └── pantallas/                   ← inicio, resultado, preguntas, ficha
├── assets/
│   ├── datos/fichas.json            ← copia de docs/fichas_rocas.md
│   ├── datos/preguntas.json         ← copia de docs/preguntas_identificacion.md
│   ├── ejemplos/                    ← 8 fotos de ejemplo
│   ├── fuentes/                     ← letra Roboto (para que la web funcione sin internet)
│   └── modelo/                      ← se llena al compilar desde modelo/exportado/
├── web/                             ← página de la versión web (index.html, sw.js para usarla sin internet)
├── web_litert/                      ← puente con LiteRT.js (se empaqueta al compilar)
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

### Forma automática (recomendada desde el iPad)

Safari en el iPad no deja elegir archivos `.apk`, así que GitHub sube la app a Appetize solo:

1. En Appetize, creá una **API token** (clave) y copiala con el botón de copiar.
2. En GitHub: **Settings → Secrets and variables → Actions → New repository secret**.
   Nombre: `APPETIZE_TOKEN`. Valor: la clave. Guardar.
3. Cada vez que se compila la app, el último paso ("Subir a Appetize") muestra en su registro
   el enlace `https://appetize.io/app/...` para abrirla.
4. Opcional, para no crear una app nueva en cada compilación: en la misma pantalla de GitHub, pestaña
   **Variables → New repository variable**, nombre `APPETIZE_PUBLIC_KEY`, valor: el "código público"
   que muestra ese registro.

### Forma manual (desde una computadora)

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

## Fotos de ejemplo y examen a ciegas

- `assets/ejemplos/`: 9 fotos, una por clase (8 rocas y el cuarzo), con el nombre a la vista.
- `assets/pruebas/`: 18 fotos (2 por clase) para un **examen a ciegas**: en la pantalla solo dicen
  "Foto 1, Foto 2…"; la roca correcta aparece recién en el resultado, junto con el puesto en que quedó.
  La lista con las respuestas está en `fotosDePrueba` (`lib/pantallas/pantalla_inicio.dart`).
  Salen del **grupo de prueba** del entrenamiento 2: el modelo **nunca las vio** al aprender.
  Con el modelo actual: 9 de 18 aciertos en el 1.er puesto y 15 de 18 entre los 3 primeros
  (parecido al examen completo: 55 % y 87 %).

Las fotos de `assets/ejemplos/` y `assets/pruebas/` salen del dataset público `udayl/rocks` y se eligieron porque se ven
típicas de cada roca. Son **solo para pruebas**: vienen de internet y sus derechos no están claros, así que
**hay que reemplazarlas por fotos propias antes de publicar la app**. Además, el modelo vio muchas de esas
fotos al entrenar, así que con ellas acierta más que con fotos nuevas.
