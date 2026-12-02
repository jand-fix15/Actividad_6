import 'metrica_dispositivo.dart';

abstract interface class FuenteTelemetria {
  MetricaDispositivo leer(String idNodo, int muestra);
}
