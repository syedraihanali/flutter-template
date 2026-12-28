import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/auth/auth_tokens.dart';
import 'package:template_flutter/core/auth/session.dart';
import 'package:template_flutter/core/errors/failure.dart';
import 'package:template_flutter/core/feature/app_feature.dart';
import 'package:template_flutter/core/network/api_client.dart';
import 'package:template_flutter/core/network/response_cache.dart';
import 'package:template_flutter/core/storage/secret_store.dart';

import '../helpers/fake_server.dart';
import '../helpers/test_app.dart';

const tokens = AuthTokens(
  accessToken: 'access1',
  refreshToken: 'refresh1',
  userId: '7',
);

final class RecordingFeature extends AppFeature {
  RecordingFeature(this.log);

  final List<String> log;

  @override
  String get name => 'recording';

  @override
  Future<void> onLogin(Ref ref) async => log.add('login');

  @override
  Future<void> onLogout(Ref ref) async {
    log.add('logout');
    throw StateError('a broken feature');
  }
}

/// Has a plugin that never answers.
final class StuckFeature extends AppFeature {
  const StuckFeature();

  @override
  String get name => 'stuck';

  @override
  Future<void> onLogout(Ref ref) => Completer<void>().future;
}

/// Refuses expired tokens and renews them with `refresh1`.
FakeServer serverWithRefresh({FutureOr<Answer> Function()? onRefresh}) =>
    FakeServer((request) async {
      if (request.path == '/auth/refresh') {
        return await onRefresh?.call() ??
            (200, {'access_token': 'access2', 'refresh_token': 'refresh2'});
      }
      return request.headers['Authorization'] == 'Bearer access2'
          ? (200, {'ok': true})
          : (401, {'message': 'expired'});
    });

void main() {
  SessionController session(TestApp app) =>
      app.container.read(sessionProvider.notifier);
  bool isLoggedIn(TestApp app) =>
      app.container.read(sessionProvider).isLoggedIn;

  test('the login survives a restart, only in the encrypted storage', () async {
    final app = TestApp();
    await session(app).restore();
    await session(app).signIn(tokens);
    expect(app.secrets.values.values, ['access1', 'refresh1']);
    expect(app.store.values.values, isNot(contains('access1')));

    final restarted = TestApp(store: app.store, secrets: app.secrets);
    await session(restarted).restore();
    expect(isLoggedIn(restarted), isTrue);
    expect(restarted.container.read(sessionProvider).userId, '7');
  });

  test('a new installation does not find the old login', () async {
    final secrets = MemorySecretStore()..values['access_token'] = 'old';
    final app = TestApp(secrets: secrets);
    await session(app).restore();
    expect(isLoggedIn(app), isFalse);
    expect(secrets.values, isEmpty);
  });

  test('finds the tokens in the usual login answers', () {
    for (final answer in <Object>[
      {
        'token': 'a',
        'user': {'id': 5},
      },
      {
        'data': {'accessToken': 'a', 'user_id': '5'},
      },
      {
        'data': {
          'tokens': {'access_token': 'a'},
          'user': {'uuid': '5'},
        },
      },
    ]) {
      final found = AuthTokens.find(answer);
      expect(found?.accessToken, 'a', reason: '$answer');
      expect(found?.userId, '5', reason: '$answer');
    }
    // The user id is inside of the token (JWT).
    expect(
      AuthTokens.find({'token': 'e30.eyJzdWIiOiJ1c2VyLTkifQ.x'})?.userId,
      'user-9',
    );
    expect(AuthTokens.find({'message': 'ok'}), isNull);
    expect(AuthTokens.find('text'), isNull);
  });

  test('sends the token to our server only', () async {
    final server = FakeServer((_) => (200, {}));
    final app = TestApp(server: server);
    await session(app).signIn(tokens);
    final api = app.read(apiClientProvider);
    await api.get('/x');
    await api.get('https://elsewhere.test/x');
    expect(server.requests.first.headers['Authorization'], 'Bearer access1');
    expect(server.requests.last.headers.containsKey('Authorization'), isFalse);
  });

  test('renews an expired token once and repeats all requests', () async {
    final server = serverWithRefresh();
    final app = TestApp(server: server);
    await session(app).signIn(tokens);
    final api = app.read(apiClientProvider);
    final answers = await Future.wait([
      api.get('/a'),
      api.get('/b'),
      api.post('/c', data: {'x': 1}),
    ]);
    expect(answers, everyElement({'ok': true}));
    expect(
      server.log.where((line) => line == 'POST /auth/refresh'),
      hasLength(1),
    );
    expect(app.secrets.values, {
      'access_token': 'access2',
      'refresh_token': 'refresh2',
    });
    expect(app.container.read(sessionProvider).userId, '7');
  });

  test('repeats an upload after renewing', () async {
    final server = serverWithRefresh();
    final app = TestApp(server: server);
    await session(app).signIn(tokens);
    await app
        .read(apiClientProvider)
        .upload('/photo', files: const [UploadFile('photo', 'pubspec.yaml')]);
    expect(server.log, ['POST /photo', 'POST /auth/refresh', 'POST /photo']);
    expect((server.requests.last.data as FormData).files, hasLength(1));
  });

  test('a refused refresh ends the login, but keeps the data', () async {
    final app = TestApp(server: serverWithRefresh(onRefresh: () => (401, {})));
    await session(app).signIn(tokens);
    await app.read(responseCacheProvider).write('news', {'a': 1});
    await expectLater(
      app.read(apiClientProvider).get('/x'),
      throwsA(
        isA<Failure>().having(
          (failure) => failure.type,
          'type',
          FailureType.sessionExpired,
        ),
      ),
    );
    expect(app.container.read(sessionProvider).isExpired, isTrue);
    expect(app.secrets.values, isEmpty);

    // The same user finds the data again, another one never does.
    await session(app).signIn(tokens);
    expect(await app.read(responseCacheProvider).read('news'), isNotNull);
    await session(app).expire();
    await session(app).signIn(const AuthTokens(accessToken: 'b', userId: '8'));
    expect(await app.read(responseCacheProvider).read('news'), isNull);
  });

  test('stays logged in when the server cannot be reached', () async {
    final app = TestApp(server: serverWithRefresh(onRefresh: () => (500, {})));
    await session(app).signIn(tokens);
    await expectLater(
      app.read(apiClientProvider).get('/x'),
      throwsA(isA<Failure>()),
    );
    expect(isLoggedIn(app), isTrue);
  });

  test('a wrong password is no expired login', () async {
    final app = TestApp(server: FakeServer((_) => (401, {'message': 'Wrong'})));
    await expectLater(
      app.read(apiClientProvider).post('/login'),
      throwsA(
        isA<Failure>()
            .having((f) => f.type, 'type', FailureType.unauthorised)
            .having((f) => f.serverMessage, 'message', 'Wrong'),
      ),
    );
  });

  test('a logout while renewing is not undone', () async {
    final refresh = Completer<Answer>();
    final app = TestApp(
      server: serverWithRefresh(onRefresh: () => refresh.future),
    );
    await session(app).signIn(tokens);
    final request = app.read(apiClientProvider).get('/x');
    unawaited(request.then((_) {}, onError: (_) {}));
    await pumpEventQueue();
    await session(app).logout();
    refresh.complete((200, {'access_token': 'access2'}));
    await expectLater(request, throwsA(isA<Failure>()));
    await pumpEventQueue();
    expect(isLoggedIn(app), isFalse);
    expect(app.secrets.values, isEmpty);
  });

  test('a logout deletes the data and tells every feature', () async {
    final log = <String>[];
    final app = TestApp(
      features: [RecordingFeature(log), RecordingFeature(log)],
    );
    await session(app).signIn(tokens);
    await app.read(responseCacheProvider).write('news', {'a': 1});
    // Right after each other: the last one wins.
    final login = session(app).signIn(tokens);
    await session(app).logout();
    await login;
    expect(isLoggedIn(app), isFalse);
    expect(app.secrets.values, isEmpty);
    expect(await app.read(responseCacheProvider).read('news'), isNull);
    expect(log.where((line) => line == 'logout'), hasLength(2));
  });

  test('a feature that never answers does not stop the logout', () async {
    final app = TestApp(features: const [StuckFeature()]);
    await session(app).signIn(tokens);
    // Every wait of the app is over at once.
    await runZoned(
      () => session(app).logout(),
      zoneSpecification: ZoneSpecification(
        createTimer: (self, parent, zone, _, callback) =>
            parent.createTimer(zone, Duration.zero, callback),
      ),
    ).timeout(const Duration(seconds: 3));
    expect(isLoggedIn(app), isFalse);
    expect(app.secrets.values, isEmpty);
  });

  test('data from before the first login stays', () async {
    final app = TestApp();
    await app.read(responseCacheProvider).write('news', {'a': 1});
    await session(app).signIn(tokens);
    expect(await app.read(responseCacheProvider).read('news'), isNotNull);
  });

  test('dates in the database are UTC', () async {
    final app = TestApp();
    await app.read(responseCacheProvider).write('news', {'a': 1});
    final saved = await app.read(responseCacheProvider).read('news');
    expect(saved!.savedAt.isUtc, isTrue);
  });
}
