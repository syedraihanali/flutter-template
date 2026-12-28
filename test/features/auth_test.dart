import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/auth/data/auth_repository.dart';
import 'package:template_flutter/features/auth/presentation/login_screen.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';
import '../helpers/test_app.dart';

void main() {
  const withLogin = AppConfig(apiUrl: TestApp.url, requiresLogin: true);

  Answer answer(String path, Object? body) => switch (path) {
    '/auth/login' when (body! as Map)['password'] == 'right' => (
      200,
      {
        'access_token': 'token',
        'user': {'id': 7},
      },
    ),
    '/auth/login' => (401, {'message': 'Wrong email or password.'}),
    '/auth/register' => (
      422,
      {
        'errors': {
          'email': ['This email is already used.'],
        },
      },
    ),
    _ => (200, {'data': <Object>[]}),
  };

  FakeServer server() => FakeServer((r) => answer(r.path, r.data));

  /// Taps a button that sends a request, and gives the request real time.
  Future<void> tapAndWait(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(AppButton, label));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.wait();
  }

  testWidgets('the login comes first and leads to the wanted page', (
    tester,
  ) async {
    tester.useScreen(phone);
    final app = startedApp(server: server(), config: withLogin);
    await app.open(tester, path: Routes.settings);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tapAndWait(tester, 'Log in');
    expect(
      find.text('Please enter a valid email address.'),
      findsNothing,
      reason: 'an empty field is missing, not wrong',
    );
    expect(find.text('Please fill this in.'), findsNWidgets(2));

    final fields = find.byType(EditableText);
    await tester.enterText(fields.first, 'ada@example.com');
    await tester.enterText(fields.last, 'wrong');
    await tapAndWait(tester, 'Log in');
    expect(find.text('Wrong email or password.'), findsOneWidget);

    await tester.enterText(fields.last, 'right');
    await tapAndWait(tester, 'Log in');
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Appearance'), findsOneWidget);
    expect(app.container.read(sessionProvider).userId, '7');
    await tester.closeApp();
  });

  testWidgets('the server says which field is wrong', (tester) async {
    tester.useScreen(phone);
    final app = startedApp(server: server(), config: withLogin);
    await app.open(tester, path: Routes.register);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'Ada');
    await tester.enterText(fields.at(1), 'ada@example.com');
    await tester.enterText(fields.at(2), 'long enough');
    await tapAndWait(tester, 'Sign up');
    expect(find.text('This email is already used.'), findsOneWidget);
    await tester.closeApp();
  });

  testWidgets('without a server nobody is asked to log in', (tester) async {
    tester.useScreen(phone);
    await startedApp().open(tester, path: Routes.settings);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.text('Account'), findsNothing);
    await tester.closeApp();
  });

  test('"from" never leads out of the app', () async {
    final app = startedApp(server: server(), config: withLogin);
    await app.container
        .read(sessionProvider.notifier)
        .signIn(const AuthTokens(accessToken: 'a'));
    final router = app.read(routerProvider);
    for (final (from, page) in [
      (Routes.settings, Routes.settings),
      ('https://evil.example', Routes.home),
      ('//evil.example', Routes.home),
    ]) {
      final address = Uri(path: Routes.login, queryParameters: {'from': from});
      router.go('$address');
      await pumpEventQueue();
      expect(
        router.routeInformationProvider.value.uri.path,
        anyOf(page, Routes.login),
        reason: from,
      );
    }
  });

  test('requests to the login part of the server', () async {
    final app = startedApp(server: server());
    final auth = app.read(authRepositoryProvider);
    final tokens = await auth.login(email: 'a@b.co', password: 'right');
    expect((tokens.accessToken, tokens.userId), ('token', '7'));
    await auth.sendResetLink('a@b.co');
    await auth.deleteAccount();
    await expectLater(
      auth.register(name: 'A', email: 'a@b.co', password: '12345678'),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.fields,
          'fields',
          contains('email'),
        ),
      ),
    );
    expect(app.server.log, [
      'POST /auth/login',
      'POST /auth/forgot-password',
      'DELETE /auth/account',
      'POST /auth/register',
    ]);
  });
}
