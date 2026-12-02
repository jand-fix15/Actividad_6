import 'package:flutter/material.dart';

import 'controlador_telemetria.dart';

class PantallaTelemetria extends StatelessWidget {
  const PantallaTelemetria({super.key, required this.controlador});

  final ControladorTelemetria controlador;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.hub_outlined),
        title: const Text('PULSO DE RED'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(label: Text('NODO ${controlador.idNodo} · SIMULACIÓN')),
                const SizedBox(height: 16),
                Text(
                  'Monitor de telemetría',
                  style: tema.textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Consulta la latencia de procesamiento y el estado del nodo.',
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, limites) {
                    final ancho = limites.maxWidth >= 520
                        ? (limites.maxWidth - 16) / 2
                        : limites.maxWidth;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: ancho,
                          child: _indicador(
                            context,
                            'LATENCIA DE CPU',
                            Icons.speed,
                            () => controlador.latenciaVisible,
                          ),
                        ),
                        SizedBox(
                          width: ancho,
                          child: _indicador(
                            context,
                            'ESTADO DEL NODO',
                            Icons.monitor_heart_outlined,
                            () => controlador.estadoVisible,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: controlador.actualizar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tomar muestra'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Cada muestra recorre uno de los tres escenarios simulados.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _indicador(
    BuildContext context,
    String etiqueta,
    IconData icono,
    String Function() leerValor,
  ) {
    final tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: tema.colorScheme.primary),
            const SizedBox(height: 16),
            Text(etiqueta, style: tema.textTheme.labelLarge),
            const SizedBox(height: 8),
            RepaintBoundary(
              child: ListenableBuilder(
                listenable: controlador,
                builder: (context, child) =>
                    Text(leerValor(), style: tema.textTheme.headlineMedium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
