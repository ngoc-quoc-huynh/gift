import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsCacheDialog({super.key}) extends StatelessWidget {
  static Future<void> show(BuildContext context) async {
    final delete = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const SettingsCacheDialog(),
    );

    if (context.mounted && (delete ?? false)) {
      unawaited(context.read<SettingsCubit>().clearCache());
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog.alert(
      title: context.t.pages.settings.dialogs.cache.title,
      content: Text(context.t.pages.settings.dialogs.cache.content),
      actions: [
        const .cancel(),
        .confirm(result: () => true),
      ],
    );
  }
}
