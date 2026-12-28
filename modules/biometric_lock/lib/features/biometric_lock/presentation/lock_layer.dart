import 'dart:async';

import '../../../core/ui.dart';
import '../controller/lock_controller.dart';

/// Covers the app while it is locked. The page below stays as it was.
class LockLayer extends ConsumerWidget {
  const LockLayer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLocked = ref.watch(lockProvider.select((lock) => lock.isLocked));
    return Stack(
      children: [
        // Nothing behind the lock can be focused or read out.
        ExcludeFocus(
          excluding: isLocked,
          child: ExcludeSemantics(excluding: isLocked, child: child),
        ),
        if (isLocked) const Positioned.fill(child: _LockedPage()),
      ],
    );
  }
}

class _LockedPage extends ConsumerStatefulWidget {
  const _LockedPage();

  @override
  ConsumerState<_LockedPage> createState() => _LockedPageState();
}

class _LockedPageState extends ConsumerState<_LockedPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_unlock()));
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    await ref
        .read(lockProvider.notifier)
        .unlock(context.l10n.biometricLockReason);
  }

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.background,
    child: EmptyView(
      icon: Icons.lock_outline_rounded,
      title: context.l10n.biometricLockLocked,
      actionLabel: context.l10n.biometricLockOpen,
      onAction: _unlock,
    ),
  );
}
