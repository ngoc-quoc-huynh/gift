import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_box_satisfactory/domain/blocs/value/cubit.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio/dialog.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio/option.dart';
import 'package:material_ui/material_ui.dart';

class SettingsDesignDialog extends StatelessWidget {
  const SettingsDesignDialog._(this._themeMode);

  final ThemeMode _themeMode;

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
    return BlocProvider<ThemeModeCubit>(
      create: (_) => ThemeModeCubit(_themeMode),
      child: RadioDialog<ThemeMode>(
        title: translations.title,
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
      ),
    );
  }
}
