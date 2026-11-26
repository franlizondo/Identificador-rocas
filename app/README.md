# app/ — Aplicación Flutter

Esta carpeta está vacía a propósito: la app se crea en la **próxima sesión**.

Plan resumido:

1. Pantalla de cámara / galería para elegir la foto.
2. Cargar `rocas.tflite` (desde `modelo/exportado/`) y mostrar las 3 rocas más probables con su porcentaje.
3. Preguntas de campo (ver `docs/preguntas_identificacion.md`) para confirmar.
4. Ficha de la roca (ver `docs/fichas_rocas.md`).
5. Todo en español y sin internet. Primero se prueba en Android.

Datos que la app necesita del modelo (están en `modelo/exportado/rocas_info.json`):

- Tamaño de entrada: 224 × 224 píxeles, 3 canales (RGB).
- Valores de los píxeles: números decimales (float32) de **0 a 255**, sin normalizar
  (el modelo ya hace la normalización adentro).
- Salida: 8 probabilidades que suman 1, en el orden de `etiquetas.txt`.
