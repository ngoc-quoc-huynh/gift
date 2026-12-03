import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_settings_button.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMetasErrorView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          Padding(
            padding: const .symmetric(
              horizontal: Sizes.horizontalPadding,
              vertical: Sizes.verticalPadding,
            ),
            child: ErrorText(text: context.t.pages.keys.error.load),
          ),
          const KeyMetasSettingsButton(),
        ],
      ),
    );
  }
}
