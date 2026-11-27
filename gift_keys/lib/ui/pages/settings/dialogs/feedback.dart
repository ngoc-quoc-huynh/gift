import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/config.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SettingsFeedbackDialog extends StatelessWidget {
  const SettingsFeedbackDialog({super.key});

  static Future<void> show(BuildContext context) async {
    final giveFeedback = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const SettingsFeedbackDialog(),
    );

    if (giveFeedback ?? false) {
      await Injector.instance<LauncherRepository>().launchUri(
        Config.githubDiscussionUri,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.dialogs.feedback;
    return CustomDialog.normal(
      title: translations.title,
      content: Padding(
        padding: const EdgeInsets.symmetric(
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
