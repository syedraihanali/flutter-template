import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/features/home/presentation/home_screen.dart';

import '../helpers/pump.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('a new user sees the first pages once', (tester) async {
    tester.useScreen(phone);
    final app = TestApp();
    await app.open(tester);
    await tester.wait();
    expect(find.text('Works everywhere'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.wait();
    await tester.tap(find.text('Next'));
    await tester.wait();
    await tester.tap(find.text('Get started'));
    await tester.wait();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.closeApp();

    final again = TestApp(store: app.store);
    await again.open(tester);
    await tester.wait();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.closeApp();
  });
}
