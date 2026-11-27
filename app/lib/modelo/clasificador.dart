// Elige automáticamente la versión del clasificador según dónde corre la app:
//   - En el celular (Android / iPhone): clasificador_movil.dart (tflite_flutter).
//   - En el navegador (versión web):    clasificador_web.dart (LiteRT.js).
// Las dos tienen la misma clase Clasificador, así que el resto de la app no cambia.
export 'clasificador_movil.dart' if (dart.library.js_interop) 'clasificador_web.dart';
