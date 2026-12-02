import 'package:flutter/material.dart';

import '../../domain/Rol_1/tienda_repository.dart';
import '../colores_app.dart';

class EntregaView extends StatelessWidget {
  const EntregaView({super.key, required this.flujo});
  final Stream<PosicionEntrega> flujo;
  @override
  Widget build(BuildContext context) => StreamBuilder<PosicionEntrega>(
    key: ObjectKey(flujo),
    stream: flujo,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Card(
          color: ColoresApp.crema,
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(Icons.location_off_outlined, color: ColoresApp.vino),
                SizedBox(width: 12),
                Expanded(child: Text('No se pudo obtener la ubicación.')),
              ],
            ),
          ),
        );
      }
      final p = snapshot.data;
      final terminado = snapshot.connectionState == ConnectionState.done;
      final esperando = p == null && !terminado;
      final interrumpido = terminado && p != null && !p.entregado;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: ColoresApp.crema,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      interrumpido || (terminado && p == null)
                          ? Icons.location_off_outlined
                          : p?.entregado == true
                          ? Icons.check_circle_outline
                          : Icons.local_shipping_outlined,
                      color: ColoresApp.vino,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      p?.entregado == true
                          ? '¡Pedido entregado!'
                          : esperando
                          ? 'Buscando la ubicación del pedido'
                          : p == null
                          ? 'No hay ubicaciones disponibles'
                          : interrumpido
                          ? 'Seguimiento interrumpido'
                          : 'Entrega sustentable en camino',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (esperando)
                const LinearProgressIndicator(
                  semanticsLabel: 'Buscando la ubicación del pedido',
                )
              else if (p == null)
                const Text('El seguimiento terminó sin recibir ubicaciones.')
              else ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ((5 - p.minutos) / 5).clamp(0.0, 1.0),
                    semanticsLabel: 'Progreso de la entrega',
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 10),
                if (interrumpido)
                  const Text(
                    'Última ubicación recibida; entrega sin confirmar.',
                  ),
                Text(
                  '${p.minutos} min · GPS ${p.latitud.toStringAsFixed(4)}, ${p.longitud.toStringAsFixed(4)}',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Ruta y pago simulados para la práctica de laboratorio.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: const Color(0xFF637268)),
              ),
            ],
          ),
        ),
      );
    },
  );
}
