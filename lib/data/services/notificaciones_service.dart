import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificacionesService {
  NotificacionesService._();
  static final instancia = NotificacionesService._();
  late final _plugin = FlutterLocalNotificationsPlugin();
  bool _inicializado = false;

  Future<void> inicializar() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (_inicializado) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'canal_ecomarket_pedidos',
            'Confirmación de Pedidos',
            importance: Importance.max,
          ),
        );
    _inicializado = true;
  }

  Future<void> solicitarPermiso() async {
    await inicializar();
    if (!_inicializado) return;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> mostrarNotificacionCompra(double totalPagado) async {
    await inicializar();
    if (!_inicializado) return;
    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      title: 'Compra confirmada en EcoMarket',
      body: 'Total pagado: \$${totalPagado.toStringAsFixed(2)} MXN',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'canal_ecomarket_pedidos',
          'Confirmación de Pedidos',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }
}
