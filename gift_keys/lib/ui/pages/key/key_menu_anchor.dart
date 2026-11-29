import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key/key_delete_dialog.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMenuAnchor({
  required final int id,
  required final bool isEnabled,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      builder: (_, controller, child) => IconButton(
        tooltip: MaterialLocalizations.of(context).showMenuTooltip,
        onPressed: () => switch (controller.isOpen) {
          false => controller.open(),
          true => controller.close(),
        },
        icon: child!,
      ),
      menuChildren: [
        MenuItemButton(
          onPressed: isEnabled
              ? () => context
                  ..read<NfcDiscoveryBloc>().add(
                    const NfcDiscoveryPauseEvent(),
                  )
                  ..goRoute(
                    .editKeyPage,
                    pathParameters: {'id': id.toString()},
                  )
              : null,
          child: Text(context.t.pages.key.edit),
        ),
        MenuItemButton(
          onPressed: isEnabled
              ? () => unawaited(KeyDeleteDialog.show(context, id))
              : null,
          child: Text(context.t.pages.key.delete),
        ),
      ],
      child: const Icon(Icons.more_vert_outlined),
    );
  }
}
