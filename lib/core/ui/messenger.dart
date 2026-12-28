import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../errors/error_reporting.dart';
import '../errors/failure.dart';
import '../l10n/failure_text.dart';
import '../logging/log.dart';
import '../routing/app_router.dart';
import 'context_extensions.dart';
import 'toast.dart';

/// Talks to the user from anywhere, also from a controller that has no context:
///
/// ```dart
/// final messenger = ref.read(messengerProvider);
/// messenger.success('Saved');
/// messenger.error(failure);
/// if (await messenger.confirm(title: 'Delete it?')) ...
/// ```
final messengerProvider = Provider<Messenger>((ref) {
  final messenger = Messenger(ref.watch(rootNavigatorKeyProvider));
  ref.onDispose(messenger.close);
  return messenger;
});

class Messenger {
  Messenger(this._navigator);

  final GlobalKey<NavigatorState> _navigator;
  OverlayEntry? _toast;

  void success(String text) => _show(text, ToastKind.success);
  void info(String text) => _show(text, ToastKind.info);
  void warning(String text) => _show(text, ToastKind.warning);

  /// Shows any error in words the user understands. A cancelled request is not
  /// shown, because the user cancelled it.
  void error(Object error) {
    final failure = Failure.from(error);
    final context = _navigator.currentContext;
    if (failure.type == FailureType.cancelled || context == null) return;
    _show(failure.text(context.l10n), ToastKind.error);
  }

  /// Runs [job] for the user. Shows [success] when it worked and the reason
  /// when it did not. Returns whether it worked.
  ///
  /// `AppButton` does this by itself. Use it for everything else that can be
  /// tapped: a switch, a list tile, a swipe.
  Future<bool> attempt(FutureOr<void> Function() job, {String? success}) async {
    try {
      await job();
      if (success != null) this.success(success);
      return true;
    } catch (failure, stackTrace) {
      ErrorReporting.report(failure, stackTrace, reason: 'An action failed');
      error(failure);
      return false;
    }
  }

  /// Something was removed. The user can bring it back for a few seconds.
  void undo(String text, void Function() onUndo) => _show(
    text,
    ToastKind.info,
    actionLabel: _navigator.currentContext?.l10n.undo,
    onAction: onUndo,
  );

  /// A message with a button.
  void action(
    String text, {
    required String label,
    required void Function() onTap,
  }) => _show(text, ToastKind.info, actionLabel: label, onAction: onTap);

  /// Closes the message that is visible now.
  void close() {
    final toast = _toast;
    _toast = null;
    if (toast == null) return;
    toast
      ..remove()
      ..dispose();
  }

  /// Asks a question. False when the user says no or closes the dialog.
  Future<bool> confirm({
    required String title,
    String? text,
    String? confirmLabel,
    bool isDangerous = false,
  }) async {
    final context = _navigator.currentContext;
    if (context == null) return false;
    return showConfirm(
      context,
      title: title,
      text: text,
      confirmLabel: confirmLabel,
      isDangerous: isDangerous,
    );
  }

  /// Blocks the screen while [future] runs, so nothing can be tapped twice.
  /// Prefer a button that shows its own progress when that is possible.
  Future<T> whileLoading<T>(Future<T> future) async {
    final navigator = _navigator.currentState;
    if (navigator == null) return future;
    final route = RawDialogRoute<void>(
      pageBuilder: (_, _, _) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black38,
      transitionDuration: Motion.medium,
    );
    unawaited(navigator.push(route));
    try {
      return await future;
    } finally {
      if (route.isActive) navigator.removeRoute(route);
    }
  }

  void _show(
    String text,
    ToastKind kind, {
    String? actionLabel,
    void Function()? onAction,
  }) {
    final overlay = _navigator.currentState?.overlay;
    if (overlay == null) {
      Log.w('Nobody saw this message: $text', tag: 'ui');
      return;
    }
    close();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Toast(
        key: ObjectKey(entry),
        text: text,
        kind: kind,
        actionLabel: actionLabel,
        onAction: onAction,
        onClosed: () {
          if (_toast == entry) close();
        },
      ),
    );
    _toast = entry;
    overlay.insert(entry);
  }
}

/// A question with two answers. False when the user says no or closes it.
Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  String? text,
  String? confirmLabel,
  String? cancelLabel,
  bool isDangerous = false,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: text == null ? null : Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel ?? context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: isDangerous
              ? TextButton.styleFrom(foregroundColor: context.colors.danger)
              : null,
          child: Text(confirmLabel ?? context.l10n.ok),
        ),
      ],
    ),
  );
  return answer ?? false;
}
