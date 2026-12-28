import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/app_text.dart';
import 'context_extensions.dart';
import 'gap.dart';
import 'scale.dart';

enum ToastKind { success, info, warning, error }

/// A short message at the top of the screen. Show it with `messengerProvider`.
///
/// It is at the top because there is no keyboard, no navigation bar and no
/// button that it could cover. Swipe it up to close it.
class Toast extends StatefulWidget {
  const Toast({
    required this.text,
    required this.kind,
    required this.onClosed,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String text;
  final ToastKind kind;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Runs when it is not visible any more.
  final VoidCallback onClosed;

  @override
  State<Toast> createState() => _ToastState();
}

class _ToastState extends State<Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: Motion.medium,
    reverseDuration: Motion.fast,
  );
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    _animation.forward();
    // Long texts and buttons need more time, a screen reader even more.
    final seconds =
        3 +
        widget.text.length ~/ 40 +
        (widget.onAction == null ? 0 : 3) +
        (MediaQuery.accessibleNavigationOf(context) ? 5 : 0);
    _timer = Timer(Duration(seconds: seconds), _close);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animation.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    _timer?.cancel();
    await _animation.reverse();
    if (mounted) widget.onClosed();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, color) = switch (widget.kind) {
      ToastKind.success => (Icons.check_circle_rounded, colors.success),
      ToastKind.info => (Icons.info_rounded, colors.info),
      ToastKind.warning => (Icons.warning_rounded, colors.warning),
      ToastKind.error => (Icons.error_rounded, colors.danger),
    };
    final position = CurvedAnimation(parent: _animation, curve: Motion.enter);

    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: SlideTransition(
          position: position.drive(
            Tween(begin: const Offset(0, -1), end: Offset.zero),
          ),
          child: FadeTransition(
            opacity: position,
            child: Dismissible(
              key: const ValueKey('toast'),
              direction: DismissDirection.up,
              onDismissed: (_) => widget.onClosed(),
              child: Padding(
                padding: EdgeInsets.all(12.r),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Semantics(
                    liveRegion: true,
                    container: true,
                    child: Material(
                      color: colors.surface,
                      elevation: 6,
                      shadowColor: Colors.black38,
                      shape: RoundedRectangleBorder(
                        borderRadius: context.corners.card,
                        side: BorderSide(color: colors.border),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, color: color, size: 22.sp),
                            const Gap(12),
                            Flexible(
                              child: Text(widget.text, style: AppText.body),
                            ),
                            if (widget.onAction != null) ...[
                              const Gap(8),
                              TextButton(
                                onPressed: () {
                                  widget.onAction!();
                                  unawaited(_close());
                                },
                                child: Text(widget.actionLabel ?? ''),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
