import 'package:flutter_appac/domain/Rol_1/producto.dart';
import 'package:flutter_appac/domain/Rol_1/tienda_repository.dart';

/// Datos deterministas: sin red, bases de datos, plugins ni temporizadores.
class TiendaEnMemoria implements TiendaRepository {
  int confirmaciones = 0;

  @override
  Future<List<Producto>> cargarCatalogo() async => [
    Producto(
      id: 'a',
      nombre: 'Manzana',
      categoria: 'Frutas',
      precioCentavos: 1050,
      stock: 2,
      imagen: '',
    ),
    Producto(
      id: 'b',
      nombre: 'Pera',
      categoria: 'Frutas',
      precioCentavos: 2025,
      stock: 1,
      imagen: '',
    ),
  ];

  @override
  Future<void> confirmarPedido() async {
    confirmaciones++;
  }

  @override
  Stream<PosicionEntrega> seguirEntrega() => const Stream.empty();
}
