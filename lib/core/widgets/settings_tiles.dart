import 'package:material_ui/material_ui.dart';

import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/gap.dart';
import '../ui/scale.dart';

/// Rows that belong together on a settings or profile page.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.children, this.title, super.key});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Semantics(
                header: true,
                child: Text(
                  title!,
                  style: AppText.label.colored(context.colors.textMuted),
                ),
              ),
            ),
            const Gap(8),
          ],
          Material(
            color: context.colors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: context.corners.card,
              side: BorderSide(color: context.colors.border),
            ),
            child: Column(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) const Divider(),
                  child,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A row that opens something or shows a value.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.icon,
    required this.title,
    this.text,
    this.value,
    this.onTap,
    this.onLongPress,
    this.isDangerous = false,
    super.key,
  });

  final IconData icon;
  final String title;

  /// A second line.
  final String? text;

  /// Shown at the end of the row, such as the chosen language.
  final String? value;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Red, for "Log out" and "Delete".
  final bool isDangerous;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isDangerous ? colors.danger : colors.text;
    return ListTile(
      leading: Icon(
        icon,
        color: isDangerous ? colors.danger : colors.textMuted,
      ),
      title: Text(title, style: AppText.body.w500.colored(color)),
      subtitle: text == null ? null : Text(text!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            ConstrainedBox(
              // A long value must leave room for the title.
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.4,
              ),
              child: Text(
                value!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body.colored(colors.textMuted),
              ),
            ),
          if (onTap != null && !isDangerous)
            Icon(Icons.chevron_right_rounded, color: colors.textFaint),
        ],
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

/// A row with a switch.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.text,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? text;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    secondary: Icon(icon, color: context.colors.textMuted),
    title: Text(title, style: AppText.body.w500),
    subtitle: text == null ? null : Text(text!),
    value: value,
    onChanged: onChanged,
  );
}
