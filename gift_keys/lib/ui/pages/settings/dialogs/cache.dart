import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/dialog/alert_action.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class SettingsCacheDialog extends StatelessWidget {
  const SettingsCacheDialog({super.key});

  static Future<void> show(BuildContext context) async {
    final delete = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const SettingsCacheDialog(),
    );

    if (context.mounted && (delete ?? false)) {
      imageCache.clear();
      await Injector.instance<ImageRepository>().clearCache();
      if (context.mounted) {
        CustomSnackBar.showSuccess(
          context,
          context.t.pages.settings.cacheUpdate,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog.alert(
      title: context.t.pages.settings.dialogs.cache.title,
      content: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: Text(context.t.pages.settings.dialogs.cache.content),
      ),
      actions: [
        const AlertDialogAction.cancel(),
        AlertDialogAction.confirm(result: () => true),
      ],
    );
  }
}
