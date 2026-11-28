import 'package:gift_box_satisfactory/domain/repositories/app_info_repository.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:material_ui/material_ui.dart';

class CustomLicensePage extends StatelessWidget {
  const CustomLicensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LicensePage(
      applicationName: context.t.appName,
      applicationVersion: Injector.instance<AppInfoRepository>().version,
      applicationLegalese: context.t.pages.settings.license.legalese,
      applicationIcon: Image.asset(
        Asset.launcherIcon(),
        width: 75,
        height: 75,
      ),
    );
  }
}
