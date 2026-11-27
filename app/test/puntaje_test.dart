// Revisa la cuenta que combina la foto con las respuestas de campo.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:identificador_rocas/datos/datos_rocas.dart';
import 'package:identificador_rocas/logica/puntaje.dart';

void main() {
  final datos = DatosRocas.desdeTexto(
    File('assets/datos/fichas.json').readAsStringSync(),
    File('assets/datos/preguntas.json').readAsStringSync(),
  );
  // Un caso típico: la foto duda entre cuarcita, caliza y arenisca.
  const foto = {
    'andesita': 0.02, 'arenisca': 0.25, 'basalto': 0.02, 'caliza': 0.30,
    'cuarcita': 0.35, 'esquisto': 0.02, 'gneis': 0.02, 'granito': 0.02,
  };

  Map<String, double> ajustar(Map<String, String?> respuestas) => ajustarConRespuestas(
        probabilidades: foto,
        preguntas: datos.preguntas,
        respuestas: respuestas,
        factores: datos.factores,
      );

  test('sin respuestas, quedan los porcentajes de la foto', () {
    final r = ajustar({});
    foto.forEach((roca, p) => expect(r[roca], closeTo(p, 1e-9)));
  });

  test('"No sé" no cambia nada', () {
    final r = ajustar({'acido': null, 'dureza': null});
    foto.forEach((roca, p) => expect(r[roca], closeTo(p, 1e-9)));
  });

  test('los porcentajes siempre suman 100 %', () {
    final r = ajustar({'acido': 'C', 'dureza': 'A', 'brillo': 'B'});
    expect(r.values.reduce((a, b) => a + b), closeTo(1, 1e-9));
  });

  test('si burbujea fuerte con ácido, gana la caliza', () {
    expect(ordenar(ajustar({'acido': 'A'})).first.key, 'caliza');
  });

  test('si no burbujea y raya el vidrio, gana la cuarcita y baja la caliza', () {
    final r = ajustar({'acido': 'C', 'dureza': 'C'});
    expect(ordenar(r).first.key, 'cuarcita');
    expect(r['caliza']!, lessThan(0.05));
  });

  test('la raya cuenta menos que las demás preguntas', () {
    final conRaya = ajustar({'raya': 'B'}); // gris oscura: no esperable en cuarcita
    final conAcido = ajustar({'acido': 'A'}); // burbujea: no esperable en cuarcita
    expect(conRaya['cuarcita']!, greaterThan(conAcido['cuarcita']!));
  });

  test('primero se pregunta lo que mejor separa a las candidatas', () {
    final orden = ordenarPreguntas(datos.preguntas, ['granito', 'gneis', 'esquisto']);
    // Para separar granito, gneis y esquisto, la estructura (bandas/lajas) es lo mejor.
    expect(orden.first.id, 'estructura');
    expect(orden, hasLength(datos.preguntas.length));
  });
}
