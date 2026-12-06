import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/dialog/dialog.dart';
import 'package:material_ui/material_ui.dart';

class const KeyDeleteDialog({super.key}) extends StatelessWidget {
  /// Pauses discovery and deletes the key with [id] if the user confirms.
  ///
  /// A cancel resumes discovery here; a failed delete resumes it on the key
  /// page.
  static Future<void> show(BuildContext context, int id) async {
    context.read<NfcDiscoveryBloc>().add(const NfcDiscoveryPauseEvent());

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const KeyDeleteDialog(),
    );

    if (!context.mounted) return;
    if (confirmed ?? false) {
      unawaited(context.read<KeyEditorCubit>().delete(id));
    } else {
      context.read<NfcDiscoveryBloc>().add(const NfcDiscoveryResumeEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog.alert(
      title: context.t.pages.key.deleteDialog.title,
      content: Text(context.t.pages.key.deleteDialog.content),
      actions: const [
        .cancel(),
        .confirm(result: true),
      ],
    );
  }
}
