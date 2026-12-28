import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/core_tables.dart';
import '../database/core_tables.drift.dart';
import '../database/database.dart';
import '../errors/failure.dart';
import 'json.dart';
import 'response_cache.drift.dart';

/// Keeps the last answers of the server, so a screen has something to show
/// without internet.
///
/// Use it through `CachedNotifier`. It is for data that is only shown. Data the
/// user can change needs its own table, see docs/database.md.
@DriftAccessor(tables: [CachedResponses])
class ResponseCache extends DatabaseAccessor<GeneratedDatabase>
    with $ResponseCacheMixin {
  ResponseCache(super.attachedDatabase);

  /// Answers nobody asked for in this time are deleted.
  static const Duration maxAge = Duration(days: 30);

  Future<CachedResponse?> read(String key) => (select(
    cachedResponses,
  )..where((row) => row.key.equals(key))).getSingleOrNull();

  Future<void> write(String key, Json body) => into(cachedResponses)
      .insertOnConflictUpdate(
        CachedResponsesCompanion.insert(
          key: key,
          body: body,
          savedAt: utcNow(),
        ),
      );

  /// Runs [download] and keeps its answer. When the server cannot be reached,
  /// the last answer is used instead.
  Future<Json> loadOrSaved(String key, Future<Json> Function() download) async {
    try {
      final json = await download();
      await write(key, json);
      return json;
    } on Failure catch (failure) {
      if (!failure.canRetry) rethrow;
      final saved = await read(key);
      if (saved == null) rethrow;
      return saved.body;
    }
  }

  /// Forgets every answer whose key starts with [prefix].
  Future<void> forget(String prefix) => (delete(
    cachedResponses,
  )..where((row) => row.key.substr(1, prefix.length).equals(prefix))).go();

  Future<void> forgetAll() => delete(cachedResponses).go();

  /// Runs at startup.
  Future<void> forgetOld() =>
      (delete(cachedResponses)..where(
            (row) => row.savedAt.isSmallerThanValue(utcNow().subtract(maxAge)),
          ))
          .go();
}

final responseCacheProvider = Provider<ResponseCache>(
  (ref) => ResponseCache(ref.watch(databaseProvider)),
);
