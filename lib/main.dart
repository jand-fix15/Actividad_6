import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import 'data/Rol_4/tienda_simulada.dart';
import 'data/services/notificaciones_service.dart';
import 'presentation/Rol_1/catalogo_controller.dart';
import 'presentation/Rol_2/catalogo_view.dart';
import 'presentation/colores_app.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != 'sincronizarInventario') return false;
    // Consulta simulada en este isolate; no modifica el catálogo del isolate UI.
    await Future<void>.delayed(const Duration(seconds: 1));
    debugPrint('EcoMarket: sincronización silenciosa de inventario completada');
    return true;
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await NotificacionesService.instancia.inicializar();
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      'ecomarket-inventario-periodico',
      'sincronizarInventario',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }
  runApp(const EcoMarketApp());
}

class EcoMarketApp extends StatefulWidget {
  const EcoMarketApp({super.key});
  @override
  State<EcoMarketApp> createState() => _EcoMarketAppState();
}

class _EcoMarketAppState extends State<EcoMarketApp> {
  final _controller = CatalogoController(const TiendaSimulada());
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sistema de Inventario',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ColoresApp.carmesi,
        primary: ColoresApp.carmesi,
        onPrimary: Colors.white,
        secondary: ColoresApp.vino,
        onSecondary: Colors.white,
        primaryContainer: ColoresApp.crema,
        onPrimaryContainer: ColoresApp.vino,
        secondaryContainer: ColoresApp.rosaArcilla,
        onSecondaryContainer: ColoresApp.tinta,
        surface: ColoresApp.crema,
        onSurface: ColoresApp.tinta,
        onSurfaceVariant: ColoresApp.vino,
        outline: ColoresApp.rosaArcilla,
      ),
      scaffoldBackgroundColor: const Color(0xFFFFFBF9),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFFFBF9),
        foregroundColor: ColoresApp.tinta,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: ColoresApp.vino.withValues(alpha: .08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ColoresApp.rosaArcilla),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ColoresApp.rosaArcilla),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ColoresApp.carmesi, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          disabledBackgroundColor: ColoresApp.crema,
          disabledForegroundColor: ColoresApp.vino,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ColoresApp.vino,
        foregroundColor: Colors.white,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ColoresApp.tinta,
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    ),
    home: CatalogoView(controller: _controller),
  );
}
