// Arranque de la versión web (reemplaza al que genera Flutter).
// Diferencia: NO registra el "service worker" de Flutter (está obsoleto y se
// borra a sí mismo, lo que también borraría el nuestro, web/sw.js, que es el
// que permite usar la app sin internet).
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load();
