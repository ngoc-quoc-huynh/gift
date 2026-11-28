import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:material_ui/material_ui.dart';

class const KeyDeleteDialog({super.key}) extends StatelessWidget {
  static Future<void> show(BuildContext context, int id) async {
    final reset = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const KeyDeleteDialog(),
    );

    if (context.mounted && (reset ?? false)) {
      unawaited(context.read<KeyFormCubit>().delete(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog.alert(
      title: context.t.pages.key.deleteDialog.title,
      content: Padding(
        padding: const .symmetric(
          horizontal: Sizes.horizontalPadding,
        ),
        child: Text(context.t.pages.key.deleteDialog.content),
      ),
      actions: [
        const .cancel(),
        .confirm(result: () => true),
      ],
    );
  }
}
