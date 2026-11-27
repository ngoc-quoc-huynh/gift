import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/assets.dart';
import 'package:gift_keys/ui/blocs/settings_cubit.dart';
import 'package:material_ui/material_ui.dart';

class CustomLicensePage extends StatelessWidget {
  const CustomLicensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LicensePage(
      applicationName: context.t.appName,
      applicationVersion: context.read<SettingsCubit>().state.version,
      applicationIcon: Image.asset(Assets.launcherIcon(), height: 75),
      applicationLegalese: context.t.pages.license.copyright,
    );
  }
}
