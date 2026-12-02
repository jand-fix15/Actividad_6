import 'package:flutter/material.dart';

import '../../domain/Rol_1/producto.dart';
import '../../data/services/notificaciones_service.dart';
import '../Rol_1/catalogo_controller.dart';
import '../colores_app.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key, required this.controller});
  final CatalogoController controller;
  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final _form = GlobalKey<FormState>();
  bool _enviado = false;
  String _normalizar(String? value) =>
      (value ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');

  String? _nombre(String? value) {
    final nombre = _normalizar(value);
    final valido =
        nombre.length <= 80 &&
        RegExp(r'\p{L}', unicode: true).allMatches(nombre).length >= 3 &&
        RegExp(
          r"^[\p{L}\p{M}]+(?:[ '\u2019-][\p{L}\p{M}]+)*$",
          unicode: true,
        ).hasMatch(nombre);
    return valido ? null : 'Escribe tu nombre completo (3 a 80 letras).';
  }

  String? _correo(String? value) {
    final correo = (value ?? '').trim();
    final partes = correo.split('@');
    final valido =
        correo.length <= 254 &&
        partes.length == 2 &&
        partes.first.length <= 64 &&
        !partes.first.startsWith('.') &&
        !partes.first.endsWith('.') &&
        !partes.first.contains('..') &&
        RegExp(
          r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}$",
        ).hasMatch(correo);
    return valido ? null : 'Escribe un correo válido.';
  }

  String? _telefono(String? value) {
    final telefono = (value ?? '').trim();
    final valido =
        RegExp(r'^[0-9 ()-]+$').hasMatch(telefono) &&
        RegExp(r'^\d{10}$')
            .hasMatch(telefono.replaceAll(RegExp(r'[ ()-]'), ''));
    return valido ? null : 'Escribe 10 dígitos.';
  }

  String? _direccion(String? value) {
    final direccion = _normalizar(value);
    return direccion.length >= 10 &&
            direccion.length <= 160 &&
            RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(direccion)
        ? null
        : 'Escribe calle, número y colonia (10 a 160 caracteres).';
  }

  Future<void> _pagar() async {
    if (widget.controller.pagando || widget.controller.unidades == 0) return;
    setState(() => _enviado = true);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final totalPagado = widget.controller.totalCentavos / 100;
    try {
      await widget.controller.pagar();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se confirmó el pedido. Tu carrito se conservó; intenta de nuevo.',
            ),
          ),
        );
      }
      return;
    }
    // La compra ya fue confirmada: un fallo del sistema de notificaciones
    // no debe presentarse como un pago fallido ni permitir cobrar de nuevo.
    try {
      await NotificacionesService.instancia.solicitarPermiso();
      await NotificacionesService.instancia.mostrarNotificacionCompra(
        totalPagado,
      );
    } catch (error) {
      debugPrint('No se pudo mostrar la notificación de compra: $error');
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      return PopScope(
        canPop: !c.pagando,
        child: Scaffold(
          appBar: AppBar(title: const Text('Finalizar pedido')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Form(
                key: _form,
                autovalidateMode: _enviado
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [ColoresApp.vino, ColoresApp.carmesi],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Casi es tuyo',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Completa tus datos para preparar la entrega.',
                                  style: TextStyle(color: ColoresApp.crema),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Tu carrito',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    for (final p in c.productos.where(
                      (p) => c.carrito.containsKey(p.id),
                    ))
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.nombre),
                              Text(dinero(p.precioCentavos * c.carrito[p.id]!)),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: 'Quitar ${p.nombre}',
                                    onPressed: c.pagando
                                        ? null
                                        : () => c.quitar(p.id),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                  ),
                                  Text('${c.carrito[p.id]}'),
                                  IconButton(
                                    tooltip: 'Agregar ${p.nombre}',
                                    onPressed: c.pagando
                                        ? null
                                        : () {
                                            final error = c.agregar(p.id);
                                            if (error != null) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(content: Text(error)),
                                              );
                                            }
                                          },
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (c.unidades == 0)
                      const Text('Tu carrito está vacío. Regresa al catálogo.'),
                    const SizedBox(height: 24),
                    Text(
                      'Datos de entrega',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      enabled: !c.pagando,
                      decoration: const InputDecoration(
                        labelText: 'Nombre completo',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: _nombre,
                      autofillHints: const [AutofillHints.name],
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !c.pagando,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: _correo,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !c.pagando,
                      decoration: const InputDecoration(
                        labelText: 'Teléfono',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: _telefono,
                      autofillHints: const [
                        AutofillHints.telephoneNumberNational,
                      ],
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !c.pagando,
                      decoration: const InputDecoration(
                        labelText: 'Dirección de entrega',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: _direccion,
                      autofillHints: const [AutofillHints.fullStreetAddress],
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Total: ${dinero(c.totalCentavos)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: ColoresApp.carmesi,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Envío gratuito · Pago de demostración, sin cargos reales',
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: c.pagando || c.unidades == 0 ? null : _pagar,
                      icon: c.pagando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        c.pagando ? 'Confirmando…' : 'Confirmar pago simulado',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
