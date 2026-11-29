import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key_form/key_form_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/form_field/page/form_field_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const AddKeyPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<KeyFormCubit>(
      create: (_) => Injector.instance<KeyFormCubit>(),
      child: BlocListener<KeyFormCubit, KeyFormState>(
        listener: _onKeyFormStateChanged,
        child: Builder(
          builder: (context) => FormFieldPage(
            title: context.t.pages.addKey.appBar,
            buttonTitle: context.t.pages.addKey.create,
            onSubmitted:
                ({
                  required imagePath,
                  required name,
                  required birthday,
                  required aid,
                  required password,
                }) => unawaited(
                  context.read<KeyFormCubit>().add(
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
    );
  }

  void _onKeyFormStateChanged(BuildContext context, KeyFormState state) {
    if (state case KeyFormLoadOnSuccess(:final metaWithImage)) {
      // The list may have resolved the image before it was moved.
      unawaited(FileImage(metaWithImage.image).evict());
      context.pop();
    }
  }
}
