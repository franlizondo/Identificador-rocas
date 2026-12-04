// Revisa que las fichas y las preguntas estén completas y coincidan con el modelo.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:identificador_rocas/datos/datos_rocas.dart';
import 'package:identificador_rocas/pantallas/pantalla_inicio.dart';

void main() {
  final datos = DatosRocas.desdeTexto(
    File('assets/datos/fichas.json').readAsStringSync(),
    File('assets/datos/preguntas.json').readAsStringSync(),
  );
  final etiquetas = File('../modelo/exportado/etiquetas.txt')
      .readAsLinesSync()
      .where((l) => l.trim().isNotEmpty)
      .toList();

  test('hay una ficha por cada roca del modelo', () {
    expect(etiquetas, hasLength(9)); // 8 rocas + el cuarzo
    expect(datos.fichas.keys.toSet(), etiquetas.toSet());
  });

  test('el cuarzo está marcado como mineral y las rocas no', () {
    expect(datos.fichas['cuarzo']!.esMineral, isTrue);
    expect(datos.fichas.values.where((f) => f.esMineral).map((f) => f.id), ['cuarzo']);
  });

  test('cada ficha tiene su contenido', () {
    for (final ficha in datos.fichas.values) {
      expect(ficha.nombre, isNotEmpty, reason: ficha.id);
      expect(ficha.tipo, isNotEmpty, reason: ficha.id);
      expect(ficha.formacion, isNotEmpty, reason: ficha.id);
      expect(ficha.minerales, isNotEmpty, reason: ficha.id);
      expect(ficha.reconocimiento, isNotEmpty, reason: ficha.id);
    }
  });

  test('cada pregunta tiene respuestas esperadas válidas para todas las clases', () {
    expect(datos.preguntas.map((p) => p.id),
        containsAll(['dureza', 'acido', 'brillo', 'raya', 'grano', 'estructura']));
    for (final p in datos.preguntas) {
      final ids = p.opciones.map((o) => o.id).toSet();
      expect(p.esperado.keys.toSet(), etiquetas.toSet(), reason: p.id);
      p.esperado.forEach((roca, e) {
        expect(ids.containsAll(e.tipicas), isTrue, reason: '${p.id}/$roca');
        expect(ids.containsAll(e.posibles), isTrue, reason: '${p.id}/$roca');
        expect(e.tipicas.intersection(e.posibles), isEmpty, reason: '${p.id}/$roca');
      });
    }
  });

  test('las fotos de ejemplo y de prueba existen y son de rocas conocidas', () {
    for (final roca in rocasDeEjemplo) {
      expect(File('assets/ejemplos/$roca.jpg').existsSync(), isTrue, reason: roca);
    }
    expect(fotosDePrueba, hasLength(18));
    for (final (archivo, roca) in fotosDePrueba) {
      expect(File('assets/pruebas/$archivo').existsSync(), isTrue, reason: archivo);
      expect(etiquetas, contains(roca), reason: archivo);
    }
    // Dos fotos de prueba por roca.
    for (final roca in etiquetas) {
      expect(fotosDePrueba.where((f) => f.$2 == roca), hasLength(2), reason: roca);
    }
  });
}
