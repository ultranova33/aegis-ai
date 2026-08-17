import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wifi_diagnostic_client/main.dart';

void main() {
  testWidgets('App renders AEGIS WI-FI ENGINE title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: WifiDiagnosticApp(),
      ),
    );

    expect(find.text('AEGIS WI-FI ENGINE'), findsOneWidget);
  });
}
