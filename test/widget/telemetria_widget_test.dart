import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_appac/domain/metrica_dispositivo.dart';
import 'package:flutter_appac/app_telemetria.dart';

void main() {
  test('rechaza latencia negativa y estados inválidos', () {
    expect(
      () => MetricaDispositivo('MX-01', -1, 'Óptimo'),
      throwsAssertionError,
    );
    expect(() => MetricaDispositivo('MX-01', 0, 'Otro'), throwsAssertionError);
  });

  testWidgets('actualiza ambos indicadores al tomar muestras', (tester) async {
    await tester.pumpWidget(const AppTelemetria());
    for (final (latencia, estado) in [
      ('18.4 ms', 'Óptimo'),
      ('63.7 ms', 'Alerta'),
      ('128.2 ms', 'Crítico'),
      ('18.4 ms', 'Óptimo'),
    ]) {
      expect(find.text(latencia), findsOneWidget);
      expect(find.text(estado), findsOneWidget);
      await tester.tap(find.text('Tomar muestra'));
      await tester.pumpAndSettle();
    }
  });
}
