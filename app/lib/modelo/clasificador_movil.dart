// Versión para CELULAR (Android / iPhone): carga el modelo TensorFlow Lite
// (assets/modelo/rocas.tflite) con tflite_flutter. Todo funciona sin internet.
// La versión para navegador está en clasificador_web.dart.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'preprocesamiento.dart';

class Clasificador {
  Clasificador._(this._interprete, this.etiquetas);

  final Interpreter _interprete;

  /// Nombres de las rocas, en el mismo orden que las salidas del modelo.
  final List<String> etiquetas;

  /// Lee el modelo y las etiquetas desde los assets de la app.
  static Future<Clasificador> cargar() async {
    final interprete = await Interpreter.fromAsset('assets/modelo/rocas.tflite');
    final texto = await rootBundle.loadString('assets/modelo/etiquetas.txt');
    final etiquetas = texto
        .split('\n')
        .map((linea) => linea.trim())
        .where((linea) => linea.isNotEmpty)
        .toList();
    return Clasificador._(interprete, etiquetas);
  }

  /// Analiza una foto y devuelve "roca → probabilidad" (las probabilidades suman 1).
  Future<Map<String, double>> clasificar(Uint8List bytesFoto) async {
    // Preparar la foto lleva unos cientos de milisegundos: lo hacemos en otro
    // hilo ("isolate") para que la pantalla no se congele.
    final entrada = await compute(prepararFoto, bytesFoto);

    final salida = [List<double>.filled(etiquetas.length, 0)];
    // Le pasamos los bytes directamente: es mucho más rápido que una lista de listas.
    _interprete.run(entrada.buffer, salida);

    return {
      for (var i = 0; i < etiquetas.length; i++) etiquetas[i]: salida[0][i],
    };
  }

  void cerrar() => _interprete.close();
}
