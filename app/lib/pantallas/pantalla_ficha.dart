// Ficha de una roca: tipo, cómo se forma, minerales y cómo reconocerla.

import 'package:flutter/material.dart';

import '../datos/datos_rocas.dart';

class PantallaFicha extends StatelessWidget {
  const PantallaFicha({super.key, required this.ficha, required this.aviso});

  final Ficha ficha;
  final String aviso;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    Widget seccion(String titulo, Widget contenido) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: tema.textTheme.titleMedium),
              const SizedBox(height: 4),
              contenido,
            ],
          ),
        );

    Widget lista(List<String> items) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
        );

    return Scaffold(
      appBar: AppBar(title: Text(ficha.nombre)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: tema.colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 8),
                  Expanded(child: Text(aviso)),
                ],
              ),
            ),
          ),
          seccion(ficha.esMineral ? 'Qué es' : 'Tipo de roca', Text(ficha.tipo)),
          seccion('Cómo se forma', Text(ficha.formacion)),
          seccion(ficha.esMineral ? 'Composición y variedades' : 'Minerales principales',
              lista(ficha.minerales)),
          seccion(ficha.esMineral ? 'Cómo reconocerlo en el campo' : 'Cómo reconocerla en el campo',
              lista(ficha.reconocimiento)),
          seccion('Se puede confundir con', Text(ficha.confusiones)),
          if (ficha.noa.isNotEmpty) seccion('En el noroeste argentino', Text(ficha.noa)),
        ],
      ),
    );
  }
}
