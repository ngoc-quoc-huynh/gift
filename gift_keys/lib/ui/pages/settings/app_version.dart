import 'package:gift_keys/domain/repositories/app_info_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAppVersion extends StatelessWidget {
  const SettingsAppVersion({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kBottomNavigationBarHeight,
      child: SafeArea(
        minimum: const EdgeInsets.only(bottom: Sizes.verticalPadding),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Text(Injector.instance<AppInfoRepository>().version),
        ),
      ),
    );
  }
}
