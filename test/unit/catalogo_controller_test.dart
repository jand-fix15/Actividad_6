import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_appac/presentation/Rol_1/catalogo_controller.dart';

import '../support/tienda_en_memoria.dart';

void main() {
  group('CatalogoController - lógica de negocio en memoria', () {
    test('estado inicial: carrito vacío y monto en cero', () {
      // 1. ARRANGE (Preparar): repositorio aislado.
      final tienda = TiendaEnMemoria();

      // 2. ACT (Actuar): instanciar el controlador.
      final controller = CatalogoController(tienda);
      addTearDown(controller.dispose);

      // 3. ASSERT (Verificar): unidades equivale a totalArticulos.
      expect(controller.carrito, isEmpty);
      expect(controller.unidades, 0);
      expect(controller.totalCentavos, 0);
      expect(controller.totalCentavos / 100, 0.0);
    });

    test('dos productos suman dos artículos y 30.75 pesos exactos', () async {
      // 1. ARRANGE (Preparar): precios de 10.50 y 20.25 pesos.
      final controller = CatalogoController(TiendaEnMemoria());
      addTearDown(controller.dispose);
      await controller.cargar();

      // 2. ACT (Actuar): agregar un producto de cada tipo.
      final primero = controller.agregar('a');
      final segundo = controller.agregar('b');

      // 3. ASSERT (Verificar): cálculo exacto en centavos.
      expect(primero, isNull);
      expect(segundo, isNull);
      expect(controller.unidades, 2);
      expect(controller.totalCentavos, 3075);
      expect(controller.totalCentavos / 100, 30.75);
    });

    test('rechaza pagar un carrito vacío sin confirmar un pedido', () async {
      // 1. ARRANGE (Preparar): controlador sin productos agregados.
      final tienda = TiendaEnMemoria();
      final controller = CatalogoController(tienda);
      addTearDown(controller.dispose);

      // 2. ACT (Actuar): intentar la operación inválida.
      final pago = controller.pagar();

      // 3. ASSERT (Verificar): excepción y estado conservado.
      await expectLater(pago, throwsStateError);
      expect(controller.carrito, isEmpty);
      expect(controller.totalCentavos, 0);
      expect(controller.pagando, isFalse);
      expect(controller.pedidos, 0);
      expect(tienda.confirmaciones, 0);
    });
  });
}
