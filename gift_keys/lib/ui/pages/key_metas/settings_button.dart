import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/router/routes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMetasSettingsButton({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: .topRight,
      child: IconButton(
        onPressed: () => context.pushRoute(Routes.settingsPage),
        tooltip: context.t.pages.keys.settings,
        icon: const Icon(Icons.settings),
      ),
    );
  }
}
