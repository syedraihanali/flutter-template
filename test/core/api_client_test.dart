import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/errors/failure.dart';
import 'package:template_flutter/core/network/api_client.dart';

import '../helpers/fake_server.dart';
import '../helpers/test_app.dart';

Matcher failsWith(FailureType type, {String? message}) => throwsA(
  isA<Failure>()
      .having((failure) => failure.type, 'type', type)
      .having((failure) => failure.serverMessage, 'message', message),
);

void main() {
  late FakeServer server;
  late ApiClient api;

  setUp(() {
    server = FakeServer();
    api = TestApp(server: server).read(apiClientProvider);
  });

  test('every 2xx answer becomes JSON, whatever its body', () async {
    for (final (body, expected) in <(Object, Object)>[
      ({'id': 1}, {'id': 1}),
      (
        [1, 2],
        {
          'data': [1, 2],
        },
      ),
      ('', <String, Object>{}),
      ('plain text', <String, Object>{}),
    ]) {
      server.answer = (_) => (body == 'plain text' ? 204 : 201, body);
      if (body == 'plain text') {
        // Not JSON although the header says so.
        await expectLater(api.get('/x'), throwsA(isA<Failure>()));
      } else {
        expect(await api.get('/x'), expected, reason: '$body');
      }
    }
  });

  test('a 200 that says it failed is a failure', () async {
    server.answer = (_) => (200, {'success': false, 'message': 'No stock'});
    await expectLater(
      api.get('/x'),
      failsWith(FailureType.validation, message: 'No stock'),
    );
    server.answer = (_) => (200, {'status': false, 'message': 'No stock'});
    await expectLater(
      api.get('/x'),
      failsWith(FailureType.validation, message: 'No stock'),
    );
    // "status" is often a normal field.
    server.answer = (_) => (200, {'status': false, 'id': 1});
    expect(await api.get('/x'), {'status': false, 'id': 1});
  });

  test('status codes become failure types', () async {
    for (final MapEntry(key: code, value: type) in {
      400: FailureType.validation,
      401: FailureType.unauthorised,
      403: FailureType.forbidden,
      404: FailureType.notFound,
      409: FailureType.conflict,
      413: FailureType.tooLarge,
      422: FailureType.validation,
      418: FailureType.unknown,
      500: FailureType.server,
    }.entries) {
      server.answer = (_) => (code, {'message': 'Reason $code'});
      await expectLater(
        api.get('/x'),
        failsWith(type, message: 'Reason $code'),
        reason: '$code',
      );
    }
  });

  test('field errors are found in the usual shapes', () {
    expect(
      Failure.fieldsIn({
        'errors': {
          'email': ['Already used'],
        },
      }),
      {'email': 'Already used'},
    );
    expect(
      Failure.fieldsIn({
        'errors': [
          {'field': 'email', 'message': 'Already used'},
        ],
      }),
      {'email': 'Already used'},
    );
    expect(
      Failure.fieldsIn({
        'email': ['Already used'],
        'message': 'Invalid',
      }),
      {'email': 'Already used'},
    );
    expect(Failure.fieldsIn('<html>'), isEmpty);
    expect(Failure.messageIn({'message': '<html>...</html>'}), isNull);
  });

  test(
    'a lost connection, bad data and no server have their own type',
    () async {
      server.isOffline = true;
      await expectLater(api.get('/x'), failsWith(FailureType.noInternet));
      server
        ..isOffline = false
        ..answer = (_) => (200, '{"broken":');
      await expectLater(api.get('/x'), throwsA(isA<Failure>()));
      await expectLater(
        TestApp().read(apiClientProvider).get('/x'),
        failsWith(FailureType.noServer),
      );
    },
  );

  test('sends language and version, leaves out empty query values', () async {
    server.answer = (_) => (200, {});
    await api.get('/x', query: {'page': 1, 'filter': null});
    final request = server.requests.single;
    expect(request.uri.toString(), '${TestApp.url}/x?page=1');
    expect(request.headers['Accept-Language'], 'en');
    expect(request.headers['X-App-Version'], '1.2.3');
  });

  test('repeats a safe request when the server is busy', () async {
    server
      ..headers = {'retry-after': '0'}
      ..answer = (_) => server.requests.length < 3 ? (503, {}) : (200, {});
    await api.get('/x');
    expect(server.requests, hasLength(3));
  });

  test('never repeats a request that could happen twice', () async {
    server
      ..headers = {'retry-after': '0'}
      ..answer = (_) => (503, {});
    await expectLater(api.post('/orders'), throwsA(isA<Failure>()));
    expect(server.requests, hasLength(1));

    server.requests.clear();
    await expectLater(
      api.post('/orders', idempotencyKey: 'abc'),
      throwsA(isA<Failure>()),
    );
    expect(server.requests, hasLength(3));
    expect(server.requests.last.headers['Idempotency-Key'], 'abc');
  });

  test('cancelAll stops running requests only', () async {
    final answer = Completer<Answer>();
    server.answer = (_) => answer.future;
    final running = api.get('/slow');
    await pumpEventQueue();
    api.cancelAll();
    await expectLater(running, failsWith(FailureType.cancelled));
    server.answer = (_) => (200, {'ok': true});
    expect(await api.get('/x'), {'ok': true});
    answer.complete((200, <String, Object>{}));
  });

  test('upload sends fields and files', () async {
    server.answer = (_) => (200, {'url': 'https://x.test/1.png'});
    final progress = <double>[];
    final json = await api.upload(
      '/photos',
      files: const [UploadFile('photo', 'pubspec.yaml', name: 'a.png')],
      fields: {'title': 'Cat', 'album': null},
      onProgress: progress.add,
    );
    final form = server.requests.single.data as FormData;
    expect(json['url'], 'https://x.test/1.png');
    expect(form.fields.single.value, 'Cat');
    expect(form.files.single.value.filename, 'a.png');
  });
}
