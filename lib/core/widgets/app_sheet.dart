import 'package:material_ui/material_ui.dart';

import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/gap.dart';
import '../ui/scale.dart';

/// A sheet from the bottom with an optional title. It scrolls when the content
/// is tall and stays above the keyboard. Close it with
/// `Navigator.pop(context, result)`.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  bool isDismissible = true,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true, // above the main navigation
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: isDismissible,
  enableDrag: isDismissible,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
              child: Text(
                title,
                style: AppText.title,
                textAlign: TextAlign.center,
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
              child: builder(context),
            ),
          ),
        ],
      ),
    ),
  ),
);

/// One entry of [showOptions].
@immutable
final class SheetOption<T> {
  const SheetOption(
    this.value,
    this.label, {
    this.icon,
    this.text,
    this.isDangerous = false,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// A second line that explains the option.
  final String? text;

  /// Red, for "Delete" and "Block".
  final bool isDangerous;
}

/// Lets the user pick one option from a sheet. Null when it was closed.
///
/// ```dart
/// final action = await showOptions(context, options: [
///   SheetOption(PhotoAction.share, l10n.share, icon: Icons.share),
///   SheetOption(PhotoAction.delete, l10n.delete, isDangerous: true),
/// ]);
/// ```
Future<T?> showOptions<T>(
  BuildContext context, {
  required List<SheetOption<T>> options,
  String? title,
  T? selected,
}) => showAppSheet<T>(
  context,
  title: title,
  builder: (context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in options)
          ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
            leading: option.icon == null ? null : Icon(option.icon),
            iconColor: option.isDangerous ? colors.danger : null,
            title: Text(
              option.label,
              style: AppText.s16.w500.colored(
                option.isDangerous ? colors.danger : colors.text,
              ),
            ),
            subtitle: option.text == null ? null : Text(option.text!),
            selected: option.value == selected,
            trailing: option.value == selected
                ? Icon(Icons.check_rounded, color: colors.primary)
                : null,
            onTap: () => Navigator.pop(context, option.value),
          ),
        const Gap(4),
      ],
    );
  },
);
