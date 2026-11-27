// Muestra las rocas más probables con su porcentaje.
// Se usa dos veces: con el resultado de la foto sola, y después de las preguntas.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../datos/datos_rocas.dart';
import '../logica/puntaje.dart';
import 'pantalla_ficha.dart';
import 'pantalla_preguntas.dart';

/// Si la roca más probable queda por debajo de este valor, avisamos que no es seguro.
const double umbralConfianza = 0.5;

class PantallaResultado extends StatelessWidget {
  const PantallaResultado({
    super.key,
    required this.foto,
    required this.probabilidades,
    required this.datos,
    this.probabilidadesFoto,
    this.cantidadRespuestas = 0,
    this.rocaDeEjemplo,
  });

  final Uint8List foto;

  /// Las probabilidades a mostrar (de la foto sola, o ajustadas con las respuestas).
  final Map<String, double> probabilidades;
  final DatosRocas datos;

  /// Si no es null, esta pantalla muestra el resultado DESPUÉS de las preguntas,
  /// y estas son las probabilidades originales de la foto.
  final Map<String, double>? probabilidadesFoto;
  final int cantidadRespuestas;

  /// Si la foto es una foto de ejemplo, qué roca es en realidad (para comparar).
  final String? rocaDeEjemplo;

  bool get _esFinal => probabilidadesFoto != null;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final ordenadas = ordenar(probabilidades);
    final top3 = ordenadas.take(3).toList();
    final resto = ordenadas.skip(3).toList();
    final seguro = ordenadas.first.value >= umbralConfianza;

    return Scaffold(
      appBar: AppBar(title: Text(_esFinal ? 'Resultado final' : 'Resultado de la foto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(foto, height: 220, fit: BoxFit.cover),
          ),
          if (rocaDeEjemplo != null) ...[
            const SizedBox(height: 8),
            _Respuesta(rocaReal: rocaDeEjemplo!, ordenadas: ordenadas, datos: datos),
          ],
          const SizedBox(height: 16),
          Text(
            _esFinal
                ? 'Con la foto y tus $cantidadRespuestas respuestas, las rocas más probables son:'
                : 'Según la foto, las 3 rocas más probables son:',
            style: tema.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < top3.length; i++)
            _FilaRoca(
              puesto: i + 1,
              roca: top3[i].key,
              probabilidad: top3[i].value,
              probabilidadFoto: probabilidadesFoto?[top3[i].key],
              datos: datos,
            ),
          if (!seguro)
            Card(
              color: tema.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _esFinal
                      ? 'No estoy seguro: ninguna roca supera el 50 %. Consultá con tu docente.'
                      : 'No estoy seguro: ninguna roca supera el 50 %. Respondé las preguntas de campo para confirmar.',
                ),
              ),
            ),
          ExpansionTile(
            title: const Text('Ver las otras rocas'),
            tilePadding: EdgeInsets.zero,
            children: [
              for (final e in resto)
                _FilaRoca(roca: e.key, probabilidad: e.value, datos: datos,
                    probabilidadFoto: probabilidadesFoto?[e.key]),
            ],
          ),
          const SizedBox(height: 16),
          if (!_esFinal)
            FilledButton.icon(
              key: const Key('boton_preguntas'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => PantallaPreguntas(
                  foto: foto,
                  probabilidadesFoto: probabilidades,
                  datos: datos,
                  rocaDeEjemplo: rocaDeEjemplo,
                ),
              )),
              icon: const Icon(Icons.quiz),
              label: const Text('Confirmar con preguntas de campo'),
            )
          else
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).popUntil((ruta) => ruta.isFirst),
              icon: const Icon(Icons.home),
              label: const Text('Analizar otra roca'),
            ),
          const SizedBox(height: 8),
          Text('Tocá una roca para ver su ficha.', style: tema.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Para fotos de ejemplo o de prueba: dice qué roca es y si la app acertó.
class _Respuesta extends StatelessWidget {
  const _Respuesta({required this.rocaReal, required this.ordenadas, required this.datos});

  final String rocaReal;
  final List<MapEntry<String, double>> ordenadas;
  final DatosRocas datos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final puesto = ordenadas.indexWhere((e) => e.key == rocaReal) + 1;
    final nombre = datos.nombre(rocaReal).toLowerCase();
    // Usamos íconos y no emojis: así se ven bien también en la versión web sin internet.
    final String mensaje;
    final IconData icono;
    final Color color;
    if (puesto == 1) {
      mensaje = 'Esta foto es de $nombre: la app acertó.';
      icono = Icons.check_circle;
      color = Colors.green.shade700;
    } else if (puesto <= 3) {
      mensaje = 'Esta foto es de $nombre: quedó en el puesto $puesto.';
      icono = Icons.adjust;
      color = Colors.amber.shade800;
    } else {
      mensaje = 'Esta foto es de $nombre: quedó fuera de las 3 primeras (puesto $puesto).';
      icono = Icons.cancel;
      color = Colors.red.shade700;
    }
    return Card(
      key: const Key('respuesta_real'),
      color: tema.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icono, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(mensaje)),
          ],
        ),
      ),
    );
  }
}

class _FilaRoca extends StatelessWidget {
  const _FilaRoca({
    required this.roca,
    required this.probabilidad,
    required this.datos,
    this.puesto,
    this.probabilidadFoto,
  });

  final String roca;
  final double probabilidad;
  final DatosRocas datos;
  final int? puesto;
  final double? probabilidadFoto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final porcentaje = (probabilidad * 100).round();
    return Card(
      child: InkWell(
        key: Key('roca_$roca'),
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          final ficha = datos.fichas[roca];
          if (ficha == null) return;
          Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => PantallaFicha(ficha: ficha, aviso: datos.avisoFichas),
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (puesto != null)
                    Text('$puesto. ', style: tema.textTheme.titleLarge),
                  Expanded(
                    child: Text(datos.nombre(roca), style: tema.textTheme.titleLarge),
                  ),
                  Text('$porcentaje %', style: tema.textTheme.titleLarge),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: probabilidad,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              if (probabilidadFoto != null) ...[
                const SizedBox(height: 4),
                Text('Solo con la foto: ${(probabilidadFoto! * 100).round()} %',
                    style: tema.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
