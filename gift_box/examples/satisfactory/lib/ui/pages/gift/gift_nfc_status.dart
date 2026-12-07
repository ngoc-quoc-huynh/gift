import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/app_lifecycle_observer.dart';
import 'package:gift_box_satisfactory/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class GiftNfcStatus extends StatelessWidget {
  const GiftNfcStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = context.colorScheme.primary;

    return BlocProvider<NfcStatusCubit>(
      create: (_) {
        final cubit = Injector.instance<NfcStatusCubit>();
        unawaited(cubit.check());

        return cubit;
      },
      child: Builder(
        builder: (context) => AppLifecycleObserver(
          onResume: () => context.read<NfcStatusCubit>().check(),
          child: BlocBuilder<NfcStatusCubit, NfcStatusState>(
            builder: (context, state) => switch (state) {
              NfcStatusLoadInProgress() ||
              NfcStatusLoadOnFailure() => const SizedBox.shrink(),
              NfcStatusLoadOnSuccess(:final isEnabled) => IconButton(
                onPressed: () => _onPressed(context, isEnabled: isEnabled),
                icon: Icon(
                  Icons.nfc,
                  color: switch (isEnabled) {
                    false => Colors.red,
                    true => Colors.green,
                  }.harmonizeWith(primaryColor),
                ),
              ),
            },
          ),
        ),
      ),
    );
  }

  void _onPressed(BuildContext context, {required bool isEnabled}) {
    final message = switch (isEnabled) {
      false => context.t.pages.gift.nfcHintDisabled,
      true => context.t.pages.gift.nfcHintEnabled,
    };

    CustomSnackBar.showInfo(context, message);
  }
}
