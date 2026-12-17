import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/dialog.dart';
import 'package:gift_box_satisfactory/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsFeedbackDialog._() extends StatelessWidget {
  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    useRootNavigator: false,
    builder: (_) => BlocProvider<SettingsCubit>(
      create: (_) => Injector.instance<SettingsCubit>(),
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
    return BlocListener<SettingsCubit, SettingsState>(
      listener: _onSettingsStateChanged,
      child: CustomDialog.normal(
        title: translations.title,
        content: Text(translations.description),
        action: FilledButton(
          child: Text(translations.button),
          onPressed: () =>
              context.read<SettingsCubit>().openFeedback(_feedbackUrl),
        ),
      ),
    );
  }

  void _onSettingsStateChanged(BuildContext context, SettingsState state) {
    switch (state) {
      case SettingsInitial() || SettingsFeedbackInProgress():
        break;
      case SettingsFeedbackOnFailure():
        CustomSnackBar.showInfo(context, context.t.general.error);
    }
  }
}
