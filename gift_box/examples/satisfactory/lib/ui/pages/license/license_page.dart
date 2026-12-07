import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/assets.dart';
import 'package:material_ui/material_ui.dart';

class CustomLicensePage extends StatelessWidget {
  const CustomLicensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppVersionCubit>(
      create: (_) => Injector.instance<AppVersionCubit>(),
      child: Builder(
        builder: (context) => LicensePage(
          applicationName: context.t.appName,
          applicationVersion: context.read<AppVersionCubit>().state,
          applicationLegalese: context.t.pages.settings.license.legalese,
          applicationIcon: Image.asset(
            Assets.launcherIcon,
            width: 75,
            height: 75,
          ),
        ),
      ),
    );
  }
}
