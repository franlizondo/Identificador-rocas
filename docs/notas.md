# Notas del proyecto

Registro de decisiones, resultados y cosas aprendidas. Agregá lo nuevo arriba de todo.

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
