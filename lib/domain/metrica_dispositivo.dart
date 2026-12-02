class MetricaDispositivo {
  final String idNodo;
  final double _latenciaCpu;
  final String estatusNodo;

  MetricaDispositivo(this.idNodo, this._latenciaCpu, this.estatusNodo)
    : assert(
        _latenciaCpu >= 0.0,
        'La latencia de procesamiento no puede ser negativa.',
      ),
      assert(const ['Óptimo', 'Alerta', 'Crítico'].contains(estatusNodo));

  double get latencia => _latenciaCpu;
}
