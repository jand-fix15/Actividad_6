import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_appac/data/Rol_4/tienda_simulada.dart';
import 'package:flutter_appac/domain/Rol_1/producto.dart';
import 'package:flutter_appac/presentation/Rol_1/catalogo_controller.dart';
import 'package:flutter_appac/presentation/Rol_2/catalogo_view.dart';
import 'package:flutter_appac/presentation/Rol_3/checkout_view.dart';

class FuenteFallida extends TiendaSimulada {
  const FuenteFallida() : super(red: Duration.zero);
  @override
  Future<void> confirmarPedido() async => throw StateError('Sin red');
}

void main() {
  CatalogoController crear() => CatalogoController(
    const TiendaSimulada(red: Duration.zero, cicloGps: Duration.zero),
  );
  test('stock, total exacto, pago atómico y reabastecimiento', () async {
    final c = crear();
    addTearDown(c.dispose);
    await c.cargar();
    expect(c.agregar('101'), contains('Stock insuficiente'));
    expect(c.agregar('104'), isNull);
    expect(c.agregar('105'), isNull);
    expect(c.totalCentavos, 1870049);
    final pago = c.pagar();
    expect(c.agregar('103'), isNotNull);
    await expectLater(c.pagar(), throwsStateError);
    await pago;
    expect(c.unidades, 0);
    expect(c.productos.first.stock, 0);
    expect(c.productos[3].stock, 0);
    expect(c.productos[4].stock, 0);
    expect(c.agregar('104'), isNotNull);
    final posiciones = await c.entrega!.toList();
    expect(posiciones.map((p) => p.minutos), [5, 4, 3, 2, 1, 0]);
    expect(posiciones.last.entregado, isTrue);
    c.rellenarStock();
    expect(c.productos.first.stock, 5);
    expect(c.agregar('101'), isNull);
    expect(() => c.carrito.clear(), throwsUnsupportedError);
  });
  test('un fallo de pago conserva stock y carrito', () async {
    final c = CatalogoController(const FuenteFallida());
    addTearDown(c.dispose);
    await c.cargar();
    c.agregar('104');
    await expectLater(c.pagar(), throwsStateError);
    expect(c.unidades, 1);
    expect(c.productos[3].stock, 1);
    expect(c.pagando, isFalse);
    expect(c.entrega, isNull);
  });
  test('producto rechaza stock y precio negativos', () {
    expect(
      () => Producto(
        id: 'x',
        nombre: 'x',
        categoria: 'x',
        precioCentavos: -1,
        stock: 1,
        imagen: '',
      ),
      throwsAssertionError,
    );
  });
  testWidgets('formulario valida y confirma el pedido', (tester) async {
    // Esta prueba valida el checkout en memoria, sin plugins de Android.
    final c = crear();
    addTearDown(c.dispose);
    await tester.runAsync(c.cargar);
    c.agregar('104');
    await tester.pumpWidget(MaterialApp(home: CheckoutView(controller: c)));
    await tester.scrollUntilVisible(
      find.text('Confirmar pago simulado'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Confirmar pago simulado'));
    await tester.pumpAndSettle();
    expect(
      find.text('Escribe tu nombre completo (3 a 80 letras).'),
      findsOneWidget,
    );
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'José Pérez');
    await tester.enterText(campos.at(1), 'jose@example.com');
    await tester.enterText(campos.at(2), '5512345678');
    await tester.enterText(campos.at(3), 'Calle Verde 123 Colonia Centro');
    await tester.scrollUntilVisible(
      find.text('Confirmar pago simulado'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Confirmar pago simulado'));
    await tester.pumpAndSettle();
    expect(c.unidades, 0);
    expect(c.pedidos, 1);
  }, variant: TargetPlatformVariant({TargetPlatform.windows}));
  testWidgets(
    'datos de entrega aceptan formatos habituales y validan límites',
    (tester) async {
      final c = crear();
      addTearDown(c.dispose);
      await tester.pumpWidget(MaterialApp(home: CheckoutView(controller: c)));
      final campos = tester
          .widgetList<TextFormField>(find.byType(TextFormField))
          .toList();
      final casos = [
        (
          validos: ['  María-José O’Neill  ', "José D'Ávila", 'Ana'],
          invalidos: ['', '   ', 'A B', 'Ana123', 'Ana--López', 'A' * 81],
        ),
        (
          validos: [' jose+compras@example.com ', 'ana@tienda.com.mx'],
          invalidos: [
            '',
            'a..b@example.com',
            '.ana@example.com',
            'ana@-dominio.com',
            'ana@dominio..com',
            'ana @example.com',
          ],
        ),
        (
          validos: ['5512345678', '(55) 1234-5678'],
          invalidos: [
            '',
            '551234567',
            '55123456789',
            '551234567a',
            '+525512345678',
          ],
        ),
        (
          validos: ['Calle Verde 123\nColonia Centro', 'A' * 160],
          invalidos: ['', '    ', 'Calle 123', '..........', 'A' * 161],
        ),
      ];
      for (var i = 0; i < campos.length; i++) {
        for (final valor in casos[i].validos) {
          expect(
            campos[i].validator!(valor),
            isNull,
            reason: 'Campo $i: $valor',
          );
        }
        for (final valor in casos[i].invalidos) {
          expect(
            campos[i].validator!(valor),
            isNotNull,
            reason: 'Campo $i: $valor',
          );
        }
      }
    },
  );
  testWidgets('checkout informa un fallo y permite volver a intentar', (
    tester,
  ) async {
    final c = CatalogoController(const FuenteFallida());
    addTearDown(c.dispose);
    await tester.runAsync(c.cargar);
    c.agregar('104');
    await tester.pumpWidget(MaterialApp(home: CheckoutView(controller: c)));
    await tester.scrollUntilVisible(
      find.text('Confirmar pago simulado'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    final campos = find.byType(TextFormField);
    for (final (indice, valor) in [
      (0, 'María-José López'),
      (1, 'maria@example.com'),
      (2, '(55) 1234-5678'),
      (3, 'Calle Verde 123 Colonia Centro'),
    ]) {
      await tester.enterText(campos.at(indice), valor);
    }
    for (var intento = 0; intento < 2; intento++) {
      await tester.scrollUntilVisible(
        find.text('Confirmar pago simulado'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Confirmar pago simulado'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'No se confirmó el pedido. Tu carrito se conservó; intenta de nuevo.',
        ),
        findsOneWidget,
      );
      expect(c.unidades, 1);
      expect(c.productos[3].stock, 1);
      expect(c.pedidos, 0);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      ScaffoldMessenger.of(tester.element(find.byType(CheckoutView)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }
  });
  for (final ancho in [320.0, 600.0, 1200.0]) {
    testWidgets('catálogo sin overflow a $ancho px', (tester) async {
      tester.view.physicalSize = Size(ancho, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = crear();
      addTearDown(c.dispose);
      await tester.pumpWidget(MaterialApp(home: CatalogoView(controller: c)));
      await tester.pumpAndSettle();
      expect(find.text('Sistema de Inventario'), findsOneWidget);
      expect(find.text('Mouse Óptico'), findsOneWidget);
      expect(find.text('Desglose del Carrito'), findsOneWidget);
      expect(find.text('Agotado'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Agregar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agregar').first);
      await tester.pump();
      expect(c.unidades, 1);
      expect(find.text('102'), findsOneWidget);
    });
  }
}
