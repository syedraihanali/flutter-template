import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/constants/app_constants.dart';
import 'package:template_flutter/helpers/all_routes.dart';
import 'package:template_flutter/helpers/navigation_service.dart';
import 'package:template_flutter/features/example/presentation/example.dart';
import 'package:template_flutter/main.dart';

import 'helpers/fake_api.dart';
import 'helpers/test_helpers.dart';

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());

  Future<void> startApp(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MyApp());
      await Future.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
  }

  testWidgets('opens on the start screen with the app name', (tester) async {
    await startApp(tester);
    expect(find.text(kAppName), findsOneWidget);
    expect(find.text('This is a template'), findsOneWidget);
  });

  testWidgets('back button asks before closing the app', (tester) async {
    await startApp(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Do you want to exit the app?'), findsOneWidget);

    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.text('Do you want to exit the app?'), findsNothing);
    expect(find.text(kAppName), findsOneWidget);
  });

  testWidgets('the example route opens', (tester) async {
    FakeApi((_) => (200, {'data': []}));
    await startApp(tester);
    NavigationService.navigateTo(Routes.exampleScreen);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ExampleScreen), findsOneWidget);
  });
}
