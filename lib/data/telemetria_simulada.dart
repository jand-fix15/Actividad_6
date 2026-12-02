import '../domain/fuente_telemetria.dart';
import '../domain/metrica_dispositivo.dart';

class TelemetriaSimulada implements FuenteTelemetria {
  const TelemetriaSimulada();

  @override
  MetricaDispositivo leer(String idNodo, int muestra) {
    const latencias = [18.4, 63.7, 128.2];
    const estados = ['Óptimo', 'Alerta', 'Crítico'];
    final indice = muestra % latencias.length;
    return MetricaDispositivo(idNodo, latencias[indice], estados[indice]);
  }
}
