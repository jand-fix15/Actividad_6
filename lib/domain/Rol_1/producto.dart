class Producto {
  Producto({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.precioCentavos,
    required this.stock,
    required this.imagen,
  }) : assert(precioCentavos >= 0),
       assert(stock >= 0) {
    if (precioCentavos < 0 || stock < 0 || id.isEmpty) {
      throw ArgumentError('Producto inválido');
    }
  }
  final String id, nombre, categoria, imagen;
  final int precioCentavos, stock;
  double get precio => precioCentavos / 100;
  Producto conStock(int valor) => Producto(
    id: id,
    nombre: nombre,
    categoria: categoria,
    precioCentavos: precioCentavos,
    stock: valor,
    imagen: imagen,
  );
}

String dinero(int centavos) => '\$${(centavos / 100).toStringAsFixed(2)} MXN';
