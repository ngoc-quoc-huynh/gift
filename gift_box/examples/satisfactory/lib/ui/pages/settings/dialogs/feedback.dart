import 'package:gift_box_satisfactory/domain/repositories/launcher_repository.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/dialog.dart';
import 'package:material_ui/material_ui.dart';

class SettingsFeedbackDialog extends StatelessWidget {
  const SettingsFeedbackDialog._();

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    useRootNavigator: false,
    builder: (_) => const SettingsFeedbackDialog._(),
  );

  static final _feedbackUrl = Uri.https(
    'github.com',
    '/ngoc-quoc-huynh/gift/discussions',
  );

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.feedback;
    return CustomDialog.normal(
      title: translations.title,
      content: Text(translations.description),
      action: FilledButton(
        child: Text(translations.button),
        onPressed: () =>
            Injector.instance<LauncherRepository>().openUri(_feedbackUrl),
      ),
    );
  }
}
