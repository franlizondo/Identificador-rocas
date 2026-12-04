// Prepara una foto para el modelo, igual que se prepararon las fotos en el
// entrenamiento (ver modelo/entrenamiento.ipynb):
//   1. Se corrige la rotación (las fotos del celular guardan la rotación aparte).
//   2. Si es grande, se achica a 512 píxeles como máximo (el notebook hacía lo mismo).
//   3. Se lleva a 224 × 224 píxeles con interpolación bilineal (sin recortar),
//      calculada igual que TensorFlow.
//   4. Se arma una lista de 224 × 224 × 3 números con valores de 0 a 255 (RGB).
// El modelo hace la normalización adentro, así que acá NO se divide por 255.

import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Tamaño de la foto que espera el modelo (ver modelo/exportado/rocas_info.json).
const int tamanioEntrada = 224;

/// Tamaño máximo intermedio, igual al usado en el notebook al guardar las fotos.
const int tamanioIntermedio = 512;

/// Convierte los bytes de una foto (JPG, PNG, etc.) en la entrada del modelo.
/// Lanza [FormatException] si los bytes no son una imagen válida.
Float32List prepararFoto(Uint8List bytes) {
  final decodificada = img.decodeImage(bytes);
  if (decodificada == null) {
    throw const FormatException('No se pudo leer la imagen.');
  }

  // 1) Rotación y formato RGB de 8 bits (por si viene en blanco y negro o con transparencia).
  var foto = img.bakeOrientation(decodificada);
  foto = foto.convert(format: img.Format.uint8, numChannels: 3);

  // 2) Achicar fotos grandes promediando píxeles (como hace la biblioteca PIL en el notebook).
  final ladoMayor = foto.width > foto.height ? foto.width : foto.height;
  if (ladoMayor > tamanioIntermedio) {
    final escala = tamanioIntermedio / ladoMayor;
    foto = img.copyResize(
      foto,
      width: (foto.width * escala).round(),
      height: (foto.height * escala).round(),
      interpolation: img.Interpolation.average,
    );
  }

  // 3) y 4) A 224 × 224 con interpolación bilineal, EXACTAMENTE como TensorFlow
  // (tf.image.resize, que usa image_dataset_from_directory en el entrenamiento):
  // "centros de píxel" en +0,5 y sin suavizado. Así el modelo ve las fotos igual
  // que cuando aprendió. El resultado: 224 × 224 × 3 números (rojo, verde, azul).
  return _redimensionarComoTensorFlow(foto, tamanioEntrada, tamanioEntrada);
}

Float32List _redimensionarComoTensorFlow(img.Image foto, int ancho, int alto) {
  final escalaX = foto.width / ancho;
  final escalaY = foto.height / alto;
  final datos = Float32List(ancho * alto * 3);
  var i = 0;
  for (var y = 0; y < alto; y++) {
    // Posición del centro de este píxel en la foto original.
    final fy = ((y + 0.5) * escalaY - 0.5).clamp(0.0, foto.height - 1.0);
    final y0 = fy.floor();
    final y1 = y0 + 1 < foto.height ? y0 + 1 : y0;
    final dy = fy - y0;
    for (var x = 0; x < ancho; x++) {
      final fx = ((x + 0.5) * escalaX - 0.5).clamp(0.0, foto.width - 1.0);
      final x0 = fx.floor();
      final x1 = x0 + 1 < foto.width ? x0 + 1 : x0;
      final dx = fx - x0;
      // Mezcla de los 4 píxeles vecinos, según qué tan cerca está de cada uno.
      final p00 = foto.getPixel(x0, y0), p10 = foto.getPixel(x1, y0);
      final p01 = foto.getPixel(x0, y1), p11 = foto.getPixel(x1, y1);
      double mezclar(num a, num b, num c, num d) =>
          (a * (1 - dx) + b * dx) * (1 - dy) + (c * (1 - dx) + d * dx) * dy;
      datos[i++] = mezclar(p00.r, p10.r, p01.r, p11.r);
      datos[i++] = mezclar(p00.g, p10.g, p01.g, p11.g);
      datos[i++] = mezclar(p00.b, p10.b, p01.b, p11.b);
    }
  }
  return datos;
}
