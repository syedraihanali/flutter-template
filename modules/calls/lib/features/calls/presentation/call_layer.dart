import 'dart:async';

import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/call_controller.dart';

/// Lies around the whole app. It opens the page when somebody calls and shows a
/// bar while the user does something else during a call.
class CallLayer extends ConsumerStatefulWidget {
  const CallLayer({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<CallLayer> createState() => _CallLayerState();
}

class _CallLayerState extends ConsumerState<CallLayer> {
  bool _isPageOpen = false;

  Future<void> _openPage() async {
    if (_isPageOpen) return;
    setState(() => _isPageOpen = true);
    await ref.read(routerProvider).push<void>(Routes.call);
    if (mounted) setState(() => _isPageOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(callProvider, (before, now) {
      if (before == null && now != null) unawaited(_openPage());
    });
    final call = ref.watch(callProvider);
    final isBarVisible = call != null && call.phase.isRunning && !_isPageOpen;
    return Column(
      children: [
        ExpandArea(
          isOpen: isBarVisible,
          child: Material(
            color: context.colors.success,
            child: InkWell(
              onTap: _openPage,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Center(
                    child: Text(
                      context.l10n.callsReturn,
                      style: AppText.label.colored(context.colors.background),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: isBarVisible,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
