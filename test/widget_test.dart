import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:suapin_mobile/modules/authentication/screens/landing_screen.dart';
import 'package:suapin_mobile/modules/challenge/ui/ch_ui.dart';

void main() {
  testWidgets('SuapinApp smoke test', (WidgetTester tester) async {
    final theme = ChThemeController();
    addTearDown(theme.dispose);
    await tester.pumpWidget(
      ChScope(controller: theme, child: const MaterialApp(home: LandingScreen())),
    );
    expect(find.text('Daftar gratis'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
