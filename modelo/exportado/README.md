# modelo/exportado/

Acá van los archivos que genera el notebook al final del entrenamiento:

| Archivo | Qué es |
|---------|--------|
| `rocas.tflite` | El modelo para la app (TensorFlow Lite, unos 3 MB) |
| `etiquetas.txt` | Los nombres de las 8 rocas, en el mismo orden que las salidas del modelo |
| `rocas_info.json` | Datos técnicos: tamaño de imagen, rango de píxeles, precisión obtenida, fecha |

Para subirlos desde el iPad: en github.com entrá a esta carpeta → **Add file** → **Upload files**.
