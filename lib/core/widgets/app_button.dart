import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/context_extensions.dart';
import '../ui/gap.dart';
import '../ui/messenger.dart';
import '../ui/scale.dart';

enum AppButtonStyle {
  /// The main action of a page. Use only one.
  filled,

  /// Important, but not the main action.
  soft,

  /// Another choice next to the main action.
  outlined,

  /// The least important, such as "Skip".
  text,
}

/// The button of the app.
///
/// When [onPressed] returns a Future, the button shows its progress and cannot
/// be tapped again until it is done. When it fails, the user sees the reason. So
/// a page needs no loading flag and no try/catch:
///
/// ```dart
/// AppButton(
///   label: context.l10n.save,
///   onPressed: () async {
///     await ref.read(notesRepositoryProvider).save(note);
///     if (context.mounted) context.pop(); // only when it was saved
///   },
/// )
/// ```
class AppButton extends ConsumerStatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.filled,
    this.icon,
    this.isDangerous = false,
    this.isLoading = false,
    this.isWide = true,
    super.key,
  });

  final String label;

  /// Null switches the button off.
  final FutureOr<void> Function()? onPressed;
  final AppButtonStyle style;

  /// Shown before the label.
  final IconData? icon;

  /// Red, for something that cannot be undone.
  final bool isDangerous;

  /// Shows the progress of something that was not started by this button.
  final bool isLoading;

  /// As wide as possible, or only as wide as the label.
  final bool isWide;

  @override
  ConsumerState<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends ConsumerState<AppButton> {
  bool _isRunning = false;

  Future<void> _press() async {
    final messenger = ref.read(messengerProvider);
    setState(() => _isRunning = true);
    await messenger.attempt(widget.onPressed!);
    if (mounted) setState(() => _isRunning = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = widget.isDangerous ? colors.danger : colors.primary;
    final isBusy = _isRunning || widget.isLoading;
    final onPressed = widget.onPressed == null || isBusy ? null : _press;

    final (foreground, background) = switch (widget.style) {
      AppButtonStyle.filled => (
        widget.isDangerous
            ? Theme.of(context).colorScheme.onError
            : colors.onPrimary,
        color,
      ),
      AppButtonStyle.soft => (color, colors.soft(color)),
      AppButtonStyle.outlined => (
        widget.isDangerous ? colors.danger : colors.text,
        null,
      ),
      AppButtonStyle.text => (color, null),
    };

    final content = _Content(
      label: widget.label,
      icon: widget.icon,
      isBusy: isBusy,
      color: foreground,
    );
    // While it runs it keeps its color, only a switched off button is gray.
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(widget.isWide ? double.infinity : 64, 50.h),
      ),
      foregroundColor: isBusy ? WidgetStatePropertyAll(foreground) : null,
      backgroundColor: isBusy ? WidgetStatePropertyAll(background) : null,
    );

    return Semantics(
      liveRegion: isBusy,
      child: switch (widget.style) {
        AppButtonStyle.filled || AppButtonStyle.soft => FilledButton(
          onPressed: onPressed,
          style: style.merge(
            FilledButton.styleFrom(
              backgroundColor: background,
              foregroundColor: foreground,
              disabledBackgroundColor: colors.surfaceMuted,
              disabledForegroundColor: colors.textFaint,
            ),
          ),
          child: content,
        ),
        AppButtonStyle.outlined => OutlinedButton(
          onPressed: onPressed,
          style: style.merge(
            OutlinedButton.styleFrom(foregroundColor: foreground),
          ),
          child: content,
        ),
        AppButtonStyle.text => TextButton(
          onPressed: onPressed,
          style: style.merge(TextButton.styleFrom(foregroundColor: foreground)),
          child: content,
        ),
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.label,
    required this.icon,
    required this.isBusy,
    required this.color,
  });

  final String label;
  final IconData? icon;
  final bool isBusy;
  final Color color;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      // Stays in place while loading, so the button keeps its size.
      Visibility.maintain(
        visible: !isBusy,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20.sp), const Gap(8)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
      if (isBusy)
        SizedBox.square(
          dimension: 20.r,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: color,
            semanticsLabel: label,
          ),
        ),
    ],
  );
}

/// "Don't have an account? **Sign up**"
class LinkText extends StatelessWidget {
  const LinkText({
    required this.text,
    required this.link,
    required this.onTap,
    super.key,
  });

  final String text;
  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    child: Text.rich(
      TextSpan(
        text: '$text ',
        style: TextStyle(
          color: context.colors.textMuted,
          fontWeight: FontWeight.w400,
        ),
        children: [
          TextSpan(
            text: link,
            style: TextStyle(
              color: context.colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    ),
  );
}
