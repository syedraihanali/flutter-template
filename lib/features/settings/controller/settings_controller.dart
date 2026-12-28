import '../../../core/core.dart';
import '../../../core/data.dart' show OutboxEntry, outboxProvider;

/// Whether the phone shows the notifications of this app. It is asked again when
/// the user comes back from the settings of the phone.
final notificationsAllowedProvider = FutureProvider.autoDispose<bool>((ref) {
  ref.watch(appLifecycleProvider);
  return ref.watch(notificationsProvider).isAllowed();
});

/// Changes the server did not accept.
final refusedChangesProvider = StreamProvider.autoDispose<List<OutboxEntry>>(
  (ref) => ref.watch(outboxProvider).watchRefused(),
);

final refusedActionsProvider = Provider<RefusedActions>(RefusedActions.new);

final class RefusedActions {
  const RefusedActions(this._ref);

  final Ref _ref;

  Future<void> tryAgain(OutboxEntry entry) async {
    await _ref.read(outboxProvider).tryAgain(entry);
    await _ref.read(syncProvider.notifier).sync();
  }

  /// Forgets the change and downloads what the server has.
  Future<void> giveUp(OutboxEntry entry) async {
    await _ref.read(outboxProvider).giveUp(entry.collection, entry.recordId);
    await _ref.read(syncProvider.notifier).syncFromStart();
  }
}
