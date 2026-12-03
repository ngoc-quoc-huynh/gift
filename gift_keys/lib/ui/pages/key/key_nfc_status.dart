import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/utils/theme_data_extension.dart';
import 'package:gift_keys/ui/widgets/app_lifecycle_observer.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class const KeyNfcStatus({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<NfcStatusCubit>(
      create: (_) {
        final cubit = Injector.instance<NfcStatusCubit>();
        unawaited(cubit.check());

        return cubit;
      },
      child: Builder(
        builder: (context) => AppLifecycleObserver(
          onResume: () => unawaited(context.read<NfcStatusCubit>().check()),
          child: BlocBuilder<NfcStatusCubit, NfcStatusState>(
            builder: (context, state) => switch (state) {
              NfcStatusLoadInProgress() => const SizedBox.shrink(),
              NfcStatusLoadOnSuccess(:final isEnabled) => IconButton(
                tooltip: context.t.pages.key.nfcStatus,
                onPressed: () => _onPressed(context, isEnabled: isEnabled),
                icon: Icon(
                  Icons.nfc,
                  color: switch (isEnabled) {
                    false => context.colorScheme.error,
                    true => context.theme.customColors.success,
                  },
                ),
              ),
              NfcStatusLoadOnFailure() => IconButton(
                tooltip: context.t.pages.key.nfcStatus,
                onPressed: () =>
                    CustomSnackBar.showError(context, context.t.general.error),
                icon: Icon(Icons.nfc, color: context.colorScheme.error),
              ),
            },
          ),
        ),
      ),
    );
  }

  void _onPressed(BuildContext context, {required bool isEnabled}) {
    final message = switch (isEnabled) {
      false => context.t.pages.key.nfcHintDisabled,
      true => context.t.pages.key.nfcHintEnabled,
    };

    CustomSnackBar.showInfo(context, message);
  }
}
