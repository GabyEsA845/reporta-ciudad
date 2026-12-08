import 'package:flutter/material.dart';

/// Se muestra si la app se ejecutó sin `--dart-define-from-file=env.json`.
class ConfigErrorView extends StatelessWidget {
  const ConfigErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Falta la configuración de Firebase.\n\n'
              'Copia env.example.json como env.json, completa los valores '
              'y ejecuta:\n\nflutter run --dart-define-from-file=env.json',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
