import 'package:flutter/material.dart';

import '../../domain/Rol_1/producto.dart';
import '../Rol_1/catalogo_controller.dart';
import '../Rol_3/checkout_view.dart';
import '../Rol_4/entrega_view.dart';
import '../colores_app.dart';

class CatalogoView extends StatefulWidget {
  const CatalogoView({super.key, required this.controller});
  final CatalogoController controller;

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  late Future<void> _carga;
  String _categoria = 'Todos';

  @override
  void initState() {
    super.initState();
    _carga = widget.controller.cargar();
  }

  Future<void> _finalizarCompra() async {
    final confirmado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutView(controller: widget.controller),
      ),
    );
    if (!mounted) return;
    if (confirmado == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pedido confirmado. Stock y carrito actualizados.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _carga,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Cargando inventario…'),
              ],
            ),
          ),
        );
      }
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: FilledButton.icon(
              onPressed: () =>
                  setState(() => _carga = widget.controller.cargar()),
              icon: const Icon(Icons.refresh),
              label: const Text('Error al cargar. Reintentar'),
            ),
          ),
        );
      }
      return ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final c = widget.controller;
          final productos = c.productos
              .where((p) => _categoria == 'Todos' || p.categoria == _categoria)
              .toList();
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 54,
              title: const Text(
                'Sistema de Inventario',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              actions: [
                IconButton(
                  tooltip: 'Abrir carrito',
                  onPressed: c.unidades == 0 || c.pagando
                      ? null
                      : _finalizarCompra,
                  icon: Badge(
                    key: const ValueKey('contador-carrito'),
                    label: Text('${c.unidades}'),
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                ),
                IconButton(
                  tooltip: 'Reabastecer inventario',
                  onPressed: c.pagando
                      ? null
                      : () {
                          c.rellenarStock();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Inventario actualizado: +5 unidades por producto.',
                              ),
                            ),
                          );
                        },
                  icon: const Icon(Icons.inventory_2_outlined),
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 400;
                final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                final categories = [
                  'Todos',
                  ...c.productos.map((p) => p.categoria).toSet(),
                ];
                final columns = constraints.maxWidth < 600
                    ? 2
                    : ((constraints.maxWidth - 40) / 220).floor().clamp(2, 5);
                final imageHeight = compact ? 76.0 : 112.0;
                final cardHeight = imageHeight + (92 * scale.clamp(1, 1.5)) + 8;

                return Column(
                  children: [
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final selected = category == _categoria;
                          return ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            showCheckmark: selected,
                            visualDensity: VisualDensity.compact,
                            labelStyle: TextStyle(
                              color: selected
                                  ? ColoresApp.vino
                                  : ColoresApp.tinta,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            selectedColor: ColoresApp.crema,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: selected
                                  ? ColoresApp.rosaArcilla
                                  : const Color(0xFFEADBD6),
                            ),
                            onSelected: (_) =>
                                setState(() => _categoria = category),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          if (c.entrega != null)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  8,
                                  12,
                                  0,
                                ),
                                child: EntregaView(
                                  key: ValueKey(c.pedidos),
                                  flujo: c.entrega!,
                                ),
                              ),
                            ),
                          if (productos.isEmpty)
                            const SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: Text(
                                  'No hay productos en esta categoría.',
                                ),
                              ),
                            )
                          else
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                compact ? 10 : 20,
                                6,
                                compact ? 10 : 20,
                                12,
                              ),
                              sliver: SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      crossAxisSpacing: compact ? 8 : 16,
                                      mainAxisSpacing: compact ? 8 : 16,
                                      mainAxisExtent: cardHeight,
                                    ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) => _ProductoCard(
                                    producto: productos[index],
                                    controller: c,
                                    imageHeight: imageHeight,
                                    compact: compact,
                                  ),
                                  childCount: productos.length,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            bottomNavigationBar: SafeArea(
              top: false,
              child: _DesgloseCarrito(
                controller: c,
                onCheckout: _finalizarCompra,
              ),
            ),
          );
        },
      );
    },
  );
}

class _ProductoCard extends StatelessWidget {
  const _ProductoCard({
    required this.producto,
    required this.controller,
    required this.imageHeight,
    required this.compact,
  });

  final Producto producto;
  final CatalogoController controller;
  final double imageHeight;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cantidad = controller.carrito[producto.id] ?? 0;
    final agotado = cantidad >= producto.stock;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(compact ? 12 : 16),
        side: const BorderSide(color: Color(0xFFEADBD6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: imageHeight,
            child: Image.network(
              producto.imagen,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const ColoredBox(
                      color: ColoresApp.crema,
                      child: Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
              errorBuilder: (context, error, stack) => const ColoredBox(
                color: ColoresApp.crema,
                child: Center(
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: ColoresApp.vino,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 7 : 12,
                compact ? 5 : 9,
                compact ? 7 : 12,
                compact ? 5 : 9,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ColoresApp.tinta,
                      fontSize: compact ? 11 : 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    dinero(producto.precioCentavos),
                    maxLines: 1,
                    style: TextStyle(
                      color: ColoresApp.vino,
                      fontSize: compact ? 10 : 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Stock: ${producto.stock - cantidad}',
                        maxLines: 1,
                        style: TextStyle(
                          color: producto.stock - cantidad == 0
                              ? ColoresApp.carmesi
                              : ColoresApp.tinta.withValues(alpha: .62),
                          fontSize: compact ? 9 : 11,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: compact ? 25 : 34,
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size(0, compact ? 25 : 34),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: TextStyle(fontSize: compact ? 9 : 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: agotado || controller.pagando
                          ? null
                          : () {
                              final error = controller.agregar(producto.id);
                              if (error != null) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text(error)));
                              }
                            },
                      child: Text(agotado ? 'Agotado' : 'Agregar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesgloseCarrito extends StatelessWidget {
  const _DesgloseCarrito({required this.controller, required this.onCheckout});

  final CatalogoController controller;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final productos = controller.productos
        .where((p) => controller.carrito.containsKey(p.id))
        .toList();
    final visibles = productos.take(3).toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 5, 9, 7),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: ColoresApp.rosaArcilla, width: .8),
        ),
        boxShadow: [
          BoxShadow(
            color: ColoresApp.vino.withValues(alpha: .06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 27,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Desglose del Carrito',
                    style: TextStyle(
                      color: ColoresApp.tinta,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (controller.unidades > 0) ...[
                  Flexible(
                    child: Text(
                      dinero(controller.totalCentavos),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ColoresApp.vino,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  SizedBox(
                    height: 25,
                    child: FilledButton(
                      onPressed: controller.pagando ? null : onCheckout,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        minimumSize: const Size(0, 25),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Pagar'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(.75),
              1: FlexColumnWidth(.72),
              2: FlexColumnWidth(2.2),
              3: FlexColumnWidth(1.45),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder.all(
              color: ColoresApp.rosaArcilla.withValues(alpha: .55),
              width: .5,
            ),
            children: [
              _fila(const [
                'ID',
                'Cant',
                'Descripción',
                'Subtotal',
              ], encabezado: true),
              if (visibles.isEmpty)
                _fila(const ['', '', 'Carrito vacío', ''])
              else
                for (final producto in visibles)
                  _fila([
                    producto.id,
                    '${controller.carrito[producto.id]}',
                    producto.nombre,
                    dinero(
                      producto.precioCentavos *
                          controller.carrito[producto.id]!,
                    ),
                  ]),
              if (productos.length > visibles.length)
                _fila([
                  '',
                  '',
                  'y ${productos.length - visibles.length} más',
                  '',
                ]),
            ],
          ),
        ],
      ),
    );
  }

  TableRow _fila(List<String> values, {bool encabezado = false}) => TableRow(
    decoration: BoxDecoration(
      color: encabezado ? ColoresApp.crema : Colors.white,
    ),
    children: [
      for (final value in values)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: encabezado ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              color: encabezado ? ColoresApp.vino : ColoresApp.tinta,
              fontSize: encabezado ? 8 : 8.5,
              fontWeight: encabezado ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
    ],
  );
}
