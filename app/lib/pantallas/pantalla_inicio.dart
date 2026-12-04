// Pantalla de inicio: elegir la foto (cámara, galería o una foto de ejemplo).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../datos/datos_rocas.dart';
import '../modelo/clasificador.dart';
import 'pantalla_resultado.dart';

/// Fotos de ejemplo que vienen con la app (`assets/ejemplos/<roca>.jpg`).
/// Sirven para probar la app sin cámara (por ejemplo, en un emulador).
const List<String> rocasDeEjemplo = [
  'andesita', 'arenisca', 'basalto', 'caliza', 'cuarcita',
  'cuarzo', 'esquisto', 'gneis', 'granito',
];

/// Fotos para el "examen a ciegas" (`assets/pruebas/`): en la pantalla no se dice
/// qué roca es; la respuesta aparece recién en el resultado.
/// Salen del grupo de PRUEBA del entrenamiento: el modelo nunca las vio al aprender,
/// así que sirven para ver cómo le va con fotos nuevas (2 por clase).
const List<(String, String)> fotosDePrueba = [
  ('prueba_01.jpg', 'arenisca'),
  ('prueba_02.jpg', 'cuarcita'),
  ('prueba_03.jpg', 'caliza'),
  ('prueba_04.jpg', 'granito'),
  ('prueba_05.jpg', 'esquisto'),
  ('prueba_06.jpg', 'basalto'),
  ('prueba_07.jpg', 'esquisto'),
  ('prueba_08.jpg', 'andesita'),
  ('prueba_09.jpg', 'caliza'),
  ('prueba_10.jpg', 'granito'),
  ('prueba_11.jpg', 'basalto'),
  ('prueba_12.jpg', 'andesita'),
  ('prueba_13.jpg', 'cuarzo'),
  ('prueba_14.jpg', 'gneis'),
  ('prueba_15.jpg', 'arenisca'),
  ('prueba_16.jpg', 'cuarcita'),
  ('prueba_17.jpg', 'cuarzo'),
  ('prueba_18.jpg', 'gneis'),
];

class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  late final Future<(Clasificador, DatosRocas)> _carga = _cargarTodo();
  bool _analizando = false;

  static Future<(Clasificador, DatosRocas)> _cargarTodo() async {
    final clasificador = await Clasificador.cargar();
    final datos = await DatosRocas.cargar();
    return (clasificador, datos);
  }

  /// Saca una foto o la elige de la galería.
  Future<void> _elegirFoto(ImageSource origen, Clasificador c, DatosRocas d) async {
    try {
      final archivo = await ImagePicker().pickImage(
        source: origen,
        maxWidth: 1024, // no hace falta más: el modelo usa 224 × 224
        maxHeight: 1024,
        imageQuality: 90,
      );
      if (archivo == null) return; // el usuario canceló
      await _analizar(await archivo.readAsBytes(), c, d);
    } catch (error) {
      _mostrarError(origen == ImageSource.camera
          ? 'No se pudo abrir la cámara. Probá con la galería o con una foto de ejemplo.'
          : 'No se pudo abrir la galería.');
    }
  }

  Future<void> _usarEjemplo(String roca, Clasificador c, DatosRocas d) async {
    final datos = await rootBundle.load('assets/ejemplos/$roca.jpg');
    await _analizar(datos.buffer.asUint8List(), c, d, rocaReal: roca);
  }

  Future<void> _usarPrueba(String archivo, String roca, Clasificador c, DatosRocas d) async {
    final datos = await rootBundle.load('assets/pruebas/$archivo');
    await _analizar(datos.buffer.asUint8List(), c, d, rocaReal: roca);
  }

  Future<void> _analizar(Uint8List bytes, Clasificador c, DatosRocas d, {String? rocaReal}) async {
    setState(() => _analizando = true);
    try {
      final probabilidades = await c.clasificar(bytes);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PantallaResultado(
          foto: bytes,
          probabilidades: probabilidades,
          datos: d,
          rocaDeEjemplo: rocaReal,
        ),
      ));
    } catch (error) {
      _mostrarError('No se pudo analizar la foto: $error');
    } finally {
      if (mounted) setState(() => _analizando = false);
    }
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Identificador de Rocas')),
      body: FutureBuilder<(Clasificador, DatosRocas)>(
        future: _carga,
        builder: (context, estado) {
          if (estado.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('No se pudo cargar el modelo:\n${estado.error}'),
              ),
            );
          }
          if (!estado.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (clasificador, datos) = estado.data!;
          return Stack(
            children: [
              _contenido(context, clasificador, datos),
              if (_analizando)
                const ColoredBox(
                  color: Color(0x88000000),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _contenido(BuildContext context, Clasificador c, DatosRocas d) {
    final tema = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Sacá una foto de cerca a una superficie fresca de la roca, con buena luz.',
            style: tema.textTheme.bodyLarge),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _elegirFoto(ImageSource.camera, c, d),
          icon: const Icon(Icons.photo_camera),
          label: const Text('Sacar una foto'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _elegirFoto(ImageSource.gallery, c, d),
          icon: const Icon(Icons.photo_library),
          label: const Text('Elegir de la galería'),
        ),
        const SizedBox(height: 24),
        Text('O probá con una foto de ejemplo', style: tema.textTheme.titleMedium),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.8,
          children: [
            for (final roca in rocasDeEjemplo)
              InkWell(
                key: Key('ejemplo_$roca'),
                onTap: () => _usarEjemplo(roca, c, d),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset('assets/ejemplos/$roca.jpg',
                            fit: BoxFit.cover, width: double.infinity),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(d.nombre(roca), style: tema.textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Examen a ciegas: ¿qué roca es?', style: tema.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text('Pensá vos primero qué roca es; la respuesta aparece en el resultado.',
            style: tema.textTheme.bodySmall),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.8,
          children: [
            for (var i = 0; i < fotosDePrueba.length; i++)
              InkWell(
                key: Key('prueba_${i + 1}'),
                onTap: () => _usarPrueba(fotosDePrueba[i].$1, fotosDePrueba[i].$2, c, d),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset('assets/pruebas/${fotosDePrueba[i].$1}',
                            fit: BoxFit.cover, width: double.infinity),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Foto ${i + 1}', style: tema.textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'La app es una ayuda para aprender: una foto sola no alcanza para '
          'identificar una roca con seguridad. Confirmá siempre con las preguntas '
          'de campo y con tu docente.',
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }
}
