import 'package:flutter/material.dart';

import 'data/telemetria_simulada.dart';
import 'presentation/controlador_telemetria.dart';
import 'presentation/pantalla_telemetria.dart';

void main() => runApp(const AppTelemetria());

class AppTelemetria extends StatefulWidget {
  const AppTelemetria({super.key});

  @override
  State<AppTelemetria> createState() => _AppTelemetriaState();
}

class _AppTelemetriaState extends State<AppTelemetria> {
  final _controlador = ControladorTelemetria(
    const TelemetriaSimulada(),
    'MX-01',
  )..reiniciar();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pulso de red',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF48DBBC),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF101C23),
    ),
    home: PantallaTelemetria(controlador: _controlador),
  );
}
