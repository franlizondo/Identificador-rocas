// "Service worker" de la versión web: permite usar la app SIN INTERNET después
// de abrirla una vez.
//
// Estrategia para cada archivo de la app:
//   - Con internet: se pide a la red (así siempre llega la versión más nueva)
//     y se guarda una copia.
//   - Sin internet, o si la red tarda más de 4 segundos y ya hay una copia:
//     se usa la copia guardada.
// La página (web/litert/puente.js) además guarda de una vez todos los archivos
// que necesita la app, apenas termina de cargar el modelo.

const CACHE = 'identificador-rocas-v1';
const ESPERA_MAXIMA_MS = 4000;

self.addEventListener('install', () => self.skipWaiting());

self.addEventListener('activate', (evento) => {
  evento.waitUntil(
    caches.keys()
      .then((nombres) => Promise.all(
        nombres.filter((n) => n !== CACHE).map((n) => caches.delete(n))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (evento) => {
  const pedido = evento.request;
  if (pedido.method !== 'GET' || new URL(pedido.url).origin !== self.location.origin) {
    return; // solo manejamos archivos propios de la app
  }
  evento.respondWith(redPrimeroConCopia(pedido));
});

async function redPrimeroConCopia(pedido) {
  const cache = await caches.open(CACHE);
  const copia = await cache.match(pedido, { ignoreSearch: true });

  const desdeLaRed = fetch(pedido).then((respuesta) => {
    if (respuesta.ok && respuesta.type === 'basic') {
      cache.put(pedido, respuesta.clone());
    }
    return respuesta;
  });

  if (!copia) return desdeLaRed; // no hay copia: hay que esperar a la red

  // Hay copia: usamos la red si responde rápido; si no (o si falla), la copia.
  const tiempoAgotado = new Promise((resolver) => setTimeout(() => resolver(copia), ESPERA_MAXIMA_MS));
  return Promise.race([desdeLaRed.catch(() => copia), tiempoAgotado]);
}
