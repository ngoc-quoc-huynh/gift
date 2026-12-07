import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio_dialog.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio_dialog_option.dart';
import 'package:material_ui/material_ui.dart';

class SettingsDesignDialog extends StatelessWidget {
  const SettingsDesignDialog._(this._initialValue);

  final ThemeMode _initialValue;

  static Future<void> show(BuildContext context) async {
    final cubit = context.read<HydratedThemeModeCubit>();
    final themeMode = await showDialog<ThemeMode?>(
      context: context,
      useRootNavigator: false,
      builder: (_) => SettingsDesignDialog._(cubit.state),
    );

    if (context.mounted && themeMode != null) {
      cubit.update(themeMode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings.design;
    return RadioDialog<ThemeMode>(
      title: translations.title,
      initialValue: _initialValue,
      options: [
        RadioDialogOption(
          title: translations.light,
          value: ThemeMode.light,
        ),
        RadioDialogOption(
          title: translations.dark,
          value: ThemeMode.dark,
        ),
        RadioDialogOption(
          title: translations.system,
          value: ThemeMode.system,
        ),
      ],
    );
  }
}
