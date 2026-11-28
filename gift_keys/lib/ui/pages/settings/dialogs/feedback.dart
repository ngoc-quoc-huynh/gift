import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsFeedbackDialog({super.key}) extends StatelessWidget {
  static Future<void> show(BuildContext context) async {
    final giveFeedback = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const SettingsFeedbackDialog(),
    );

    if (context.mounted && (giveFeedback ?? false)) {
      await context.read<SettingsCubit>().openFeedback();
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.dialogs.feedback;
    return CustomDialog.normal(
      title: translations.title,
      content: Padding(
        padding: const .symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: Text(translations.content),
      ),
      action: FilledButton(
        onPressed: () => context.pop(true),
        child: Text(translations.button),
      ),
    );
  }
}
