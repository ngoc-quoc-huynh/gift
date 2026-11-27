import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_keys/domain/blocs/value/cubit.dart';
import 'package:gift_keys/domain/models/language.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:gift_keys/ui/widgets/dialog/radio_option.dart';
import 'package:material_ui/material_ui.dart';

class SettingsLanguageDialog extends StatelessWidget {
  const SettingsLanguageDialog({super.key});

  static Future<void> show(
    BuildContext context,
    LanguageOption currentOption,
  ) async {
    final option = await showDialog<LanguageOption>(
      context: context,
      useRootNavigator: false,
      builder: (_) => BlocProvider<LanguageOptionValueCubit>(
        create: (_) => LanguageOptionValueCubit(currentOption),
        child: const SettingsLanguageDialog(),
      ),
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
