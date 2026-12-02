import 'producto.dart';

class PosicionEntrega {
  const PosicionEntrega(this.minutos, this.latitud, this.longitud);
  final int minutos;
  final double latitud, longitud;
  bool get entregado => minutos == 0;
}

abstract interface class TiendaRepository {
  Future<List<Producto>> cargarCatalogo();
  Future<void> confirmarPedido();
  Stream<PosicionEntrega> seguirEntrega();
}
