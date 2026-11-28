import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings_cubit.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/dialog.dart';
import 'package:gift_box_satisfactory/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class SettingsFeedbackDialog extends StatelessWidget {
  const SettingsFeedbackDialog._();

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    useRootNavigator: false,
    builder: (_) => BlocProvider<SettingsCubit>.value(
      value: context.read<SettingsCubit>(),
      child: const SettingsFeedbackDialog._(),
    ),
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
        onPressed: () => _onPressed(context),
      ),
    );
  }

  Future<void> _onPressed(BuildContext context) async {
    final hasOpened = await context.read<SettingsCubit>().openFeedback(
      _feedbackUrl,
    );
    if (context.mounted && !hasOpened) {
      CustomSnackBar.showInfo(context, context.t.general.error);
    }
  }
}
