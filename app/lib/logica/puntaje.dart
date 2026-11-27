// Combina lo que dice el modelo (la foto) con las respuestas de campo.
//
// Idea (ver docs/preguntas_identificacion.md):
//   - Se parte del porcentaje que da el modelo para cada roca.
//   - Por cada respuesta, el puntaje de cada roca se multiplica por un factor:
//       respuesta típica → 1,5 · posible → 1,0 · no esperable → 0,3
//     (elevado al "peso" de la pregunta: la raya, por ejemplo, cuenta la mitad).
//   - "No sé" no cambia nada.
//   - Al final se vuelve a repartir todo para que sume 100 %.

import 'dart:math' as math;

import '../datos/datos_rocas.dart';

/// Recalcula las probabilidades usando las respuestas.
/// [respuestas] es un mapa "id de pregunta → id de opción"; una pregunta sin
/// respuesta (o con null) se considera "No sé".
Map<String, double> ajustarConRespuestas({
  required Map<String, double> probabilidades,
  required List<Pregunta> preguntas,
  required Map<String, String?> respuestas,
  required Factores factores,
}) {
  final puntajes = Map<String, double>.of(probabilidades);
  for (final pregunta in preguntas) {
    final respuesta = respuestas[pregunta.id];
    if (respuesta == null) continue;
    for (final roca in puntajes.keys.toList()) {
      final esperado = pregunta.esperado[roca];
      if (esperado == null) continue; // sin datos para esta roca: no cambia
      final double factor;
      if (esperado.tipicas.contains(respuesta)) {
        factor = factores.tipica;
      } else if (esperado.posibles.contains(respuesta)) {
        factor = factores.posible;
      } else {
        factor = factores.noEsperable;
      }
      puntajes[roca] = puntajes[roca]! * math.pow(factor, pregunta.peso);
    }
  }
  return normalizar(puntajes);
}

/// Reparte los puntajes para que sumen 1 (es decir, 100 %).
Map<String, double> normalizar(Map<String, double> puntajes) {
  final total = puntajes.values.fold<double>(0, (a, b) => a + b);
  if (total <= 0) {
    final parejo = 1 / puntajes.length;
    return {for (final roca in puntajes.keys) roca: parejo};
  }
  return {for (final e in puntajes.entries) e.key: e.value / total};
}

/// Devuelve las rocas ordenadas de la más probable a la menos probable.
List<MapEntry<String, double>> ordenar(Map<String, double> probabilidades) {
  final lista = probabilidades.entries.toList();
  lista.sort((a, b) => b.value.compareTo(a.value));
  return lista;
}

/// Ordena las preguntas para hacer primero las que mejor separan a las
/// rocas candidatas (las 3 más probables).
/// Una pregunta "separa" más cuanto más distintas son sus respuestas típicas
/// entre las candidatas. Ante un empate, se respeta el orden original.
List<Pregunta> ordenarPreguntas(List<Pregunta> preguntas, List<String> candidatas) {
  int utilidad(Pregunta p) {
    final distintas = <String>{};
    for (final roca in candidatas) {
      final tipicas = p.esperado[roca]?.tipicas.toList() ?? <String>[];
      tipicas.sort();
      distintas.add(tipicas.join(','));
    }
    return distintas.length;
  }

  final indices = List<int>.generate(preguntas.length, (i) => i);
  indices.sort((a, b) {
    final porUtilidad = utilidad(preguntas[b]).compareTo(utilidad(preguntas[a]));
    return porUtilidad != 0 ? porUtilidad : a.compareTo(b);
  });
  return [for (final i in indices) preguntas[i]];
}
