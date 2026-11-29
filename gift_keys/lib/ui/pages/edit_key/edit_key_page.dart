import 'dart:async';

import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/page/form_field_page.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const EditKeyPage({
  required final GiftKey giftKey,
  required final File image,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      onPopInvokedWithResult: (_, result) => _onPopInvoked(context, result),
      child: BlocProvider<KeyFormCubit>(
        create: (_) => Injector.instance<KeyFormCubit>(),
        child: BlocListener<KeyFormCubit, KeyFormState>(
          listener: _onKeyFormStateChanged,
          child: Builder(
            builder: (context) => FormFieldPage(
              title: context.t.pages.editKey.appBar,
              buttonTitle: context.t.pages.editKey.update,
              giftKey: giftKey,
              image: image,
              onSubmitted: (imagePath, name, birthday, aid, password) =>
                  unawaited(
                    context.read<KeyFormCubit>().update(
                      id: giftKey.id,
                      imagePath: imagePath,
                      name: name,
                      birthday: birthday,
                      aid: aid,
                      password: password,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  void _onPopInvoked(BuildContext context, bool? result) {
    if (result != true) {
      context.read<NfcDiscoveryBloc>().add(const NfcDiscoveryResumeEvent());
    }
  }

  void _onKeyFormStateChanged(BuildContext context, KeyFormState state) =>
      switch (state) {
        KeyFormLoadOnSuccess(:final metaWithImage) => _onSaved(
          context,
          metaWithImage,
        ),
        KeyFormLoadOnFailure() => CustomSnackBar.showError(
          context,
          context.t.general.error,
        ),
        _ => null,
      };

  void _onSaved(BuildContext context, GiftKeyMetaWithImage metaWithImage) {
    unawaited(FileImage(metaWithImage.image).evict());
    unawaited(context.read<KeyCubit>().load(metaWithImage.meta.id));
    context.pop();
  }
}
