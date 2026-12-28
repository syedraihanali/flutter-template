# Database

Everything the user can change lives in a database on the device, [Drift](https://drift.simonbinder.eu) on top of SQLite. Pages only read from there. So the app is fast, and it works the same with and without internet.

## Where does data belong

| Data | Place |
|---|---|
| the user creates or changes it | a table, see below |
| the server has it and the app only shows it | `CachedNotifier` or `PagedNotifier`. The last answer is kept by itself |
| a setting, a small choice | `KeyValueStore` with a `Pref` |
| a token, a password | `SecretStore`. Encrypted by the phone |
| a file | the folder of the app, its path in a table |

## A new table

`dart run tool/make_feature.dart` does all of this. By hand:

**1.** The table in `data/notes_table.dart`:

```dart
@DataClassName('Note')
class Notes extends Table with RecordColumns {
  TextColumn get title => text()();
  DateTimeColumn get readAt => dateTime().nullable()();
}
```

`RecordColumns` adds `id`, `createdAt` and `updatedAt`. The id is made on the device, so a record can be created offline and keeps its id on the server.

**2.** Add `Notes` to [lib/app/database.dart](../lib/app/database.dart).

**3.** The repository in `data/notes_repository.dart`, see `TasksRepository` for a complete one:

```dart
@DriftAccessor(tables: [Notes])
class NotesRepository extends DatabaseAccessor<GeneratedDatabase>
    with $NotesRepositoryMixin {
  NotesRepository(super.attachedDatabase, this._outbox);

  final Outbox _outbox;

  Stream<List<Note>> watchAll() => select(notes).watch();
}
```

**4.** `dart run tool/generate.dart`

Good to know:

- Times are stored in UTC. Use `utcNow()` to save and `.toLocal()` to show.
- Save a changed record with `note.toCompanion(false)`. A plain `note` leaves out empty values, so a cleared field would keep its old value.
- Columns must not be called `text`, `integer`, `boolean` or like another function of a table.
- Add `@TableIndex` for columns you search or sort by in a big table.

## Changing a table after a release

Users have data in the old table, so the app has to change it at the next start. Drift writes and tests the steps:

**1. Once, before the first release:** save how the database looks now. The settings for it are in `build.yaml` already:

```sh
dart run drift_dev make-migrations
```

It writes the shape of version 1 into `lib/app/schemas/`. Commit it.

**2. For every change:** change the table, add 1 to `schemaVersion` in `lib/app/database.dart`, and run

```sh
dart run tool/generate.dart
dart run drift_dev make-migrations
```

**3.** Describe the change in `migration` in `lib/app/database.dart`. `stepByStep` comes from the file Drift wrote, so add `import 'database.steps.dart';`:

```dart
MigrationStrategy get migration => MigrationStrategy(
  onUpgrade: stepByStep(
    from1To2: (m, schema) async {
      await m.addColumn(schema.notes, schema.notes.color);
    },
  ),
  beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
);
```

**4.** `make-migrations` also wrote tests into `test/app/`. Run them.

A new column needs `nullable()` or `withDefault(...)`, because the old rows have no value for it.

While nobody uses the app yet you can skip all this: delete the app from the phone and start again.

## Settings

```dart
static const Pref<bool> _isCompact = Pref('is_compact', false);

final store = ref.read(keyValueStoreProvider);
final isCompact = store.read(_isCompact); // at once, no await
await store.write(_isCompact, true);
```

A setting that a page shows belongs into a small `Notifier`, see `OnboardingController`.

## Logout

A logout deletes all tables, the saved answers and the login. When the login only expired, the data stays and is shown again after the same user logs in. If another user logs in, it is deleted first. Remove what is not in the database, such as files, in `AppFeature.onLogout`.
