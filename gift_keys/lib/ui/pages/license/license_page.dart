import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/assets.dart';
import 'package:material_ui/material_ui.dart';

class const CustomLicensePage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppVersionCubit>(
      create: (_) => Injector.instance<AppVersionCubit>(),
      child: Builder(
        builder: (context) => LicensePage(
          applicationName: context.t.appName,
          applicationVersion: context.read<AppVersionCubit>().state,
          applicationIcon: Image.asset(
            Assets.launcherIcon,
            height: 75,
            excludeFromSemantics: true,
          ),
          applicationLegalese: context.t.pages.license.copyright,
        ),
      ),
    );
  }
}
