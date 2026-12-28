import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_setup.dart';
import '../database/core_tables.dart';
import '../database/core_tables.drift.dart';
import '../database/database.dart';
import '../errors/failure.dart';
import '../network/json.dart';
import '../utils/id.dart';
import 'outbox.drift.dart';

export '../database/core_tables.dart' show OutboxAction;
export '../database/core_tables.drift.dart' show OutboxEntry;

/// Changes the user made that the server does not know yet.
///
/// A repository saves the record and calls [add] in the same transaction. So
/// either both happen or nothing, also when the app is closed in between:
///
/// ```dart
/// Future<void> rename(Note note, String title) => transaction(() async {
///   await (update(notes)..where((n) => n.id.equals(note.id)))
///       .write(NotesCompanion(title: Value(title)));
///   await _outbox.add('notes', note.id, OutboxAction.update, {'title': title});
/// });
/// ```
///
/// `SyncController` sends the changes as soon as it can. Without a server
/// nothing is stored here and the app simply works on the device.
@DriftAccessor(tables: [OutboxEntries])
class Outbox extends DatabaseAccessor<GeneratedDatabase> with $OutboxMixin {
  Outbox(super.attachedDatabase, {required this.isEnabled});

  /// False when this build has no server.
  final bool isEnabled;

  /// Remembers a change. [body] is what the server gets: all fields for a new
  /// record, only the changed ones for an update.
  ///
  /// Changes of the same record that were not sent yet become one. Ten edits
  /// without internet are one request later, and a record that was created and
  /// deleted again is never sent.
  Future<void> add(
    String collection,
    String recordId,
    OutboxAction action, [
    Json body = const {},
  ]) async {
    if (!isEnabled) return;
    await transaction(() async {
      final last = await _last(collection, recordId);
      // The server may already know about a change that was tried once.
      final canMerge = last != null && (last.attempts == 0 || last.isRefused);
      if (!canMerge) {
        await _insert(collection, recordId, action, body);
        return;
      }

      final wasCreated = last.action == OutboxAction.create;
      switch (action) {
        case OutboxAction.create:
          // It was deleted and is back, for example with an undo.
          await _replace(last, OutboxAction.update, body);
        case OutboxAction.update:
          await _replace(last, last.action, {...last.body, ...body});
        case OutboxAction.delete when wasCreated:
          await remove(last);
        case OutboxAction.delete:
          await _replace(last, OutboxAction.delete, body);
      }
    });
  }

  /// The next change to send, the oldest first. A record with a refused change
  /// waits, because its later changes build on it.
  Future<OutboxEntry?> next(Set<String> collections) {
    final refused = alias(outboxEntries, 'refused');
    final query = select(outboxEntries)
      ..where(
        (row) =>
            row.collection.isIn(collections) &
            notExistsQuery(
              select(refused)..where(
                (other) =>
                    other.isRefused &
                    other.collection.equalsExp(row.collection) &
                    other.recordId.equalsExp(row.recordId),
              ),
            ),
      )
      ..orderBy([(row) => OrderingTerm(expression: row.position)])
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Call it before sending. From now on the server may know the change.
  Future<void> markTried(OutboxEntry entry) => _write(
    entry,
    OutboxEntriesCompanion(attempts: Value(entry.attempts + 1)),
  );

  /// Trying again later may help.
  Future<void> saveFailure(OutboxEntry entry, Failure failure) =>
      _write(entry, OutboxEntriesCompanion(error: Value('$failure')));

  /// The server said no. The user has to change something, try again or give
  /// up.
  Future<void> refuse(OutboxEntry entry, Failure failure) => _write(
    entry,
    OutboxEntriesCompanion(
      isRefused: const Value(true),
      error: Value(failure.serverMessage ?? '$failure'),
    ),
  );

  Future<void> remove(OutboxEntry entry) => (delete(
    outboxEntries,
  )..where((row) => row.position.equals(entry.position))).go();

  /// Refused changes, to show them to the user.
  Stream<List<OutboxEntry>> watchRefused() =>
      (select(outboxEntries)..where((row) => row.isRefused)).watch();

  /// Sends a refused change again.
  Future<void> tryAgain(OutboxEntry entry) => _write(
    entry,
    const OutboxEntriesCompanion(isRefused: Value(false), error: Value(null)),
  );

  /// Gives up all changes of a record. The next download brings back what the
  /// server has.
  Future<void> giveUp(String collection, String recordId) =>
      (delete(outboxEntries)..where(
            (row) =>
                row.collection.equals(collection) &
                row.recordId.equals(recordId),
          ))
          .go();

  /// The records of [collection] with changes that are not on the server.
  Stream<Set<String>> watchWaitingIds(String collection) =>
      _waitingIds(collection).watch().map((ids) => ids.toSet());

  Future<Set<String>> waitingIds(String collection) async =>
      (await _waitingIds(collection).get()).toSet();

  /// How many changes wait, and how many of them were refused.
  Stream<({int waiting, int refused})> watchCounts() {
    final all = outboxEntries.position.count();
    final refused = outboxEntries.position.count(
      filter: outboxEntries.isRefused,
    );
    final query = selectOnly(outboxEntries)..addColumns([all, refused]);
    return query.watchSingle().map(
      (row) => (
        waiting: row.read(all)! - row.read(refused)!,
        refused: row.read(refused)!,
      ),
    );
  }

  Selectable<String> _waitingIds(String collection) {
    final query = selectOnly(outboxEntries, distinct: true)
      ..addColumns([outboxEntries.recordId])
      ..where(outboxEntries.collection.equals(collection));
    return query.map((row) => row.read(outboxEntries.recordId)!);
  }

  Future<OutboxEntry?> _last(String collection, String recordId) {
    final query = select(outboxEntries)
      ..where(
        (row) =>
            row.collection.equals(collection) & row.recordId.equals(recordId),
      )
      ..orderBy([
        (row) =>
            OrderingTerm(expression: row.position, mode: OrderingMode.desc),
      ])
      ..limit(1);
    return query.getSingleOrNull();
  }

  Future<void> _insert(
    String collection,
    String recordId,
    OutboxAction action,
    Json body,
  ) => into(outboxEntries).insert(
    OutboxEntriesCompanion.insert(
      id: Id.create(),
      collection: collection,
      recordId: recordId,
      action: action,
      body: body,
    ),
  );

  /// The content is new, so it also gets a new idempotency key.
  Future<void> _replace(OutboxEntry entry, OutboxAction action, Json body) =>
      _write(
        entry,
        OutboxEntriesCompanion(
          id: Value(Id.create()),
          action: Value(action),
          body: Value(body),
          attempts: const Value(0),
          isRefused: const Value(false),
          error: const Value(null),
        ),
      );

  Future<void> _write(OutboxEntry entry, OutboxEntriesCompanion values) =>
      (update(
        outboxEntries,
      )..where((row) => row.position.equals(entry.position))).write(values);
}

final outboxProvider = Provider<Outbox>(
  (ref) => Outbox(
    ref.watch(databaseProvider),
    isEnabled: ref.watch(appSetupProvider).config.hasServer,
  ),
);
