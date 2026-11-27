import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'pantallas/pantalla_inicio.dart';

void main() {
  runApp(const IdentificadorRocasApp());
}

class IdentificadorRocasApp extends StatelessWidget {
  const IdentificadorRocasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Identificador de Rocas',
      debugShowCheckedModeBanner: false,
      // Toda la app en español (también los textos propios de Android, como "Atrás").
      locale: const Locale('es', 'AR'),
      supportedLocales: const [Locale('es', 'AR'), Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF8D5A2B), // marrón "roca"
        useMaterial3: true,
        fontFamily: 'Roboto', // incluida en la app (ver pubspec.yaml)
      ),
      home: const PantallaInicio(),
    );
  }
}
