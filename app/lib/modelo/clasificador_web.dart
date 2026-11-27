// Versión para NAVEGADOR (versión web): ejecuta rocas.tflite con LiteRT.js.
// El código JavaScript que habla con LiteRT.js está en web_litert/puente.js.
// La versión para celular está en clasificador_movil.dart.

import 'dart:js_interop';

import 'package:flutter/services.dart';

import 'preprocesamiento.dart';

// Funciones definidas en web/litert/puente.js.
@JS('rocasCargarModelo')
external JSPromise<JSBoolean> _cargarModelo(JSString carpetaWasm, JSString rutaModelo);

@JS('rocasClasificar')
external JSPromise<JSFloat32Array> _clasificar(JSFloat32Array datos);

class Clasificador {
  Clasificador._(this.etiquetas);

  /// Nombres de las rocas, en el mismo orden que las salidas del modelo.
  final List<String> etiquetas;

  /// Carga LiteRT.js y el modelo. Las rutas son relativas a la página
  /// (Flutter web sirve los assets en "assets/assets/...").
  static Future<Clasificador> cargar() async {
    await _cargarModelo('litert/'.toJS, 'assets/assets/modelo/rocas.tflite'.toJS).toDart;
    final texto = await rootBundle.loadString('assets/modelo/etiquetas.txt');
    final etiquetas = texto
        .split('\n')
        .map((linea) => linea.trim())
        .where((linea) => linea.isNotEmpty)
        .toList();
    return Clasificador._(etiquetas);
  }

  /// Analiza una foto y devuelve "roca → probabilidad" (las probabilidades suman 1).
  Future<Map<String, double>> clasificar(Uint8List bytesFoto) async {
    // En el navegador no hay otro hilo disponible: se prepara la foto acá mismo.
    final entrada = prepararFoto(bytesFoto);
    final salida = (await _clasificar(entrada.toJS).toDart).toDart;
    return {
      for (var i = 0; i < etiquetas.length; i++) etiquetas[i]: salida[i].toDouble(),
    };
  }

  void cerrar() {}
}
