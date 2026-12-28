import 'package:flutter/foundation.dart';

import '../errors/failure.dart';
import '../network/api_client.dart';
import '../network/json.dart';
import 'outbox.dart';

/// What a download brought.
@immutable
final class PullResult {
  const PullResult({this.cursor, this.hasMore = false});

  /// Where the next download continues. Null keeps the old one.
  final String? cursor;

  /// Whether there is another page to download now.
  final bool hasMore;
}

/// Connects one collection of the local database with the server.
///
/// A feature returns its handlers in `AppFeature.syncHandlers`. For a normal
/// REST API extend [RestSyncHandler] instead of writing this by hand.
abstract interface class SyncHandler {
  /// The name used in `Outbox.add`.
  String get collection;

  /// Sends one change. Throws a [Failure] when it did not work.
  Future<void> push(OutboxEntry entry);

  /// Downloads what changed since [cursor], which is null the first time.
  Future<PullResult> pull(String? cursor);
}

/// Syncs a collection with a REST API:
///
/// | Change | Request |
/// |---|---|
/// | create | `POST /tasks` with all fields and the id |
/// | update | `PATCH /tasks/{id}` with the changed fields |
/// | delete | `DELETE /tasks/{id}` |
/// | download | `GET /tasks?updated_since=<cursor>&page=2` |
///
/// The answer to a download is expected as
/// `{"data": [...], "server_time": "...", "has_more": false}`, and a record that
/// was deleted on the server has a `deleted_at`. Override [push], [pull] or the
/// small methods when your server is different.
abstract class RestSyncHandler implements SyncHandler {
  RestSyncHandler(this.api, this.outbox);

  final ApiClient api;
  final Outbox outbox;

  /// The address of the collection, such as `/tasks`.
  String get path;

  /// Stores records from the server in the local table. Records with changes
  /// that wait in the outbox are not in [records], so nothing the user typed is
  /// overwritten.
  Future<void> store(List<Json> records);

  /// Deletes records from the local table that are gone on the server.
  Future<void> removeAll(List<String> ids);

  @override
  Future<void> push(OutboxEntry entry) async {
    final record = '$path/${Uri.encodeComponent(entry.recordId)}';
    try {
      await switch (entry.action) {
        OutboxAction.create => api.post(
          path,
          data: {'id': entry.recordId, ...entry.body},
          idempotencyKey: entry.id,
        ),
        OutboxAction.update => api.patch(
          record,
          data: entry.body,
          idempotencyKey: entry.id,
        ),
        OutboxAction.delete => api.delete(record, idempotencyKey: entry.id),
      };
    } on Failure catch (failure) {
      final isAlreadyDone = switch (entry.action) {
        // An earlier try worked, but the answer got lost.
        OutboxAction.create =>
          failure.type == FailureType.conflict && entry.attempts > 0,
        OutboxAction.delete => failure.type == FailureType.notFound,
        OutboxAction.update => false,
      };
      if (!isAlreadyDone) rethrow;
    }
  }

  @override
  Future<PullResult> pull(String? cursor) async {
    // While there are more pages, the cursor is "<since>|<page>|<server time>".
    // The time of the first page counts, or changes made while downloading
    // would be missed.
    final parts = (cursor ?? '').split('|');
    final since = parts.first;
    final page = parts.length > 1 ? int.parse(parts[1]) : 1;
    final json = await api.get(
      path,
      query: {'updated_since': since.isEmpty ? null : since, 'page': page},
    );
    final serverTime = parts.length > 2
        ? parts[2]
        : json.getString('server_time', or: since);

    final records = json.getList('data', (record) => record);
    final waiting = await outbox.waitingIds(collection);
    bool isGone(Json record) => record.has('deleted_at');
    await store([
      for (final record in records)
        if (!isGone(record) && !waiting.contains(record.getString('id')))
          record,
    ]);
    await removeAll([
      for (final record in records)
        if (isGone(record)) record.getString('id'),
    ]);

    final hasMore = json.getBool('has_more') && records.isNotEmpty;
    return PullResult(
      cursor: hasMore ? '$since|${page + 1}|$serverTime' : serverTime,
      hasMore: hasMore,
    );
  }
}
