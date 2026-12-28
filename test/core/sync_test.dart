import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/auth/auth_tokens.dart';
import 'package:template_flutter/core/auth/session.dart';
import 'package:template_flutter/core/errors/failure.dart';
import 'package:template_flutter/core/feature/app_feature.dart';
import 'package:template_flutter/core/network/api_client.dart';
import 'package:template_flutter/core/network/json.dart';
import 'package:template_flutter/core/sync/outbox.dart';
import 'package:template_flutter/core/sync/sync_controller.dart';
import 'package:template_flutter/core/sync/sync_handler.dart';

import '../helpers/fake_server.dart';
import '../helpers/test_app.dart';

/// Keeps its records in a map instead of a table.
final class NotesHandler extends RestSyncHandler {
  NotesHandler(super.api, super.outbox, this.records);

  final Map<String, String> records;

  @override
  String get collection => 'notes';

  @override
  String get path => '/notes';

  @override
  Future<void> store(List<Json> records) async {
    for (final record in records) {
      this.records[record.requireString('id')] = record.getString('title');
    }
  }

  @override
  Future<void> removeAll(List<String> ids) async => ids.forEach(records.remove);
}

final class NotesFeature extends AppFeature {
  NotesFeature(this.records);

  final Map<String, String> records;

  @override
  String get name => 'notes';

  @override
  List<SyncHandler> syncHandlers(Ref ref) => [
    NotesHandler(
      ref.read(apiClientProvider),
      ref.read(outboxProvider),
      records,
    ),
  ];
}

void main() {
  late FakeServer server;
  late Map<String, String> records;
  late TestApp app;

  Answer empty() => (200, {'data': <Object>[], 'server_time': 'T1'});

  setUp(() async {
    server = FakeServer((_) => empty());
    records = {};
    app = TestApp(server: server, features: [NotesFeature(records)]);
    await app.container
        .read(sessionProvider.notifier)
        .signIn(const AuthTokens(accessToken: 'a', userId: '1'));
  });

  Future<bool> sync() => app.container.read(syncProvider.notifier).sync();
  SyncStatus status() => app.container.read(syncProvider);
  Future<void> change(String id, OutboxAction action, [Json body = const {}]) =>
      app.read(outboxProvider).add('notes', id, action, body);

  test('sends changes first, then downloads', () async {
    await change('1', OutboxAction.create, {'title': 'a'});
    await change('2', OutboxAction.update, {'title': 'b'});
    await change('3 4', OutboxAction.delete);
    expect(await sync(), isTrue);
    expect(server.log, [
      'POST /notes',
      'PATCH /notes/2',
      'DELETE /notes/3%204',
      'GET /notes',
    ]);
    expect(server.requests.first.data, {'id': '1', 'title': 'a'});
    expect(server.requests.first.headers['Idempotency-Key'], isNotEmpty);
    await pumpEventQueue();
    expect(status().hasUnsentChanges, isFalse);
    expect(status().lastSyncedAt, isNotNull);
  });

  test('downloads all pages and continues from there next time', () async {
    server.answer = (request) {
      final page = request.queryParameters['page'];
      return (
        200,
        {
          'data': [
            {'id': 'p$page', 'title': 'Page $page'},
          ],
          'server_time': 'T$page',
          'has_more': page != 3,
        },
      );
    };
    expect(await sync(), isTrue);
    expect(records.keys, ['p1', 'p2', 'p3']);

    server
      ..requests.clear()
      ..answer = (_) => empty();
    await sync();
    // The time of the first page, or changes in between would be missed.
    expect(server.requests.single.queryParameters, {
      'updated_since': 'T1',
      'page': 1,
    });
    await app.container.read(syncProvider.notifier).syncFromStart();
    expect(server.requests.last.queryParameters, {'page': 1});
  });

  test('a record with an unsent change is not overwritten', () async {
    records['1'] = 'mine';
    server
      ..headers = {'retry-after': '0'}
      ..answer = (request) => switch (request.method) {
        'PATCH' => (422, {'message': 'Too long'}),
        _ => (
          200,
          {
            'data': [
              {'id': '1', 'title': 'theirs'},
              {'id': '2', 'title': 'new'},
            ],
            'server_time': 'T1',
          },
        ),
      };
    await change('1', OutboxAction.update, {'title': 'mine'});
    expect(await sync(), isTrue);
    expect(records, {'1': 'mine', '2': 'new'});
    await pumpEventQueue();
    expect(status().refused, 1);
    expect(status().waiting, 0);
  });

  test('records deleted on the server disappear', () async {
    records.addAll({'1': 'a', '2': 'b'});
    server.answer = (_) => (
      200,
      {
        'data': [
          {'id': '1', 'deleted_at': '2026-01-01T00:00:00Z'},
        ],
        'server_time': 'T1',
      },
    );
    await sync();
    expect(records, {'2': 'b'});
  });

  test('without a connection changes wait, and nothing is lost', () async {
    server.isOffline = true;
    await change('1', OutboxAction.create, {'title': 'a'});
    expect(await sync(), isFalse);
    await pumpEventQueue();
    expect(status().failure?.type, FailureType.noInternet);
    expect(status().waiting, 1);
    expect(server.log, isEmpty);

    server.isOffline = false;
    expect(await sync(), isTrue);
    expect(server.log, ['POST /notes', 'GET /notes']);
    expect(status().failure, isNull);
  });

  test('an answer that got lost does not create a second record', () async {
    var isFirst = true;
    server
      ..headers = {'retry-after': '0'}
      ..answer = (request) {
        if (request.method != 'POST') return empty();
        if (!isFirst) return (409, {'message': 'exists'});
        isFirst = false;
        throw TimeoutException('lost');
      };
    await change('1', OutboxAction.create, {'title': 'a'});
    expect(await sync(), isFalse);
    expect(await sync(), isTrue);
    final keys = {
      for (final request in server.requests)
        if (request.method == 'POST') request.headers['Idempotency-Key'],
    };
    expect(keys, hasLength(1));
    await pumpEventQueue();
    expect(status().refused, 0);
  });

  test('deleting something that is already gone is fine', () async {
    server.answer = (request) =>
        request.method == 'DELETE' ? (404, {}) : empty();
    await change('1', OutboxAction.delete);
    expect(await sync(), isTrue);
    await pumpEventQueue();
    expect(status().hasUnsentChanges, isFalse);
  });

  test('waits for a login', () async {
    await app.container.read(sessionProvider.notifier).expire();
    await change('1', OutboxAction.create, {'title': 'a'});
    expect(await sync(), isFalse);
    expect(server.log, isEmpty);
  });

  test('nothing of the old user arrives after a logout', () async {
    final answer = Completer<Answer>();
    server.answer = (_) => answer.future;
    final running = sync();
    await pumpEventQueue();
    await app.container.read(sessionProvider.notifier).logout();
    answer.complete((
      200,
      {
        'data': [
          {'id': '1', 'title': 'secret'},
        ],
      },
    ));
    expect(await running, isFalse);
    expect(records, isEmpty);
  });

  test(
    'starts by itself after a change and when the connection is back',
    () async {
      app.container.listen(syncProvider, (_, _) {});
      await sync();
      server.requests.clear();
      await change('1', OutboxAction.create, {'title': 'a'});
      await eventually(() => server.log.contains('POST /notes'));

      server.requests.clear();
      app.connection.add(false);
      await pumpEventQueue();
      expect(await sync(), isFalse);
      app.connection.add(true);
      await eventually(() => server.log.contains('GET /notes'));
    },
  );

  test('is switched off without a server', () async {
    final app = TestApp(features: [NotesFeature(records)]);
    expect(app.container.read(syncProvider).isEnabled, isFalse);
    expect(await app.container.read(syncProvider.notifier).sync(), isFalse);
  });
}
