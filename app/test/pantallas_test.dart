// Prueba las pantallas de preguntas y de ficha (no necesitan el modelo).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:identificador_rocas/datos/datos_rocas.dart';
import 'package:identificador_rocas/pantallas/pantalla_ficha.dart';
import 'package:identificador_rocas/pantallas/pantalla_preguntas.dart';

void main() {
  final datos = DatosRocas.desdeTexto(
    File('assets/datos/fichas.json').readAsStringSync(),
    File('assets/datos/preguntas.json').readAsStringSync(),
  );
  final foto = Uint8List.fromList(File('assets/ejemplos/caliza.jpg').readAsBytesSync());

  testWidgets('la ficha muestra el contenido y el aviso de borrador', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: PantallaFicha(ficha: datos.fichas['caliza']!, aviso: datos.avisoFichas),
    ));
    expect(find.text('Caliza'), findsOneWidget);
    expect(find.text('Cómo se forma'), findsOneWidget);
    expect(find.textContaining('Borrador'), findsOneWidget);
  });

  testWidgets('la ficha del cuarzo aclara que es un mineral', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: PantallaFicha(ficha: datos.fichas['cuarzo']!, aviso: datos.avisoFichas),
    ));
    expect(find.text('Qué es'), findsOneWidget);
    expect(find.text('Composición y variedades'), findsOneWidget);
    expect(find.text('Tipo de roca'), findsNothing);
    expect(find.textContaining('no es una roca'), findsOneWidget);
  });

  testWidgets('responder "burbujea fuerte" cambia la roca más probable a caliza', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: PantallaPreguntas(
        foto: foto,
        datos: datos,
        probabilidadesFoto: const {
          'andesita': 0.02, 'arenisca': 0.25, 'basalto': 0.02, 'caliza': 0.30,
          'cuarcita': 0.35, 'esquisto': 0.02, 'gneis': 0.02, 'granito': 0.02,
        },
      ),
    ));
    expect(find.text('Ahora: Cuarcita 35 %'), findsOneWidget);

    await tester.tap(find.byKey(const Key('opcion_acido_A')));
    await tester.pump();
    expect(find.textContaining('Ahora: Caliza'), findsOneWidget);

    await tester.tap(find.byKey(const Key('boton_ver_resultado')));
    await tester.pumpAndSettle();
    expect(find.text('Resultado final'), findsOneWidget);
    expect(find.textContaining('Solo con la foto: 30 %'), findsOneWidget);
  });
}
