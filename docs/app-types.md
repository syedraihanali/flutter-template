# App types

Which parts to take for which app. Start with `create_project`, then add your own features with `make_feature`.

## A small tool: calculator, converter, timer

```sh
dart run tool/create_project.dart ... --minimal
dart run tool/make_feature.dart calculator --kind empty
```

No server, no login. Settings in `KeyValueStore`, a history in a table.

## Reminders and habits

```sh
... --without auth,showcase
```

Already there: tasks with reminders that repeat, streaks, levels, a daily goal. Copy `TaskReminders` for your own reminders. For a medicine or an alarm read "Exactly on time" in [Notifications](notifications.md).

## To-do, notes, business data

The tasks feature is the pattern for everything the user creates. `make_feature` writes the same for customers, invoices, visits or stock. Add `background_sync` when several people work on the same data.

Roles: keep them in the profile the server sends, hide pages with `redirect`, and check every request on the server.

Lists with thousands of rows: `ListView.builder`, `@TableIndex`, and `limit` in the query. SQLite is fast enough for a million rows.

## Shop

```sh
... --with shop,stripe_payments,firebase
```

The cart is on the device, an order has an idempotency key, prices are `Money` in whole cents. In `CartActions.order` call `cardPaymentsProvider` with the id of the order. The server calculates the total, and only the webhook of Stripe says that an order is paid.

## Delivery and rides

```sh
... --with live_tracking,firebase,chat
```

Two apps or two roles: the customer opens `Routes.tracking(orderId)`, the driver calls `positionSharingProvider`. The state of an order comes by push message and live. The module sends the position while the driver has the app open. Sending it in the background needs a foreground service on Android and an extra permission on both phones, and both stores check that by hand.

## Social

```sh
... --with feed,chat,calls,firebase,share
```

Report and block are included, because the stores want them. You need people who look at reports within 24 hours, and an age limit in the store page. Pictures go to a file storage such as S3, the server only keeps the address.

## Voice and video

```sh
... --with calls,firebase
```

See [Modules](modules.md) for TURN servers and ringing while the app is closed.

## Learning and games

Gamification is there: change `GameRules`. Put lessons as JSON into `assets/` or load them with `CachedNotifier`, so they work on the way. Save every answer in a table.

## Music and video

Not a module, because the good packages do everything: `just_audio` with `audio_service` for sound in the background, `media_kit` or `video_player` for video. Put the player into a provider without `autoDispose`, and the small player bar into `wrapApp`. Downloads: `ApiClient.download` and a table with the paths.

## Many brands, one app

One `BrandTheme` for each brand in `lib/app/brand.dart`, chosen by a value of `config/*.json`. When name, icon and store page differ too, use Flutter flavors, one for each brand.

## Which server

The app does not care. What it needs is in [Sync](sync.md) and [Network](network.md).

- **Node, Laravel, Django, Go, .NET:** as described there.
- **Supabase, PocketBase:** good for a start. Write a `SyncHandler` with their package, `RestSyncHandler` shows how. Realtime of Supabase replaces `liveProvider`.
- **Firebase Firestore:** has its own offline storage. Then use its package directly in `data/` and leave out table, outbox and sync for these features.
