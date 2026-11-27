import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:gift_keys/ui/blocs/key_metas_cubit.dart';
import 'package:gift_keys/ui/widgets/dialog/alert_action.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:material_ui/material_ui.dart';

class SettingsResetDialog extends StatelessWidget {
  const SettingsResetDialog({super.key});

  static Future<void> show(BuildContext context) async {
    final reset = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const SettingsResetDialog(),
    );

    if (context.mounted && (reset ?? false)) {
      unawaited(context.read<KeyMetasCubit>().reset());
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog.alert(
      title: context.t.pages.settings.dialogs.reset.title,
      content: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: Text(context.t.pages.settings.dialogs.reset.content),
      ),
      actions: [
        const AlertDialogAction.cancel(),
        AlertDialogAction.confirm(result: () => true),
      ],
    );
  }
}
