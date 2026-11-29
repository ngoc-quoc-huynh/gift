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
  static Future<void> show(
    BuildContext context,
    LanguageOption currentOption,
  ) async {
    final option = await showDialog<LanguageOption>(
      context: context,
      useRootNavigator: false,
      builder: (_) => SettingsLanguageDialog(initialValue: currentOption),
    );

    if (context.mounted && option != null) {
      context.read<LanguageOptionHydratedValueCubit>().update(option);
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.dialogs.language;
    return CustomDialog.radio(
      title: translations.title,
      initialValue: initialValue,
      options: [
        RadioDialogOption(
          value: LanguageOption.english,
          title: translations.english,
        ),
        RadioDialogOption(
          value: LanguageOption.german,
          title: translations.german,
        ),
        RadioDialogOption(
          value: LanguageOption.system,
          title: translations.device,
        ),
      ],
    );
  }
}
