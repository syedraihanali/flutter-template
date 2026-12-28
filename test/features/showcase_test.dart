import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/core.dart';

import '../helpers/pump.dart';
import '../helpers/started_app.dart';

void main() {
  for (final (environment, isVisible) in [
    (AppEnvironment.dev, true),
    (AppEnvironment.prod, false),
  ]) {
    testWidgets('the showcase in ${environment.name}', (tester) async {
      tester.useScreen(phone);
      final app = startedApp(config: AppConfig(environment: environment));
      await app.open(tester, path: Routes.showcase);
      expect(find.text('Showcase'), isVisible ? findsOneWidget : findsNothing);
      await tester.closeApp();
    });
  }
}
