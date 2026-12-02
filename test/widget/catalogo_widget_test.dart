import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_appac/presentation/Rol_1/catalogo_controller.dart';
import 'package:flutter_appac/presentation/Rol_2/catalogo_view.dart';

import '../support/tienda_en_memoria.dart';

void main() {
  group('Catálogo - interfaz reactiva', () {
    testWidgets('renderiza el título y el Badge del carrito en 0', (
      tester,
    ) async {
      // 1. ARRANGE (Preparar): controlador y pantalla con datos locales.
      final controller = CatalogoController(TiendaEnMemoria());
      addTearDown(controller.dispose);

      // 2. ACT (Actuar): montar y completar la carga en memoria virtual.
      await tester.pumpWidget(
        MaterialApp(home: CatalogoView(controller: controller)),
      );
      await tester.pumpAndSettle();

      // 3. ASSERT (Verificar): título e insignia visibles.
      expect(find.text('Sistema de Inventario'), findsOneWidget);
      expect(find.byType(Badge), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('contador-carrito')),
          matching: find.text('0'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('al tocar Agregar el Badge cambia de 0 a 1', (tester) async {
      // 1. ARRANGE (Preparar): catálogo vacío y producto disponible.
      final controller = CatalogoController(TiendaEnMemoria());
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(home: CatalogoView(controller: controller)),
      );
      await tester.pumpAndSettle();
      final badge = find.byKey(const ValueKey('contador-carrito'));
      expect(
        find.descendant(of: badge, matching: find.text('0')),
        findsOneWidget,
      );

      // 2. ACT (Actuar): simular el toque y refrescar el fotograma.
      await tester.tap(find.text('Agregar').first);
      await tester.pump();

      // 3. ASSERT (Verificar): contador visual actualizado automáticamente.
      expect(
        find.descendant(of: badge, matching: find.text('1')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: badge, matching: find.text('0')),
        findsNothing,
      );
      expect(controller.unidades, 1);
    });
  });
}
