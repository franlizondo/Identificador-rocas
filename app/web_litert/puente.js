// Puente entre la app Flutter (versión web) y LiteRT.js.
//
// En el celular, el modelo rocas.tflite lo ejecuta la biblioteca tflite_flutter.
// En el navegador eso no existe, así que usamos LiteRT.js (de Google), que
// ejecuta el mismo archivo .tflite con WebAssembly, sin internet.
//
// Este archivo define dos funciones globales que llama la app
// (ver lib/modelo/clasificador_web.dart):
//   rocasCargarModelo(carpetaWasm, rutaModelo) → carga el motor y el modelo.
//   rocasClasificar(Float32Array de 224×224×3) → devuelve las probabilidades.
//
// Se empaqueta con esbuild en web/litert/puente.js (ver preparar.sh).

import { loadLiteRt, loadAndCompile, Tensor } from '@litertjs/core';

let modelo = null;
let cargando = null;

async function cargar(carpetaWasm, rutaModelo) {
  // Sin opciones: LiteRT.js elige solo la versión del motor que soporta el
  // navegador (la "compat" en Safari / iPhone).
  await loadLiteRt(carpetaWasm);
  // 'wasm' = ejecutar en el procesador. Es lo más compatible (iPhone incluido).
  modelo = await loadAndCompile(rutaModelo, { accelerator: 'wasm' });
  return true;
}

window.rocasCargarModelo = (carpetaWasm, rutaModelo) => {
  if (!cargando) {
    cargando = cargar(carpetaWasm, rutaModelo);
    // Cuando el modelo ya cargó, guardamos todo para usar la app sin internet.
    cargando.then(guardarParaUsarSinInternet).catch(() => {});
  }
  return cargando;
};

// Guarda en el celular (Cache Storage, el mismo que usa sw.js) todos los archivos
// de la app: los que ya se descargaron (motor, modelo, letras, etc.) y la lista
// completa de assets (lista_offline.json, que se genera al compilar), así también
// quedan guardadas las fotos de prueba y las fichas aunque todavía no se hayan visto.
async function guardarParaUsarSinInternet() {
  if (!('caches' in window)) return;
  const cache = await caches.open('identificador-rocas-v1');
  const origen = window.location.origin;
  const urls = new Set([new URL('.', document.baseURI).href]);
  for (const recurso of performance.getEntriesByType('resource')) {
    if (recurso.name.startsWith(origen)) urls.add(recurso.name.split('#')[0]);
  }
  try {
    const lista = await (await fetch('lista_offline.json', { cache: 'no-cache' })).json();
    for (const ruta of lista) urls.add(new URL(ruta, document.baseURI).href);
  } catch (e) {
    // Sin lista (por ejemplo, al probar en la computadora): guardamos lo que ya se usó.
  }
  await Promise.all([...urls].map(async (url) => {
    try {
      if (await cache.match(url, { ignoreSearch: true })) return;
      const respuesta = await fetch(url, { cache: 'force-cache' });
      if (respuesta.ok) await cache.put(url, respuesta);
    } catch (e) { /* si un archivo falla, seguimos con los demás */ }
  }));
  console.log(`Modo sin internet listo: ${urls.size} archivos guardados.`);
}

window.rocasClasificar = async (datos) => {
  if (!modelo) throw new Error('El modelo todavía no está cargado.');
  const entrada = new Tensor(datos, [1, 224, 224, 3]);
  let salidas = [];
  try {
    salidas = await modelo.run(entrada);
    // Copiamos el resultado antes de liberar la memoria del tensor.
    return Float32Array.from(salidas[0].toTypedArray());
  } finally {
    // LiteRT.js no libera la memoria solo: hay que borrar los tensores a mano.
    entrada.delete();
    for (const t of salidas) t.delete();
  }
};
