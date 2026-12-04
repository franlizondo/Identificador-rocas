# Preguntas de identificación de campo

> ⚠️ **BORRADOR — DEBE SER REVISADO POR UN GEÓLOGO**, especialmente la tabla de respuestas esperadas.
> Lo redactó una IA con información general. Los valores son orientativos.
>
> | Revisado por | Fecha | Comentarios |
> |--------------|-------|-------------|
> | _(pendiente)_ | | |

## Para qué sirven

Una foto sola no alcanza para identificar una roca: una cuarcita y un mármol, o un granito y un gneis,
pueden verse parecidos. Después de que el modelo muestra las **3 rocas más probables**, la app hace estas
preguntas para **confirmar o descartar** cada una.

Reglas para la app:
- Siempre ofrecer la opción **"No sé / no lo pude probar"**, que no suma ni resta.
- Mostrar al lado de cada pregunta **cómo hacer la prueba**, con un dibujo o foto si se puede.
- Primero las preguntas **más útiles para separar las 3 rocas candidatas** (ver "Qué pregunta hacer primero").

---

## 1. Dureza

**Pregunta:** ¿Con qué se puede rayar la roca?

**Cómo hacerlo:** sobre una **superficie fresca y limpia**, intentá rayar con fuerza. Pasá el dedo después:
si queda un surco, la rayaste; si solo queda una línea de polvo que se borra, fue el objeto el que se gastó.
Probá en varios granos.

| Opción | Dureza Mohs aproximada |
|--------|------------------------|
| A. Se raya con la **uña** | menos de 2,5 |
| B. Se raya con el **cortaplumas** (o un clavo), pero **no con la uña** | 2,5 a 5,5 |
| C. **No** se raya con el cortaplumas y **raya el vidrio** | más de 5,5 |

---

## 2. Reacción al ácido

**Pregunta:** ¿Qué pasa al poner una gota de ácido clorhídrico diluido (10 %, en frío)?

**Cómo hacerlo:** una gota sobre superficie fresca. Mirá con lupa. Si no burbujea, raspá un poco de polvo y probá sobre el polvo.

⚠️ **Seguridad:** usar anteojos de protección, no tocar el ácido, lavar la muestra después. Hacer la prueba con supervisión docente.
Alternativa casera (menos fiable): **vinagre**, que reacciona mucho más lento.

| Opción | Interpretación |
|--------|----------------|
| A. **Burbujea fuerte** enseguida | Calcita abundante (caliza, mármol) |
| B. **Burbujea poco**, o solo sobre el polvo | Dolomita, o cemento calcáreo |
| C. **No burbujea** | Sin carbonatos |

---

## 3. Brillo

**Pregunta:** ¿Cómo refleja la luz la superficie fresca?

**Cómo hacerlo:** mirala al sol o con buena luz, girándola.

| Opción | Ejemplo |
|--------|---------|
| A. **Vítreo** (como vidrio) | Cuarzo; cuarcita; cristales del granito |
| B. **Sedoso o nacarado**, "centellea" al girarla | Micas orientadas; esquisto |
| C. **Mate o terroso** (no brilla) | Arenisca, caliza, basalto y andesita de grano fino |

> Nota: el brillo es una propiedad de los **minerales**; en rocas se usa como aproximación al brillo general.

---

## 4. Color de la raya

**Pregunta:** ¿De qué color es el polvo al frotar la roca sobre porcelana sin esmaltar (el revés de un azulejo)?

**Cómo hacerlo:** frotá con fuerza una punta de la roca sobre la porcelana.

| Opción | Interpretación |
|--------|----------------|
| A. **Blanca o gris clara** | Lo más común en rocas |
| B. **Gris oscura** | Rocas con muchos minerales oscuros |
| C. **Rojiza o castaña** | Óxidos de hierro (hematita), por ejemplo en areniscas rojas |
| D. **No deja raya** (la roca raya la porcelana) | Roca más dura que la porcelana (≈ 6,5) |

> ⚠️ **Pregunta poco decisiva para rocas.** La raya es muy útil para **minerales**, pero en rocas casi siempre
> da blanca/gris o no deja raya. Sugerimos darle **poco peso** o mostrarla como pregunta opcional. _(Confirmar con el geólogo.)_

---

## 5. Tamaño de grano

**Pregunta:** ¿Se ven los granos o cristales que forman la roca?

**Cómo hacerlo:** mirá la superficie fresca a simple vista y con lupa (10×).

| Opción | Tamaño |
|--------|--------|
| A. **Grueso**: cristales grandes, se ven fácil a simple vista | más de 5 mm |
| B. **Medio**: se ven a simple vista, pero chicos | 1 a 5 mm |
| C. **Fino**: hace falta lupa, o se ven granos de arena | menos de 1 mm |
| D. **Muy fino**: no se ven ni con lupa | — |
| E. **Mezcla**: matriz fina con cristales grandes sueltos (porfírica) | — |

---

## 6. (Sugerida, extra) Estructura: bandas o láminas

No estaba en la lista original, pero **es la mejor pregunta para separar granito, gneis y esquisto**. Proponemos sumarla.

**Pregunta:** ¿La roca tiene una orientación?

| Opción | Interpretación |
|--------|----------------|
| A. **Bandas** claras y oscuras alternadas | Gneis |
| B. **Se parte en lajas** o láminas brillantes | Esquisto |
| C. **Capas** de sedimento (estratos) | Arenisca, caliza |
| D. **Agujeritos** (vesículas) | Basalto, a veces andesita |
| E. **Nada**: masiva, sin orientación | Granito, cuarcita, andesita, basalto |

---

## Tabla de respuestas esperadas (para la app)

**✔** = respuesta típica · **~** = posible · **✘** = no es típica (resta confianza) · vacío = no esperable.

| Roca      | Dureza (A/B/C) | Ácido (A/B/C) | Brillo (A/B/C) | Raya (A/B/C/D) | Grano (A/B/C/D/E) | Estructura (A/B/C/D/E) |
|-----------|----------------|---------------|----------------|----------------|-------------------|------------------------|
| Granito   | C✔ | C✔ | A✔ C~ | A~ D✔ | A✔ B✔ | E✔ |
| Gneis     | C✔ | C✔ | A~ B~ C~ | A~ D✔ | A✔ B✔ | A✔ |
| Esquisto  | B✔ C~ | C✔ B~ | B✔ | A✔ B~ | B✔ C✔ | B✔ |
| Cuarcita  | C✔ | C✔ | A✔ | D✔ A~ | B✔ C✔ | E✔ C~ |
| Arenisca  | B~ C✔ | C✔ B~ | C✔ | A✔ C✔ | C✔ B~ | C✔ E~ |
| Caliza    | B✔ | A✔ B~ | C✔ | A✔ | C✔ D✔ | C✔ E✔ |
| Andesita  | C✔ | C✔ | C✔ | A~ B~ D✔ | E✔ D~ | E✔ D~ |
| Basalto   | C✔ | C✔ | C✔ | B~ D✔ | D✔ E~ | E✔ D✔ |
| Cuarzo (mineral) | C✔ | C✔ | A✔ | D✔ A~ | A✔ D✔ | E✔ |

### Cómo podría usarla la app (idea inicial, simple)

1. El modelo da las 3 rocas más probables con su porcentaje.
2. Por cada respuesta: si es **✔** para una roca, se multiplica su puntaje por un factor mayor que 1 (por ejemplo, 1,5);
   si es **~**, se deja casi igual (1,0); si no está en la tabla, se multiplica por un factor chico (por ejemplo, 0,3).
3. Al final se vuelven a calcular los porcentajes para que sumen 100 %.
4. Si después de las preguntas ninguna roca supera, por ejemplo, el 50 %, la app lo dice: *"No estoy seguro: consultá con tu docente"*.

Los factores (1,5 / 1,0 / 0,3) son **a ajustar** probando con muestras reales.

### Qué pregunta hacer primero (para cada confusión típica)

| Si las candidatas son… | Pregunta más útil |
|------------------------|-------------------|
| Caliza vs. cualquier otra | Ácido |
| Cuarzo vs. cuarcita | Grano (el cuarzo no muestra granos: cristales o masa uniforme; la cuarcita, granos soldados de aspecto azucarado) |
| Granito vs. gneis | Estructura (bandas) |
| Gneis vs. esquisto | Brillo y estructura (lajas) |
| Cuarcita vs. arenisca | Dureza y fractura (¿rompe a través de los granos?) |
| Andesita vs. basalto | Color y grano (fenocristales); peso |
| Esquisto vs. cualquier ígnea | Brillo |
