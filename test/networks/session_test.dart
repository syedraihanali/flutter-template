import 'dart:collection';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_flutter/constants/app_constants.dart';
import 'package:template_flutter/helpers/di.dart';
import 'package:template_flutter/helpers/loading_helper.dart';
import 'package:template_flutter/helpers/navigation_service.dart';
import 'package:template_flutter/helpers/session.dart';
import 'package:template_flutter/networks/api_acess.dart';
import 'package:template_flutter/networks/dio/dio.dart';
import 'package:template_flutter/networks/endpoints.dart';

import '../helpers/fake_api.dart';
import '../helpers/test_helpers.dart';

/// Every call throws, like a phone with a damaged key.
class _BrokenStorage extends MapBase<String, String> {
  Never _fail() => throw PlatformException(code: 'damaged');
  @override
  Iterable<String> get keys => _fail();
  @override
  String? operator [](Object? key) => _fail();
  @override
  void operator []=(String key, String value) => _fail();
  @override
  void clear() => _fail();
  @override
  String? remove(Object? key) => _fail();
}

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());
  setUp(() async => await Session.logout());

  String? sentToken(RequestOptions request) =>
      request.headers['Authorization'];

  /// Accepts only [valid]. The refresh endpoint answers with [refresh].
  FakeApi server(String valid, (int, Object) Function() refresh) =>
      FakeApi((request) async {
        await Future.delayed(const Duration(milliseconds: 5));
        if (request.path == Endpoints.refreshToken()) return refresh();
        return sentToken(request) == 'Bearer $valid'
            ? (200, {'ok': true})
            : (401, {});
      });

  int refreshes(FakeApi api) =>
      api.requests.where((r) => r.path == Endpoints.refreshToken()).length;

  test('keeps the tokens in the encrypted storage only, across restarts', () async {
    await Session.save(accessToken: 'a', refreshToken: 'r');
    expect(await secureData.readAll(),
        {kKeyAccessToken: 'a', kKeyRefreshToken: 'r'});
    expect(appData.getValues().toString(), isNot(contains('a,')));

    FlutterSecureStorage.setMockInitialValues(
        {kKeyAccessToken: 'a2', kKeyRefreshToken: 'r2'});
    await Session.load(); // like a restart
    expect((Session.accessToken, Session.refreshToken), ('a2', 'r2'));

    await Session.logout();
    expect(await secureData.readAll(), isEmpty);
  });

  test('a new installation does not find the old login', () async {
    FlutterSecureStorage.setMockInitialValues({kKeyAccessToken: 'old'});
    await appData.remove(kKeyfirstTime);
    await Session.load();
    expect(Session.isLoggedIn, isFalse);
    expect(await secureData.readAll(), isEmpty);
  });

  test('storage that cannot be read means logged out, not a crash', () async {
    FlutterSecureStorage.setMockInitialValues(_BrokenStorage());
    await Session.load();
    expect(Session.isLoggedIn, isFalse);
    await Session.save(accessToken: 'a'); // works until the next restart
    expect(Session.isLoggedIn, isTrue);
    await Session.logout();
    expect(Session.isLoggedIn, isFalse);
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('a logout right after a login wins', () async {
    final Future<void> saving = Session.save(accessToken: 'a');
    final Future<void> deleting = Session.logout();
    await Future.wait([saving, deleting]);
    expect(await secureData.readAll(), isEmpty);
  });

  test('finds the tokens in the usual login responses', () async {
    for (final Map body in [
      {'access_token': 'a', 'refresh_token': 'r'},
      {'data': {'token': 'a', 'refreshToken': 'r'}},
      {'data': {'tokens': {'accessToken': 'a', 'refresh_token': 'r'}}},
    ]) {
      await Session.logout();
      expect(await Session.saveFrom(body), isTrue, reason: '$body');
      expect((Session.accessToken, Session.refreshToken), ('a', 'r'));
      expect(Session.isLoggedIn, isTrue);
    }
    expect(await Session.saveFrom({'message': 'hi'}), isFalse);
  });

  test('sends the token to our server only', () async {
    await Session.save(accessToken: 'a');
    final FakeApi api = FakeApi((_) => (200, {}));
    await getHttp('/x');
    await getHttp('https://other.example.org/x');
    expect(api.requests.map(sentToken), ['Bearer a', null]);
  });

  test('renews an expired token once and repeats all waiting requests',
      () async {
    await Session.save(accessToken: 'old', refreshToken: 'r1');
    final FakeApi api =
        server('new', () => (200, {'access_token': 'new', 'refresh_token': 'r2'}));

    final List<Response> answers = await Future.wait(
        [getHttp('/a'), getHttp('/b'), postHttp('/c', {'x': 1})]);

    expect(answers.map((r) => r.data), everyElement({'ok': true}));
    expect(refreshes(api), 1);
    expect((Session.accessToken, Session.refreshToken), ('new', 'r2'));
    final RequestOptions refresh =
        api.requests.firstWhere((r) => r.path == Endpoints.refreshToken());
    expect(refresh.data, {'refresh_token': 'r1'});
    expect(sentToken(refresh), isNull);
  });

  test('repeats an upload after renewing', () async {
    await Session.save(accessToken: 'old', refreshToken: 'r1');
    server('new', () => (200, {'token': 'new'}));
    final Response answer = await postHttp(
        '/upload',
        FormData.fromMap(
            {'file': MultipartFile.fromBytes([1, 2, 3], filename: 'a.png')}));
    expect(answer.data, {'ok': true});
    expect(Session.refreshToken, 'r1'); // none given: the old one stays
  });

  test('logs out when the refresh token is refused or renewing does not help',
      () async {
    await Session.save(accessToken: 'old', refreshToken: 'r1');
    FakeApi api = server('new', () => (401, {}));
    await expectLater(getHttp('/a'), throwsA(isA<DioException>()));
    expect((Session.isLoggedIn, Session.refreshToken), (false, null));

    await Session.save(accessToken: 'old', refreshToken: 'r1');
    api = server('other', () => (200, {'token': 'still wrong'}));
    await expectLater(getHttp('/a'), throwsA(isA<DioException>()));
    expect((Session.isLoggedIn, refreshes(api)), (false, 1));
  });

  test('a login without refresh token does not break the next one', () async {
    await Session.save(accessToken: 'old');
    server('new', () => (200, {'token': 'new'}));
    await expectLater(getHttp('/a'), throwsA(isA<DioException>()));
    expect(Session.isLoggedIn, isFalse);

    await Session.save(accessToken: 'old', refreshToken: 'r1');
    // The same client as above, on purpose.
    expect((await getHttp('/a')).data, {'ok': true});
  });

  test('stays logged in when the server cannot be reached while renewing',
      () async {
    await Session.save(accessToken: 'old', refreshToken: 'r1');
    server('new', () => (503, {}));
    await expectLater(getHttp('/a'), throwsA(isA<DioException>()));
    expect(Session.isLoggedIn, isTrue);
    server('new', () => (200, {'token': 'new'}));
    expect((await getHttp('/a')).data, {'ok': true});
  });

  test('a logout while renewing is not undone', () async {
    await Session.save(accessToken: 'old', refreshToken: 'r1');
    server('new', () => (200, {'token': 'new'}));
    final Future<Object?> request = getHttp('/a')
        .then<Object?>((r) => r, onError: (error) => error);
    await Future.delayed(const Duration(milliseconds: 8)); // renewing now
    await Session.logout();
    expect(await request, isA<DioException>());
    await Future.delayed(const Duration(milliseconds: 30));
    expect((Session.isLoggedIn, Session.accessToken), (false, null));
  });

  testWidgets('an expired login closes all screens and clears the data',
      (tester) async {
    await tester.pumpWidget(
        testableWidget(const Scaffold(body: Text('First screen'))));
    for (final String name in ['Second', 'Third']) {
      NavigationService.navigatorKey.currentState!.push(
          MaterialPageRoute(builder: (_) => Scaffold(body: Text(name))));
      await tester.pumpAndSettle();
    }
    appData.write(kKeyUser, 'Ali');
    Session.save(accessToken: 'old');
    getExampleRxObj.dataFetcher.add({'data': 'private'});

    // Behind the blocking loader, which must not close the new screen.
    FakeApi((_) => (401, {}));
    postExampleRxObj.postExample(title: 'x').waitingForFutureWithoutBg();
    getExampleRxObj.fetchExamples();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('First screen'), findsOneWidget);
    expect(find.text('Third', skipOffstage: false), findsNothing);
    expect(NavigationService.canGoBack, isFalse);
    expect(find.text('Logged out'), findsOneWidget); // and only one message
    expect(find.text('Error'), findsNothing);
    expect(getExampleRxObj.hasData, isFalse);
    expect(appData.read(kKeyUser), isNull);
    expect(Session.isLoggedIn, isFalse);
    // Let the storage finish: it was started outside the clock of the test.
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(seconds: 6));
  });
}
