import 'package:flutter/foundation.dart';

import '../domain/fuente_telemetria.dart';
import '../domain/metrica_dispositivo.dart';

class ControladorTelemetria extends ChangeNotifier {
  final FuenteTelemetria _fuente;
  final String idNodo;
  int _muestra = 0;
  late MetricaDispositivo _metrica = _fuente.leer(idNodo, _muestra);

  ControladorTelemetria(this._fuente, this.idNodo);

  String get latenciaVisible => '${_metrica.latencia.toStringAsFixed(1)} ms';
  String get estadoVisible => _metrica.estatusNodo;

  void reiniciar() => _cargar(0);
  void actualizar() => _cargar(_muestra + 1);

  void _cargar(int muestra) {
    _metrica = _fuente.leer(idNodo, muestra);
    _muestra = muestra;
    notifyListeners();
  }
}
