import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../animations/entrance.dart';
import '../errors/failure.dart';
import '../l10n/failure_text.dart';
import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/gap.dart';
import '../ui/scale.dart';
import 'app_button.dart';

/// A page or a section is loading. For lists `SkeletonList` looks better.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// There is nothing to show yet. Say what the user can do about it.
class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.title,
    this.text,
    this.icon = Icons.inbox_outlined,
    this.image,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? text;
  final IconData icon;

  /// Replaces the [icon], for example with an illustration.
  final Widget? image;
  final String? actionLabel;
  final FutureOr<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
        child: Entrance(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                image ??
                    Container(
                      width: 88.r,
                      height: 88.r,
                      decoration: BoxDecoration(
                        color: colors.soft(colors.primary),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 40.sp, color: colors.primary),
                    ),
                const Gap(20),
                Text(title, textAlign: TextAlign.center, style: AppText.title),
                if (text != null) ...[
                  const Gap(6),
                  Text(
                    text!,
                    textAlign: TextAlign.center,
                    style: AppText.body.colored(colors.textMuted),
                  ),
                ],
                if (onAction != null) ...[
                  const Gap(20),
                  AppButton(
                    label: actionLabel ?? context.l10n.tryAgain,
                    onPressed: onAction,
                    style: AppButtonStyle.soft,
                    isWide: false,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A page or a section could not be loaded.
class ErrorView extends StatelessWidget {
  const ErrorView({required this.error, this.onRetry, super.key});

  /// Anything that was thrown.
  final Object error;
  final FutureOr<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = Failure.from(error);
    return EmptyView(
      icon: switch (failure.type) {
        FailureType.noInternet || FailureType.timeout => Icons.wifi_off_rounded,
        FailureType.notFound => Icons.search_off_rounded,
        FailureType.forbidden ||
        FailureType.unauthorised ||
        FailureType.sessionExpired => Icons.lock_outline_rounded,
        FailureType.maintenance => Icons.construction_rounded,
        _ => Icons.error_outline_rounded,
      },
      title: failure.isOffline
          ? context.l10n.offlineTitle
          : context.l10n.errorTitle,
      text: failure.text(context.l10n),
      onAction: onRetry,
    );
  }
}
