import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/gap.dart';
import '../ui/messenger.dart';
import '../ui/scale.dart';

/// A box on the page. With [onTap] it reacts to touch.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.borderColor,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? context.colors.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: context.corners.card,
      side: BorderSide(color: borderColor ?? context.colors.border),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding ?? EdgeInsets.all(16.r), child: child),
    ),
  );
}

/// A small label for a state: "Paid", "New", "Late".
class AppBadge extends StatelessWidget {
  const AppBadge(this.text, {this.color, this.icon, super.key});

  final String text;

  /// The primary color when null. Take one of `context.colors`.
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.colors.primary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: context.colors.soft(color),
        borderRadius: context.corners.small,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.sp, color: color),
            const Gap(4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.s12.w600.colored(color),
            ),
          ),
        ],
      ),
    );
  }
}

/// A hint inside of a page.
class NoticeBox extends StatelessWidget {
  const NoticeBox({
    required this.text,
    this.color,
    this.icon = Icons.info_outline_rounded,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String text;

  /// One of `context.colors`: info, warning, danger or success.
  final Color? color;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.colors.info;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: context.colors.soft(color),
        borderRadius: context.corners.card,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20.sp),
          const Gap(10),
          Expanded(child: Text(text, style: AppText.body)),
          if (onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel ?? context.l10n.ok),
            ),
        ],
      ),
    );
  }
}

/// The title of a part of a page, with a link such as "See all".
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {this.actionLabel, this.onAction, super.key});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(text, style: AppText.subtitle),
        ),
      ),
      if (onAction != null)
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel ?? context.l10n.seeAll),
        ),
    ],
  );
}

/// Chooses a number, such as how many items to buy.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  void _set(int value) {
    Haptics.tick();
    onChanged(value);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    value: '$value',
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
        borderRadius: context.corners.button,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.l10n.less,
            onPressed: value > min ? () => _set(value - 1) : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(minWidth: 24.w),
            child: ExcludeSemantics(
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: AppText.subtitle.steadyDigits,
              ),
            ),
          ),
          IconButton(
            tooltip: context.l10n.more,
            onPressed: value < max ? () => _set(value + 1) : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    ),
  );
}

/// Shows stars. With [onChanged] the user can give them.
class StarRating extends StatelessWidget {
  const StarRating({
    required this.value,
    this.onChanged,
    this.size = 20,
    this.count = 5,
    super.key,
  });

  final double value;
  final ValueChanged<int>? onChanged;
  final double size;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${value.toStringAsFixed(1)} / $count',
    container: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= count; star++)
          GestureDetector(
            onTap: onChanged == null
                ? null
                : () {
                    Haptics.tick();
                    onChanged!(star);
                  },
            child: Padding(
              padding: EdgeInsets.all(onChanged == null ? 0 : 6.r),
              child: Icon(
                value >= star - 0.25
                    ? Icons.star_rounded
                    : value >= star - 0.75
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
                size: size.sp,
                color: context.colors.warning,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Keeps the content of a page in the middle of a tablet instead of stretching
/// it.
class PageWidth extends StatelessWidget {
  const PageWidth({required this.child, this.maxWidth = 640, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Asks before a page with unsaved changes is closed.
class LeaveGuard extends StatelessWidget {
  const LeaveGuard({required this.hasChanges, required this.child, super.key});

  final bool hasChanges;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !hasChanges,
    onPopInvokedWithResult: (wasClosed, _) async {
      if (wasClosed) return;
      final mayLeave = await showConfirm(
        context,
        title: context.l10n.leaveTitle,
        text: context.l10n.leaveText,
        confirmLabel: context.l10n.leave,
        cancelLabel: context.l10n.stay,
        isDangerous: true,
      );
      if (mayLeave && context.mounted) Navigator.pop(context);
    },
    child: child,
  );
}
