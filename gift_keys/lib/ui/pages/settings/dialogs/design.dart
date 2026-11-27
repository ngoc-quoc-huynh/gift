import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_keys/domain/blocs/value/cubit.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:gift_keys/ui/widgets/dialog/radio_option.dart';
import 'package:material_ui/material_ui.dart';

class SettingsDesignDialog extends StatelessWidget {
  const SettingsDesignDialog({super.key});

  static Future<void> show(
    BuildContext context,
    ThemeMode currentThemeMode,
  ) async {
    final themeMode = await showDialog<ThemeMode>(
      context: context,
      useRootNavigator: false,
      builder: (context) => BlocProvider<ThemeModeValueCubit>(
        create: (_) => ThemeModeValueCubit(currentThemeMode),
        child: const SettingsDesignDialog(),
      ),
    );

    if (context.mounted && themeMode != null) {
      context.read<ThemeModeHydratedValueCubit>().update(themeMode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.dialogs.design;
    return CustomDialog.radio(
      title: translations.title,
      options: [
        RadioDialogOption<ThemeMode>(
          value: ThemeMode.light,
          title: translations.bright,
        ),
        RadioDialogOption(
          value: ThemeMode.dark,
          title: translations.dark,
        ),
        RadioDialogOption(
          value: ThemeMode.system,
          title: translations.device,
        ),
      ],
    );
  }
}
