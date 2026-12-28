# Sync

Changes work without internet. They are saved on the device and sent when there is a connection.

## How it works

1. A repository saves the record **and** adds the change to the outbox, in one transaction. Both happen or nothing.
2. `syncProvider` sends the outbox, the oldest first: after a change, when the connection is back, when the user returns to the app, after a login, and again after a problem.
3. Then it downloads what changed on the server.

The pages do not notice any of this. They watch the database.

```dart
Future<void> save(Note note) => transaction(() async {
  await into(notes).insertOnConflictUpdate(note.toCompanion(false));
  await _outbox.add('notes', note.id, OutboxAction.update, {'title': note.title});
});
```

- Ten changes of one record without internet become one request.
- A record that was created and deleted again is never sent.
- Without a server nothing is put into the outbox.

## What the server needs

For every collection, here `/notes`:

| Request | Meaning |
|---|---|
| `POST /notes` | creates a record. The **app** chose the `id`, keep it. A known id is no error, answer as if it was new |
| `PATCH /notes/{id}` | changes the fields that are in the body |
| `DELETE /notes/{id}` | deletes it. An unknown id is no error |
| `GET /notes?updated_since=2026-05-01T10:00:00Z&page=1` | everything that changed since then |

The answer to the download:

```json
{
  "data": [
    {"id": "1", "title": "Milk", "updated_at": "2026-05-01T11:00:00Z"},
    {"id": "2", "deleted_at": "2026-05-01T11:05:00Z"}
  ],
  "server_time": "2026-05-01T12:00:00Z",
  "has_more": false
}
```

- `server_time` is the time when the request arrived. The app sends it back as `updated_since` next time. Use the clock of the server, the ones of phones are wrong.
- Deleted records have to stay in the list with `deleted_at`, or other devices never hear about it.
- Every request that changes something has the header `Idempotency-Key`. The same key means the same change.

Is your server different? Override `push`, `pull` or one of the small methods in your `RestSyncHandler`, or write a `SyncHandler` for something else, such as Firestore or GraphQL.

## Two devices change the same record

The change that waits on this device wins until it was sent. After that the server decides, and the last change wins. Only the changed fields are sent, so two people who change different fields do not disturb each other.

Data where that is not enough, such as stock or a bank balance, must not be synced as a number. Send what happened ("sold 2") and let the server count.

## When the server says no

A refused change (400, 403, 409, 422) stays on the device. The user sees it under **Settings** with the reason, and can try again or give up. Other changes go on.

## Watching it

```dart
final status = ref.watch(syncProvider);     // isSyncing, waiting, refused, lastSyncedAt
await ref.read(syncProvider.notifier).sync(); // pull to refresh
```

`outbox.watchWaitingIds('notes')` gives the records with changes that are not on the server, for a small clock next to them.

The module `background_sync` also syncs while the app is closed.
