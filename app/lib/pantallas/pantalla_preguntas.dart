// Preguntas de campo para confirmar la roca (dureza, ácido, brillo, etc.).
// Abajo se ve en vivo cómo cambia la roca más probable con cada respuesta.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../datos/datos_rocas.dart';
import '../logica/puntaje.dart';
import 'pantalla_resultado.dart';

class PantallaPreguntas extends StatefulWidget {
  const PantallaPreguntas({
    super.key,
    required this.foto,
    required this.probabilidadesFoto,
    required this.datos,
    this.rocaDeEjemplo,
  });

  final Uint8List foto;
  final Map<String, double> probabilidadesFoto;
  final DatosRocas datos;
  final String? rocaDeEjemplo;

  @override
  State<PantallaPreguntas> createState() => _PantallaPreguntasState();
}

class _PantallaPreguntasState extends State<PantallaPreguntas> {
  /// id de pregunta → id de opción elegida (null = "No sé").
  final Map<String, String?> _respuestas = {};
  late final List<Pregunta> _preguntas;

  @override
  void initState() {
    super.initState();
    // Primero las preguntas que mejor separan a las 3 rocas candidatas.
    final candidatas = ordenar(widget.probabilidadesFoto).take(3).map((e) => e.key).toList();
    _preguntas = ordenarPreguntas(widget.datos.preguntas, candidatas);
  }

  Map<String, double> get _ajustadas => ajustarConRespuestas(
        probabilidades: widget.probabilidadesFoto,
        preguntas: widget.datos.preguntas,
        respuestas: _respuestas,
        factores: widget.datos.factores,
      );

  int get _cantidadRespondidas => _respuestas.values.where((r) => r != null).length;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final primera = ordenar(_ajustadas).first;

    return Scaffold(
      appBar: AppBar(title: const Text('Preguntas de campo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          Text('Respondé las que puedas. Si no pudiste hacer una prueba, elegí "No sé".',
              style: tema.textTheme.bodyLarge),
          const SizedBox(height: 8),
          for (final pregunta in _preguntas) _tarjetaPregunta(context, pregunta),
        ],
      ),
      bottomSheet: Material(
        elevation: 8,
        color: tema.colorScheme.surfaceContainerHigh,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Ahora: ${widget.datos.nombre(primera.key)} ${(primera.value * 100).round()} %',
                    style: tema.textTheme.titleMedium,
                  ),
                ),
                FilledButton(
                  key: const Key('boton_ver_resultado'),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PantallaResultado(
                      foto: widget.foto,
                      probabilidades: _ajustadas,
                      probabilidadesFoto: widget.probabilidadesFoto,
                      cantidadRespuestas: _cantidadRespondidas,
                      datos: widget.datos,
                      rocaDeEjemplo: widget.rocaDeEjemplo,
                    ),
                  )),
                  child: const Text('Ver resultado'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjetaPregunta(BuildContext context, Pregunta pregunta) {
    final tema = Theme.of(context);
    final elegida = _respuestas[pregunta.id];

    Widget opcion(String? id, String texto) {
      final marcada = elegida == id;
      return ListTile(
        key: Key('opcion_${pregunta.id}_${id ?? 'no_se'}'),
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Icon(marcada ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: marcada ? tema.colorScheme.primary : null),
        title: Text(texto),
        onTap: () => setState(() => _respuestas[pregunta.id] = id),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pregunta.titulo, style: tema.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(pregunta.pregunta, style: tema.textTheme.bodyLarge),
            ExpansionTile(
              title: const Text('¿Cómo hago la prueba?'),
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              expandedAlignment: Alignment.centerLeft,
              children: [Text(pregunta.ayuda)],
            ),
            for (final o in pregunta.opciones) opcion(o.id, o.texto),
            opcion(null, 'No sé / no lo pude probar'),
          ],
        ),
      ),
    );
  }
}
