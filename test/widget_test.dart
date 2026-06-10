import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferoute/main.dart';

void main() {
  testWidgets('SafeRouteApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Cambiado de MyApp a SafeRouteApp
    await tester.pumpWidget(const SafeRouteApp());

    // Verificamos que la aplicación inicie (buscando el MaterialApp o algún widget base)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
