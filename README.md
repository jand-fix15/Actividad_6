# EcoMarket App

Práctica de laboratorio del 6 de noviembre de 2026. Sistema de inventario con catálogo, filtros, desglose de carrito, checkout y seguimiento de entregas. Flutter Material 3, sin paquetes adicionales.

## Ejecutar

```powershell
flutter pub get
flutter run -d chrome
```

Para Android conecta un dispositivo o inicia un emulador y ejecuta `flutter run`. Para validar: `flutter analyze`, `flutter test` y `flutter build web`.

## Validación y pruebas

Se requiere Flutter con Dart compatible con `^3.13.5`, como indica `pubspec.yaml`. Desde la raíz del proyecto:

```powershell
flutter pub get
flutter analyze
flutter test
# Ejecutar únicamente las pruebas de EcoMarket:
flutter test test/ecomarket_test.dart
```

Las pruebas cubren stock, totales, pago duplicado, conservación del carrito ante fallos, validación de datos, reintento desde checkout y catálogo a 320, 600 y 1200 px. Usan un repositorio simulado; no necesitan una API ni GPS real. En pruebas de widgets las imágenes de red pueden usar su alternativa visual. `test/widget/telemetria_widget_test.dart` conserva las pruebas de la actividad de telemetría.

## Actividad 6 Pruebas automatizadas

- `test/unit/catalogo_controller_test.dart`: tres pruebas con `group`, `test` y comentarios AAA. Comprueban estado inicial, suma exacta de dos productos y rechazo del pago con carrito vacío.
- `test/widget/catalogo_widget_test.dart`: dos pruebas con `testWidgets`, `pumpWidget`, `find.text`, `tap` y `pump`. Verifican título, Badge en 0 y cambio visual a 1 al agregar.
- `test/support/tienda_en_memoria.dart`: repositorio aislado con datos deterministas. El controlador llama `unidades` al total de artículos y guarda el monto en `totalCentavos` para evitar errores monetarios.

La rama `feature/pruebas-automatizadas` se creó desde `develop` y recibió un avance rápido a la actividad anterior para conservar las notificaciones. Las pruebas adicionales anteriores se mantienen.

### Pasos manuales para finalizar la entrega

1. Abre esta carpeta en VS Code y selecciona Terminal > Nueva terminal.
2. Ejecuta `git branch --show-current`; debe indicar `feature/pruebas-automatizadas`.
3. Ejecuta `flutter test`. No necesitas emulador ni teléfono. Espera `All tests passed!` y comprueba que no aparezcan fallos ni pruebas omitidas.
4. Si los avisos informativos de versiones dificultan la captura, limpia con `cls` y ejecuta `flutter test --no-pub`. Este comando ejecuta la misma suite sin resolver dependencias otra vez.
5. Amplía la terminal y usa Windows + Shift + S para capturar el resultado real; guarda la imagen para la entrega.
6. Revisa `git status --short` y `git diff`. No incluyas archivos generados de `android/.kotlin/`.
7. Agrega los cambios de la actividad con `git add README.md lib/presentation/Rol_2/catalogo_view.dart test`.
8. Ejecuta `git commit -m "test: implementar suite de pruebas unitarias y de widgets con patron AAA"`.
9. Comprueba `git log -1 --oneline` y entrega el proyecto y la captura por el medio indicado por tu docente. El documento no exige publicar en GitHub.

El checkout admite nombres de 3 a 80 caracteres con al menos tres letras, acentos, espacios, guiones y apóstrofes; correos de hasta 254 caracteres con dominio válido; teléfonos nacionales de 10 dígitos con espacios, paréntesis o guiones; y direcciones de 10 a 160 caracteres después de normalizar espacios y saltos de línea. El teléfono no incluye prefijo internacional. Estas comprobaciones son de formato: no verifican que el correo, teléfono o domicilio existan.

El pago es una demostración: los datos del formulario se validan localmente y no se guardan ni se envían a un servidor. Si falla la confirmación simulada, el formulario permite reintentar y conserva el carrito y el inventario.

## Carpetas por rol y capas

- `lib/domain/Rol_1`: Producto inmutable, dinero en centavos, contrato de repositorio y posición de entrega. Sin dependencias de Flutter.
- `lib/presentation/Rol_1`: CatalogoController, estado temporal en RAM y Observer con ChangeNotifier. Stock y carrito expuestos como colecciones no modificables.
- `lib/presentation/Rol_2`: catálogo de inventario con filtros, tarjetas responsivas, desglose fijo del carrito y ListenableBuilder.
- `lib/presentation/colores_app.dart`: paleta carmesí, vino, crema, rosa arcilla y tinta aplicada a la interfaz.
- `lib/presentation/Rol_3`: checkout con GlobalKey<FormState>, TextFormField y expresiones regulares. Bloqueo del formulario y navegación durante el pago.
- `lib/data/Rol_4`: repositorio simulado; Futures de un segundo y GPS cada tres segundos.
- `lib/presentation/Rol_4`: StreamBuilder con espera, error, progreso, coordenadas y entrega completada.
- `lib/main.dart`: composición de dependencias y punto de entrada de EcoMarket.

Los roles se anidan dentro de las capas para cumplir ambas organizaciones sin mezclar dominio, datos y widgets. La actividad anterior se conserva en `lib/app_telemetria.dart` y sus archivos originales.

## Requisitos funcionales y demostración

| RF | Comportamiento | Verificación |
| --- | --- | --- |
| RF01 | Catálogo asíncrono con espera, error y reintento | Abrir la app; espera simulada de 1 segundo |
| RF02 | Categorías y catálogo responsivo | Seleccionar chips, cambiar tamaño de ventana |
| RF03 | Imágenes con cargador y alternativa si falla la red | Sin conexión aparece un icono ecológico |
| RF04 | Agregar al carrito sin superar el stock | El mouse óptico inicia agotado; el botón queda desactivado. Los demás productos no superan sus existencias |
| RF05 | Cantidades y total exacto en centavos | Modificar cantidades en checkout y comprobar suma |
| RF06 | Nombre, correo, teléfono y dirección válidos | Confirmar vacío; se muestran errores rojos |
| RF07 | Pago simulado atómico y sin duplicados | Confirmar datos válidos; botón bloqueado mientras espera |
| RF08 | Descontar stock y vaciar carrito después del éxito | Comprar una laptop o una silla gamer; su stock queda en cero |
| RF09 | Conservar inventario y carrito ante fallo | Prueba automatizada con repositorio que falla |
| RF10 | Reabastecimiento reactivo | Rellenar Stock añade 5 por producto y permite volver a comprar |
| RF11 | GPS sincronizado y fin de entrega | Después de comprar se muestra 5 a 0 min en intervalos de 3 s |

El total incluye envío gratuito. No se solicitan tarjetas ni se hacen cargos. El GPS es una ruta simulada, no requiere permisos de ubicación. Una nueva compra muestra el seguimiento del pedido más reciente. Inventario y carrito persisten únicamente durante la sesión en RAM, como exige la práctica.

## Entrega y defensa

El proyecto cuenta con un repositorio Git. Para la entrega académica, cada integrante debe crear commits de sus cambios verificados y subirlos al repositorio del equipo. Si se requiere acceso del docente, añadirlo con su usuario real. `build/` y `.dart_tool/` ya están ignorados. Cada integrante debe registrar sus contribuciones reales.

Prueba en vivo sugerida: agregar productos, comprobar total, provocar validaciones, confirmar pedido, observar carrito vacío y descuento de inventario, esperar entrega, agotar un artículo y reabastecerlo. Los tiempos del GPS representan minutos simulados, avanzando uno por ciclo de tres segundos.

## Actividad 5 Notificaciones y Release

Implementación para Android. En web y escritorio el catálogo continúa funcionando,
pero las notificaciones y Workmanager de esta práctica se omiten.

### Demostración paso a paso

1. Conecta un teléfono Android con depuración USB activada y acepta la autorización del equipo.
2. Ejecuta `flutter devices` y comprueba que aparezca el teléfono.
3. Ejecuta `flutter run --release -d ID_DEL_TELEFONO` sustituyendo el ID.
4. Agrega un producto, abre el carrito y completa los datos válidos.
5. Confirma el pago y acepta el permiso de notificaciones cuando Android lo solicite.
6. Comprueba que la notificación indique el total que mostraba el carrito.
7. Si no aparece el banner, revisa Ajustes > Aplicaciones > EcoMarket > Notificaciones
   y habilita el canal Confirmación de Pedidos, sonido y ventanas emergentes.
   Desactiva No molestar durante la demostración. El sistema controla el banner final.
8. Muestra el archivo `build/app/outputs/flutter-apk/app-release.apk` al profesor.

También puedes copiar el APK al teléfono e instalarlo permitiendo instalaciones desde
esa fuente cuando Android lo solicite. No es necesario volver a compilar para mostrarlo.
El APK usa la firma de depuración configurada en el proyecto: sirve para esta práctica;
la distribución en una tienda requiere una clave de firma propia.

### Defensa oral

- `POST_NOTIFICATIONS` se declara en el manifiesto y se solicita en ejecución para Android 13 o superior.
- El canal usa `Importance.max` y la notificación `Priority.high` para solicitar el banner flotante.
- El total se captura antes de confirmar el pedido, porque el pago vacía el carrito.
- Workmanager ejecuta una simulación silenciosa cada 15 minutos como mínimo y solo con red conectada.
  Android decide cuándo ejecutarla según batería, Doze y otras restricciones; no es un cronómetro exacto.
- El callback se ejecuta en otro isolate: no comparte el controlador ni las variables de la pantalla.
  La tarea simula una consulta; no modifica el inventario en RAM del catálogo.
- `@pragma('vm:entry-point')` conserva el callback invocado por código nativo durante la optimización Release.
- Release compila Dart anticipadamente (AOT) para el dispositivo y genera el APK instalable.

### Git de la actividad

La rama `develop` se creó desde el estado original de `main`, pues no existía.
La implementación está en `feature/notificaciones-release`, creada desde `develop`.
La actividad requiere repositorio Git local, rama y commit. No pide GitHub ni un remoto.
