import 'package:drift/drift.dart';

import 'database.dart';

/// What happened to a record on this device.
enum OutboxAction { create, update, delete }

/// Changes that still have to be sent to the server, see `Outbox`.
@DataClassName('OutboxEntry')
@TableIndex(name: 'outbox_record', columns: {#collection, #recordId})
class OutboxEntries extends Table {
  /// The order in which the changes were made.
  IntColumn get position => integer().autoIncrement()();

  /// Sent as `Idempotency-Key`. A server that supports it does not execute a
  /// repeated request twice.
  TextColumn get id => text().unique()();

  /// Which data it is, such as `tasks`.
  TextColumn get collection => text()();
  TextColumn get recordId => text()();
  TextColumn get action => textEnum<OutboxAction>()();
  TextColumn get body => text().map(const JsonColumn())();

  /// How often sending was tried. 0 means the server cannot know about it.
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Why the last try failed.
  TextColumn get error => text().nullable()();

  /// The server refused the change, so trying again does not help.
  BoolColumn get isRefused => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().clientDefault(utcNow)();
}

/// How far each collection has been downloaded.
@DataClassName('SyncCursor')
class SyncCursors extends Table {
  TextColumn get collection => text()();

  /// Whatever the server gives to continue from here. Often a time.
  TextColumn get cursor => text().nullable()();
  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {collection};
}

/// The last answers of the server, see `ResponseCache`.
@DataClassName('CachedResponse')
class CachedResponses extends Table {
  TextColumn get key => text()();
  TextColumn get body => text().map(const JsonColumn())();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
