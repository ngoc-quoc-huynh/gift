import 'package:gift_keys/domain/repositories/app_info_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/assets.dart';
import 'package:material_ui/material_ui.dart';

class CustomLicensePage extends StatelessWidget {
  const CustomLicensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LicensePage(
      applicationName: context.t.appName,
      applicationVersion: Injector.instance<AppInfoRepository>().version,
      applicationIcon: Image.asset(Assets.launcherIcon(), height: 75),
      applicationLegalese: context.t.pages.license.copyright,
    );
  }
}
