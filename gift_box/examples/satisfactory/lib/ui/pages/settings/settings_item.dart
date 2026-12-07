import 'package:dynamic_color/dynamic_color.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsItem({
  required final IconData icon,
  required final Color iconColor,
  required final String title,
  final bool enabled = true,
  final String? subtitle,
  final VoidCallback? onPressed,
  final Widget? trailing,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (onPressed, iconAlpha) = switch (enabled) {
      false => (null, 0.3),
      true => (this.onPressed, 1.0),
    };
    final iconColor = this.iconColor.harmonizeWith(context.colorScheme.primary);

    return ListTile(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.all(.circular(10)),
          ),
          child: Icon(
            icon,
            color: iconColor.withValues(alpha: iconAlpha),
          ),
        ),
      ),
      title: Text(title),
      subtitle: switch (subtitle) {
        null => null,
        final subtitle => Text(subtitle),
      },
      trailing: trailing ?? const Icon(Icons.chevron_right),
      enabled: enabled,
      onTap: onPressed,
    );
  }
}
