# datos/ — Cómo conseguir las fotos

> 🚫 **Las fotos NO se suben a este repositorio.** Pesan mucho, y muchas tienen derechos de autor.
> Se guardan en **Google Drive**. En el repositorio solo queda la planilla `etiquetas.csv`.
> (El archivo `.gitignore` ya está configurado para ignorar fotos dentro de `datos/`.)

## 1. Dataset público (lo usa el notebook automáticamente)

**Hugging Face – `udayl/rocks`** (licencia MIT): https://huggingface.co/datasets/udayl/rocks

No hay que descargar nada a mano: el notebook `modelo/entrenamiento.ipynb` lo baja solo.

Lo que encontramos al revisarlo (noviembre 2026):

- Tiene **10.787 fotos** y **98 etiquetas** (junta dos colecciones distintas; la descripción dice "7 clases" pero en realidad son muchas más, incluidos minerales como pirita, oro, malaquita).
- Algunas rocas aparecen **dos veces con distinto nombre** (por ejemplo `Granite` y `granite`). El notebook las une.
- De esas 98 etiquetas, usamos solo las que corresponden a nuestras 8 rocas:

| Nuestra roca | Etiquetas del dataset que usamos | Fotos |
|--------------|----------------------------------|------:|
| granito  | `Granite` (101) + `granite` (113) | 214 (**107** sin repetidas) |
| gneis    | `gneiss` | **37** |
| esquisto | `Schists` | 93 |
| cuarcita | `Quartzite` (477) + `quartzite` (40) | 517 |
| arenisca | `Sandstone` | 370 |
| caliza   | `Limestone` (452) + `Fossiliferous Limestone` (272) + `Oolitic Limestone` (196) + `Dolomitic Limestone` (48) | 968 |
| andesita | `andesite` | **27** |
| basalto  | `Basalt` (180) + `olivine basalt` (81) | 261 |
| cuarzo (mineral) | `quartz` (casi todo cristales de colección y piedras pulidas) | 198 |

Problemas a tener en cuenta:

- **Desbalance**: hay 968 fotos de caliza y solo 27 de andesita. El notebook lo compensa en parte (con "pesos por clase"), pero lo que de verdad lo arregla es **conseguir más fotos** de gneis y andesita.
- Las fotos son de internet, no del NOA, y algunas pueden estar mal etiquetadas o ser muestras pulidas de museo, que se ven distinto a una roca en el campo.

## 2. Fotos propias (la parte más importante para mejorar el modelo)

### Cuántas
- Meta inicial: **al menos 100 fotos por roca**, sobre todo de **gneis y andesita**.
- Mejor muchas muestras distintas con pocas fotos cada una que una sola muestra con muchas fotos.

### Cómo sacar las fotos
- Foto de cerca (la roca ocupa casi toda la imagen), con luz natural, sin flash fuerte.
- **Superficie fresca** (recién partida) y, si se puede, también la superficie meteorizada.
- 3 a 5 fotos por muestra: distintos ángulos, distancias y luz.
- Variar el fondo (no siempre la misma mesa) para que el modelo no aprenda el fondo en lugar de la roca.
- No poner reglas, monedas ni etiquetas en todas las fotos de una misma roca (el modelo podría aprender a reconocer la moneda).
- Solo fotografiar muestras **identificadas por un docente o geólogo** (por ejemplo, la litoteca de la facultad).

### Dónde guardarlas (Google Drive)
Usar esta estructura de carpetas, con los nombres **en minúscula y sin tildes**:

```
Mi unidad/
└── rocas_propias/
    ├── andesita/
    ├── arenisca/
    ├── basalto/
    ├── caliza/
    ├── cuarcita/
    ├── esquisto/
    ├── gneis/
    └── granito/
```

El notebook tiene una opción (`USAR_FOTOS_PROPIAS = True`) para sumar estas fotos al entrenamiento.

### Nombre de los archivos
`<roca>_<número de muestra>_<número de foto>.jpg`, por ejemplo `andesita_m012_03.jpg`
(foto 3 de la muestra 12 de andesita).

## 3. Planilla de etiquetas (`etiquetas.csv`)

Cada foto propia es una fila. Se puede abrir con Google Sheets o Numbers en el iPad.

| Columna | Qué poner | Ejemplo |
|---------|-----------|---------|
| `archivo` | Nombre del archivo | `andesita_m012_03.jpg` |
| `roca` | Una de las 8 clases, en minúscula sin tilde | `andesita` |
| `muestra` | Código de la muestra (todas las fotos de una misma piedra llevan el mismo) | `m012` |
| `superficie` | `fresca` o `meteorizada` | `fresca` |
| `lugar` | Dónde se recolectó | `Quebrada de Humahuaca, Jujuy` |
| `latitud` / `longitud` | Opcional, en grados decimales | `-23.20` / `-65.35` |
| `fecha` | Fecha de la foto (AAAA-MM-DD) | `2026-12-03` |
| `autor` | Quién sacó la foto | `F. L.` |
| `identificada_por` | Docente o geólogo que confirmó la roca | `Dra. X` |
| `licencia` | Permiso de uso de la foto | `CC BY 4.0` |
| `notas` | Lo que quieras aclarar | `fenocristales de plagioclasa` |

> 💡 Importante para después: cuando separemos fotos para entrenar y para evaluar, **todas las
> fotos de una misma muestra tienen que ir al mismo grupo**. Si no, el modelo "hace trampa"
> porque ya vio esa misma piedra. Por eso existe la columna `muestra`.
