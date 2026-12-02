import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_appac/data/Rol_4/tienda_simulada.dart';
import 'package:flutter_appac/domain/Rol_1/tienda_repository.dart';
import 'package:flutter_appac/presentation/Rol_4/entrega_view.dart';

void main() {
  test('cada seguimiento llega al destino y reinicia su ruta', () async {
    const tienda = TiendaSimulada(cicloGps: Duration.zero);
    for (var pedido = 0; pedido < 2; pedido++) {
      final ruta = await tienda.seguirEntrega().toList();
      expect(ruta.map((p) => p.minutos), [5, 4, 3, 2, 1, 0]);
      expect(ruta.where((p) => p.entregado), hasLength(1));
      expect(ruta.last.latitud, closeTo(19.4326, .000001));
      expect(ruta.last.longitud, closeTo(-99.1332, .000001));
      for (final p in ruta) {
        expect(p.latitud, inInclusiveRange(-90, 90));
        expect(p.longitud, inInclusiveRange(-180, 180));
      }
    }
  });

  test('fallos configurables de pedido y GPS', () async {
    const tienda = TiendaSimulada(
      red: Duration.zero,
      cicloGps: Duration.zero,
      fallarPedido: true,
      fallarSeguimiento: true,
    );
    await expectLater(tienda.confirmarPedido(), throwsStateError);
    await expectLater(
      tienda.seguirEntrega(),
      emitsInOrder([
        isA<PosicionEntrega>().having((p) => p.minutos, 'minutos', 5),
        emitsError(isStateError),
        emitsDone,
      ]),
    );
  });

  testWidgets(
    'espera, progreso, interrupción y nuevo pedido sin datos anteriores',
    (tester) async {
      final primero = StreamController<PosicionEntrega>();
      final segundo = StreamController<PosicionEntrega>();
      addTearDown(() {
        unawaited(primero.close());
        unawaited(segundo.close());
      });
      Future<void> mostrar(Stream<PosicionEntrega> flujo) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: EntregaView(flujo: flujo)),
        ),
      );
      await mostrar(primero.stream);
      expect(find.text('Buscando la ubicación del pedido'), findsOneWidget);
      primero.add(const PosicionEntrega(3, 19.4356, -99.1362));
      await tester.pump();
      expect(find.text('Entrega sustentable en camino'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .4,
      );
      unawaited(primero.close());
      await tester.pump();
      expect(find.text('Seguimiento interrumpido'), findsOneWidget);
      await mostrar(segundo.stream);
      expect(find.text('Buscando la ubicación del pedido'), findsOneWidget);
      expect(find.textContaining('3 min'), findsNothing);
      segundo.add(const PosicionEntrega(0, 19.4326, -99.1332));
      await tester.pump();
      expect(find.text('¡Pedido entregado!'), findsOneWidget);
      unawaited(segundo.close());
      await tester.pump();
      expect(find.text('¡Pedido entregado!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('flujo vacío y error terminan la espera', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EntregaView(flujo: const Stream<PosicionEntrega>.empty()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('No hay ubicaciones disponibles'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EntregaView(
            flujo: Stream<PosicionEntrega>.error(StateError('GPS sin señal')),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('No se pudo obtener la ubicación.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}
