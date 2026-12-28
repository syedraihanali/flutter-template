import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/errors/failure.dart';
import 'package:template_flutter/core/sync/outbox.dart';

import '../helpers/fake_server.dart';
import '../helpers/test_app.dart';

void main() {
  late Outbox outbox;

  setUp(() => outbox = TestApp(server: FakeServer()).read(outboxProvider));

  Future<OutboxEntry?> next() => outbox.next({'notes'});

  test('stores nothing without a server', () async {
    final outbox = TestApp().read(outboxProvider);
    await outbox.add('notes', '1', OutboxAction.create, {'title': 'a'});
    expect(await outbox.next({'notes'}), isNull);
  });

  test('unsent changes of a record become one', () async {
    await outbox.add('notes', '1', OutboxAction.create, {'title': 'a'});
    await outbox.add('notes', '1', OutboxAction.update, {'title': 'b'});
    await outbox.add('notes', '1', OutboxAction.update, {'done': true});
    final entry = (await next())!;
    expect(entry.action, OutboxAction.create);
    expect(entry.body, {'title': 'b', 'done': true});
    await outbox.remove(entry);
    expect(await next(), isNull);
  });

  test('a record that was created and deleted is never sent', () async {
    await outbox.add('notes', '1', OutboxAction.create, {'title': 'a'});
    await outbox.add('notes', '1', OutboxAction.delete);
    expect(await next(), isNull);
  });

  test('an update before a delete is not sent', () async {
    await outbox.add('notes', '1', OutboxAction.update, {'title': 'a'});
    await outbox.add('notes', '1', OutboxAction.delete);
    final entry = (await next())!;
    expect(entry.action, OutboxAction.delete);
    expect(entry.body, isEmpty);
  });

  test('a change that may have arrived is not changed any more', () async {
    await outbox.add('notes', '1', OutboxAction.create, {'title': 'a'});
    final first = (await next())!;
    await outbox.markTried(first);
    await outbox.add('notes', '1', OutboxAction.update, {'title': 'b'});
    await outbox.add('notes', '1', OutboxAction.update, {'done': true});

    final again = (await next())!;
    expect(again.id, first.id, reason: 'the same idempotency key');
    expect(again.body, {'title': 'a'});
    await outbox.remove(again);
    final second = (await next())!;
    expect(second.action, OutboxAction.update);
    expect(second.body, {'title': 'b', 'done': true});
  });

  test('sends in the order of the changes', () async {
    for (final id in ['1', '2', '3']) {
      await outbox.add('notes', id, OutboxAction.create, {'title': id});
    }
    await outbox.add('other', '9', OutboxAction.create);
    final order = <String>[];
    for (var entry = await next(); entry != null; entry = await next()) {
      order.add(entry.recordId);
      await outbox.remove(entry);
    }
    expect(order, ['1', '2', '3']);
  });

  test('a refused change blocks only its own record', () async {
    await outbox.add('notes', '1', OutboxAction.update, {'title': ''});
    final refused = (await next())!;
    await outbox.markTried(refused);
    await outbox.refuse(
      refused,
      const Failure(FailureType.validation, serverMessage: 'Title is empty'),
    );
    await outbox.add('notes', '2', OutboxAction.update, {'title': 'b'});
    expect((await next())!.recordId, '2');
    expect((await outbox.watchRefused().first).single.error, 'Title is empty');
    expect(await outbox.watchCounts().first, (waiting: 1, refused: 1));

    // The user corrects it: the change is sent again.
    await outbox.add('notes', '1', OutboxAction.update, {'title': 'ok'});
    final corrected = (await next())!;
    expect(corrected.recordId, '1');
    expect(corrected.body, {'title': 'ok'});
    expect(corrected.isRefused, isFalse);
    expect(corrected.id, isNot(refused.id));
  });

  test('knows which records wait', () async {
    await outbox.add('notes', '1', OutboxAction.update, {'title': 'a'});
    await outbox.add('notes', '2', OutboxAction.delete);
    expect(await outbox.waitingIds('notes'), {'1', '2'});
    await outbox.giveUp('notes', '1');
    expect(await outbox.watchWaitingIds('notes').first, {'2'});
  });
}
