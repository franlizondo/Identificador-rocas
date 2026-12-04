// Lee las fichas y las preguntas desde los archivos JSON de assets/datos/.
// Estos archivos se escriben a partir de docs/fichas_rocas.md y
// docs/preguntas_identificacion.md: si cambia uno, hay que actualizar el otro.

import 'dart:convert';

import 'package:flutter/services.dart';

/// La ficha de una roca, tal como se muestra en la pantalla de ficha.
class Ficha {
  const Ficha({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.formacion,
    required this.minerales,
    required this.reconocimiento,
    required this.confusiones,
    required this.noa,
    this.esMineral = false,
  });

  final String id; // nombre interno, igual que en etiquetas.txt (por ejemplo "granito")
  final String nombre; // nombre para mostrar (por ejemplo "Granito")
  final String tipo;
  final String formacion;
  final List<String> minerales;
  final List<String> reconocimiento;
  final String confusiones;
  final String noa;

  /// true para el cuarzo: es un mineral, no una roca (cambian algunos títulos de la ficha).
  final bool esMineral;

  factory Ficha.desdeJson(String id, Map<String, dynamic> json) => Ficha(
        id: id,
        nombre: json['nombre'] as String,
        tipo: json['tipo'] as String,
        formacion: json['formacion'] as String,
        minerales: List<String>.from(json['minerales'] as List),
        reconocimiento: List<String>.from(json['reconocimiento'] as List),
        confusiones: json['confusiones'] as String,
        noa: json['noa'] as String,
        esMineral: json['es_mineral'] as bool? ?? false,
      );
}

/// Una opción de respuesta de una pregunta de campo (por ejemplo "A: Burbujea fuerte").
class Opcion {
  const Opcion({required this.id, required this.texto});

  final String id;
  final String texto;
}

/// Qué respuestas son típicas o posibles para una roca en una pregunta.
/// Cualquier otra respuesta cuenta como "no esperable".
class RespuestaEsperada {
  const RespuestaEsperada({required this.tipicas, required this.posibles});

  final Set<String> tipicas;
  final Set<String> posibles;
}

/// Una pregunta de campo: dureza, ácido, brillo, etc.
class Pregunta {
  const Pregunta({
    required this.id,
    required this.titulo,
    required this.pregunta,
    required this.ayuda,
    required this.peso,
    required this.opciones,
    required this.esperado,
  });

  final String id;
  final String titulo;
  final String pregunta;
  final String ayuda; // cómo hacer la prueba
  final double peso; // 1.0 = normal; menos de 1 = cuenta menos (por ejemplo, la raya)
  final List<Opcion> opciones;
  final Map<String, RespuestaEsperada> esperado; // roca → respuestas esperadas

  factory Pregunta.desdeJson(Map<String, dynamic> json) {
    final esperado = <String, RespuestaEsperada>{};
    (json['esperado'] as Map<String, dynamic>).forEach((roca, valor) {
      final mapa = valor as Map<String, dynamic>;
      esperado[roca] = RespuestaEsperada(
        tipicas: Set<String>.from(mapa['tipica'] as List),
        posibles: Set<String>.from(mapa['posible'] as List),
      );
    });
    return Pregunta(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      pregunta: json['pregunta'] as String,
      ayuda: json['ayuda'] as String,
      peso: (json['peso'] as num).toDouble(),
      opciones: [
        for (final o in json['opciones'] as List)
          Opcion(id: o['id'] as String, texto: o['texto'] as String),
      ],
      esperado: esperado,
    );
  }
}

/// Cuánto sube o baja el puntaje de una roca según la respuesta.
class Factores {
  const Factores({
    required this.tipica,
    required this.posible,
    required this.noEsperable,
  });

  final double tipica;
  final double posible;
  final double noEsperable;

  factory Factores.desdeJson(Map<String, dynamic> json) => Factores(
        tipica: (json['tipica'] as num).toDouble(),
        posible: (json['posible'] as num).toDouble(),
        noEsperable: (json['no_esperable'] as num).toDouble(),
      );
}

/// Todo el contenido geológico de la app, ya leído.
class DatosRocas {
  const DatosRocas({
    required this.fichas,
    required this.preguntas,
    required this.factores,
    required this.avisoFichas,
  });

  final Map<String, Ficha> fichas;
  final List<Pregunta> preguntas;
  final Factores factores;
  final String avisoFichas;

  /// Arma los datos a partir del texto de los dos archivos JSON.
  factory DatosRocas.desdeTexto(String textoFichas, String textoPreguntas) {
    final jsonFichas = jsonDecode(textoFichas) as Map<String, dynamic>;
    final jsonPreguntas = jsonDecode(textoPreguntas) as Map<String, dynamic>;
    final fichas = <String, Ficha>{};
    (jsonFichas['rocas'] as Map<String, dynamic>).forEach((id, valor) {
      fichas[id] = Ficha.desdeJson(id, valor as Map<String, dynamic>);
    });
    return DatosRocas(
      fichas: fichas,
      preguntas: [
        for (final p in jsonPreguntas['preguntas'] as List)
          Pregunta.desdeJson(p as Map<String, dynamic>),
      ],
      factores: Factores.desdeJson(jsonPreguntas['factores'] as Map<String, dynamic>),
      avisoFichas: jsonFichas['aviso'] as String,
    );
  }

  /// Lee los archivos desde los assets de la app.
  static Future<DatosRocas> cargar([AssetBundle? bundle]) async {
    final origen = bundle ?? rootBundle;
    return DatosRocas.desdeTexto(
      await origen.loadString('assets/datos/fichas.json'),
      await origen.loadString('assets/datos/preguntas.json'),
    );
  }

  /// Nombre para mostrar de una roca ("granito" → "Granito").
  String nombre(String id) => fichas[id]?.nombre ?? id;
}
