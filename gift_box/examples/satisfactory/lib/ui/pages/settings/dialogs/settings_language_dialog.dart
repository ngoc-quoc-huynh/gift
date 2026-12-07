import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio_dialog.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio_dialog_option.dart';
import 'package:material_ui/material_ui.dart';

class SettingsLanguageDialog extends StatelessWidget {
  const SettingsLanguageDialog._(this._initialValue);

  final LanguageOption _initialValue;

  static Future<void> show(BuildContext context) async {
    final cubit = context.read<HydratedLanguageOptionCubit>();
    final locale = await showDialog<LanguageOption>(
      context: context,
      useRootNavigator: false,
      builder: (_) => SettingsLanguageDialog._(cubit.state),
    );

    if (context.mounted && locale != null) {
      cubit.update(locale);
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.language;
    return RadioDialog<LanguageOption>(
      title: translations.title,
      initialValue: _initialValue,
      options: [
        RadioDialogOption(
          title: translations.german,
          value: LanguageOption.german,
        ),
        RadioDialogOption(
          title: translations.english,
          value: LanguageOption.english,
        ),
        RadioDialogOption(
          title: translations.system,
          value: LanguageOption.system,
        ),
      ],
    );
  }
}
