// Prepara una foto para el modelo, igual que se prepararon las fotos en el
// entrenamiento (ver modelo/entrenamiento.ipynb):
//   1. Se corrige la rotación (las fotos del celular guardan la rotación aparte).
//   2. Si es grande, se achica a 512 píxeles como máximo (el notebook hacía lo mismo).
//   3. Se lleva a 224 × 224 píxeles con interpolación bilineal (sin recortar).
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

  // 3) A 224 × 224 con interpolación bilineal, como image_dataset_from_directory.
  final chica = img.copyResize(
    foto,
    width: tamanioEntrada,
    height: tamanioEntrada,
    interpolation: img.Interpolation.linear,
  );

  // 4) Fila por fila, píxel por píxel: rojo, verde, azul.
  final datos = Float32List(tamanioEntrada * tamanioEntrada * 3);
  var i = 0;
  for (var y = 0; y < tamanioEntrada; y++) {
    for (var x = 0; x < tamanioEntrada; x++) {
      final pixel = chica.getPixel(x, y);
      datos[i++] = pixel.r.toDouble();
      datos[i++] = pixel.g.toDouble();
      datos[i++] = pixel.b.toDouble();
    }
  }
  return datos;
}
