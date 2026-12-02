import 'package:flutter/foundation.dart';

import '../../domain/Rol_1/producto.dart';
import '../../domain/Rol_1/tienda_repository.dart';

class CatalogoController extends ChangeNotifier {
  CatalogoController(this.repository);
  final TiendaRepository repository;
  List<Producto> _productos = [];
  final Map<String, int> _carrito = {};
  bool pagando = false;
  bool _cerrado = false;
  int pedidos = 0;
  Stream<PosicionEntrega>? entrega;
  List<Producto> get productos => List.unmodifiable(_productos);
  Map<String, int> get carrito => Map.unmodifiable(_carrito);
  int get unidades => _carrito.values.fold(0, (a, b) => a + b);
  int get totalCentavos => _productos.fold(
    0,
    (t, p) => t + p.precioCentavos * (_carrito[p.id] ?? 0),
  );
  Future<void> cargar() async {
    final resultado = await repository.cargarCatalogo();
    if (_cerrado) return;
    _productos = resultado;
    notifyListeners();
  }

  String? agregar(String id) {
    if (pagando) return 'Espera a que termine el pago.';
    final p = _productos.firstWhere((p) => p.id == id);
    final cantidad = _carrito[id] ?? 0;
    if (cantidad >= p.stock) return 'Stock insuficiente de ${p.nombre}.';
    _carrito[id] = cantidad + 1;
    notifyListeners();
    return null;
  }

  void quitar(String id) {
    if (pagando) return;
    final cantidad = _carrito[id] ?? 0;
    if (cantidad <= 1) {
      _carrito.remove(id);
    } else {
      _carrito[id] = cantidad - 1;
    }
    notifyListeners();
  }

  void rellenarStock() {
    if (pagando) return;
    _productos = [for (final p in _productos) p.conStock(p.stock + 5)];
    notifyListeners();
  }

  Future<void> pagar() async {
    if (pagando || unidades == 0) {
      throw StateError('El carrito está vacío o hay un pago en curso.');
    }
    for (final p in _productos) {
      if ((_carrito[p.id] ?? 0) > p.stock) {
        throw StateError('Stock insuficiente.');
      }
    }
    pagando = true;
    notifyListeners();
    try {
      await repository.confirmarPedido();
      if (_cerrado) return;
      _productos = [
        for (final p in _productos) p.conStock(p.stock - (_carrito[p.id] ?? 0)),
      ];
      _carrito.clear();
      pedidos++;
      entrega = repository.seguirEntrega().asBroadcastStream();
    } finally {
      pagando = false;
      if (!_cerrado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
