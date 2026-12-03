import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:gift_keys/ui/widgets/dialog/radio_dialog_option.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsLanguageDialog({
  required final LanguageOption initialValue,
  super.key,
}) extends StatelessWidget {
  static Future<void> show(BuildContext context) async {
    final cubit = context.read<LanguageOptionHydratedValueCubit>();
    final option = await showDialog<LanguageOption>(
      context: context,
      useRootNavigator: false,
      builder: (_) => SettingsLanguageDialog(initialValue: cubit.state),
    );

    if (option != null) cubit.update(option);
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.dialogs.language;
    return CustomDialog.radio<LanguageOption>(
      title: translations.title,
      initialValue: initialValue,
      options: [
        RadioDialogOption(
          value: .english,
          title: translations.english,
        ),
        RadioDialogOption(
          value: .german,
          title: translations.german,
        ),
        RadioDialogOption(
          value: .system,
          title: translations.device,
        ),
      ],
    );
  }
}
