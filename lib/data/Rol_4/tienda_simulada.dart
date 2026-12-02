import '../../domain/Rol_1/producto.dart';
import '../../domain/Rol_1/tienda_repository.dart';

class TiendaSimulada implements TiendaRepository {
  const TiendaSimulada({
    this.red = const Duration(seconds: 1),
    this.cicloGps = const Duration(seconds: 3),
    this.fallarPedido = false,
    this.fallarSeguimiento = false,
  });
  final Duration red, cicloGps;
  // Permiten demostrar los estados de error sin depender de servicios externos.
  final bool fallarPedido, fallarSeguimiento;
  static const _minutosIniciales = 5;
  static const _latitudDestino = 19.4326;
  static const _longitudDestino = -99.1332;
  @override
  Future<List<Producto>> cargarCatalogo() async {
    await Future<void>.delayed(red);
    return [
      Producto(
        id: '101',
        nombre: 'Mouse Óptico',
        categoria: 'Electrónica',
        precioCentavos: 45000,
        stock: 0,
        imagen: 'https://images.unsplash.com/photo-1527814050087-3793815479db?w=500',
      ),
      Producto(
        id: '102',
        nombre: 'Escritorio Madera',
        categoria: 'Hogar',
        precioCentavos: 280000,
        stock: 5,
        imagen: 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=500',
      ),
      Producto(
        id: '103',
        nombre: 'Audífonos Bluetooth',
        categoria: 'Electrónica',
        precioCentavos: 89900,
        stock: 1,
        imagen: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500',
      ),
      Producto(
        id: '104',
        nombre: 'Laptop Pro',
        categoria: 'Electrónica',
        precioCentavos: 1549999,
        stock: 1,
        imagen: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=500',
      ),
      Producto(
        id: '105',
        nombre: 'Silla Gamer',
        categoria: 'Hogar',
        precioCentavos: 320050,
        stock: 1,
        imagen: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=500',
      ),
      Producto(
        id: '106',
        nombre: 'Cafetera Compacta',
        categoria: 'Hogar',
        precioCentavos: 189900,
        stock: 3,
        imagen: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=500',
      ),
    ];
  }

  @override
  Future<void> confirmarPedido() async {
    await Future<void>.delayed(red);
    if (fallarPedido) {
      throw StateError('No se pudo confirmar el pedido simulado.');
    }
  }

  @override
  Stream<PosicionEntrega> seguirEntrega() async* {
    for (var minutos = _minutosIniciales; minutos >= 0; minutos--) {
      if (minutos < _minutosIniciales) {
        await Future<void>.delayed(cicloGps);
        if (fallarSeguimiento) {
          throw StateError('Se interrumpió la señal del GPS simulado.');
        }
      }
      yield PosicionEntrega(
        minutos,
        _latitudDestino + minutos * .001,
        _longitudDestino - minutos * .001,
      );
    }
  }
}
