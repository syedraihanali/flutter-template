import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import '../app_setup.dart';
import '../network/json.dart';
import '../utils/id.dart';

/// The database of the app. Its tables are listed in `lib/app/database.dart`.
///
/// Repositories get it from here, so they do not depend on that file.
final databaseProvider = Provider<GeneratedDatabase>((ref) {
  final database = ref.watch(appSetupProvider).openDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Opens the database file in the private folder of the app. It runs in its own
/// isolate, so a big query never makes an animation stutter.
QueryExecutor openDatabaseFile(String name) => driftDatabase(
  name: name,
  native: const DriftNativeOptions(
    databaseDirectory: getApplicationSupportDirectory,
    // A background job, such as a push message, may open it at the same time.
    shareAcrossIsolates: true,
    setup: _setUp,
  ),
);

void _setUp(CommonDatabase database) {
  database
    // Reading and writing at the same time.
    ..execute('PRAGMA journal_mode = WAL')
    // Wait for another writer instead of failing at once.
    ..execute('PRAGMA busy_timeout = 5000');
}

extension AllTables on GeneratedDatabase {
  /// Empties every table. Runs at logout, so new tables are covered too.
  Future<void> deleteAllRows() => transaction(() async {
    // Rows may point to each other. Check that only at the end.
    await customStatement('PRAGMA defer_foreign_keys = ON');
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}

/// The columns every table of the user's own data should have.
///
/// ```dart
/// class Notes extends Table with RecordColumns {
///   TextColumn get title => text()();
/// }
/// ```
///
/// The id is created on the device, so a record works without internet and
/// keeps its id when the server stores it.
mixin RecordColumns on Table {
  TextColumn get id => text().clientDefault(Id.create)();
  DateTimeColumn get createdAt => dateTime().clientDefault(utcNow)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(utcNow)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The time to store. The database keeps UTC, screens show local time. So
/// nothing breaks when the user travels or the clock changes in summer.
DateTime utcNow() => clock.now().toUtc();

/// Stores a JSON object in a text column:
/// `text().map(const JsonColumn())()`.
class JsonColumn extends TypeConverter<Json, String>
    with JsonTypeConverter2<Json, String, Object?> {
  const JsonColumn();

  @override
  Json fromSql(String fromDb) => fromJson(jsonDecode(fromDb));

  @override
  String toSql(Json value) => jsonEncode(value);

  @override
  Json fromJson(Object? json) => Json.from(json! as Map);

  @override
  Object? toJson(Json value) => value;
}

/// Stores a list of texts, such as tags, in a text column:
/// `text().map(const StringListColumn())()`.
class StringListColumn extends TypeConverter<List<String>, String>
    with JsonTypeConverter2<List<String>, String, Object?> {
  const StringListColumn();

  @override
  List<String> fromSql(String fromDb) => fromJson(jsonDecode(fromDb));

  @override
  String toSql(List<String> value) => jsonEncode(value);

  @override
  List<String> fromJson(Object? json) =>
      (json! as List).cast<String>().toList();

  @override
  Object? toJson(List<String> value) => value;
}
