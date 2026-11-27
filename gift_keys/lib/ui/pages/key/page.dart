import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/key.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:gift_keys/ui/blocs/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/pages/key/menu_anchor.dart';
import 'package:gift_keys/ui/pages/key/nfc_status.dart';
import 'package:gift_keys/ui/pages/key/rive.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/utils/date_time_extension.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class KeyPage extends StatelessWidget {
  const KeyPage({required this.giftKey, super.key});

  final GiftKey giftKey;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<KeyFormCubit>(
      create: (_) => Injector.instance<KeyFormCubit>(),
      child: BlocListener<KeyFormCubit, KeyFormState>(
        listener: _onKeyFormStateChanged,
        child: BlocListener<KeyCubit, KeyState>(
          listener: _onKeyStateChanged,
          child: Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => context.pop()),
              title: Text(context.t.pages.key.appBar),
              actions: [KeyMenuAnchor(id: giftKey.id)],
            ),
            body: _Body(giftKey),
          ),
        ),
      ),
    );
  }

  void _onKeyStateChanged(
    BuildContext context,
    KeyState state,
  ) => switch (state) {
    KeyLoadOnSuccess(giftKey: GiftKey(:final aid, :final password)) =>
      context.read<NfcDiscoveryBloc>().add(
        NfcDiscoveryInitializeEvent(aid: aid, password: password),
      ),
    _ => null,
  };

  void _onKeyFormStateChanged(BuildContext context, KeyFormState state) =>
      switch (state) {
        KeyFormLoadOnFailure() => CustomSnackBar.showError(
          context,
          context.t.general.error,
        ),
        KeyFormDeleteOnSuccess() => _onDeleted(context),
        _ => null,
      };

  void _onDeleted(BuildContext context) {
    CustomSnackBar.showSuccess(context, context.t.pages.keys.deleteSuccess);
    context.pop();
  }
}

class _Body extends StatelessWidget {
  const _Body(this.giftKey);

  final GiftKey giftKey;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final primaryColor = context.colorScheme.primary;

    return SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          BlocSelector<KeyFormCubit, KeyFormState, bool>(
            selector: (state) => state is KeyFormLoadInProgress,
            builder: (context, isDeleting) => PopScope(
              canPop: isDeleting,
              child: const Align(
                alignment: Alignment.topRight,
                child: KeyNfcStatus(),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Sizes.horizontalPadding,
                vertical: Sizes.verticalPadding,
              ),
              child: ResponsiveBox(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: RiveKey(
                        aid: giftKey.aid,
                        password: giftKey.password,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      giftKey.name,
                      style: textTheme.displayLarge?.copyWith(
                        color: primaryColor,
                      ),
                    ),
                    Text(
                      giftKey.birthday.formatDate(context.t.$meta.locale),
                      style: textTheme.displaySmall?.copyWith(
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
