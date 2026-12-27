import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/helpers/session.dart';
import 'package:template_flutter/networks/dio/dio.dart';
import 'package:template_flutter/networks/exception_handler/failure.dart';

import '../helpers/fake_api.dart';
import '../helpers/test_helpers.dart';

void main() {
  setUpAll(() async => await setUpTestDependencies());
  tearDownAll(() async => await tearDownTestDependencies());

  Future<Map> get() async => (await getHttp('/x')).toMap();

  Future<Failure> failure(int code, Object body) async {
    FakeApi((_) => (code, body));
    try {
      await get();
    } catch (error) {
      return Failure.from(error);
    }
    fail('$code $body did not fail');
  }

  test('every 2xx answer is a success, whatever its body', () async {
    for (final (int code, Object body, Map expected) in [
      (200, {'a': 1}, {'a': 1}),
      (202, {'a': 1}, {'a': 1}),
      (204, '', {}),
      (200, '', {}),
      (200, [1, 2], {'data': [1, 2]}),
      (200, {'status': false, 'id': 7}, {'status': false, 'id': 7}),
    ]) {
      FakeApi((_) => (code, body));
      expect(await get(), expected, reason: '$code $body');
    }
  });

  test('a 200 that says it failed is a failure', () async {
    expect((await failure(200, {'success': false, 'message': 'Sold out'})).message,
        'Sold out');
    expect((await failure(200, {'status': false, 'message': 'Sold out'})).message,
        'Sold out');
  });

  test('shows the reason the server gave', () async {
    for (final (Map body, String expected) in [
      ({'message': 'Real reason'}, 'Real reason'),
      ({'message': ['Email is taken']}, 'Email is taken'),
      ({'error': {'message': 'Card declined'}}, 'Card declined'),
      ({'message': '', 'error': 'Real reason'}, 'Real reason'),
      ({'message': {'x': 1}, 'detail': 'Real reason'}, 'Real reason'),
      (
        {
          'message': 'The given data was invalid.',
          'errors': {
            'email': ['Email is taken']
          }
        },
        'Email is taken'
      ),
      ({'message': '<html>stack trace</html>'}, 'Validation failed.'),
      ({}, 'Validation failed.'),
    ]) {
      expect((await failure(422, body)).message, expected, reason: '$body');
    }
  });

  test('a 401 means different things with and without a login', () async {
    expect((await failure(401, {})).message, contains('login details'));
    await Session.save(accessToken: 'old');
    expect(Session.isLoggedIn, isTrue);
    expect((await failure(401, {})).type,
        anyOf(FailureType.unauthorised, FailureType.cancelled));
    expect(Session.isLoggedIn, isFalse);
  });

  test('lost connection, timeout and bad data have their own type', () async {
    final RequestOptions request = RequestOptions();
    expect(
        Failure.from(DioException.connectionError(
                requestOptions: request, reason: 'offline'))
            .type,
        FailureType.noInternet);
    expect(
        Failure.from(DioException.receiveTimeout(
                timeout: Duration.zero, requestOptions: request))
            .type,
        FailureType.timeout);
    expect((await failure(200, 'not json')).type, FailureType.badData);
    expect((await failure(500, {})).type, FailureType.server);
  });

  test('leaves out empty query values', () async {
    final FakeApi server = FakeApi((_) => (200, {}));
    await getHttp('/x', {'page': 1, 'search': null});
    expect(server.requests.single.uri.query, 'page=1');
  });

  test('cancelAll stops running requests only', () async {
    FakeApi((_) async {
      await Future.delayed(const Duration(milliseconds: 50));
      return (200, {'a': 1});
    });
    final Future<Object?> running =
        get().then<Object?>((_) => null, onError: (error) => error);
    await Future.delayed(const Duration(milliseconds: 5));
    DioSingleton.instance.cancelAll();
    expect(Failure.from((await running)!).type, FailureType.cancelled);
    expect(await get(), {'a': 1});
  });
}
