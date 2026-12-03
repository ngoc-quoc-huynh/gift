import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/widgets/key_form/key_form.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const AddKeyPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<KeyEditorCubit>(
      create: (_) => Injector.instance<KeyEditorCubit>(),
      child: BlocListener<KeyEditorCubit, KeyEditorState>(
        listener: _onKeyFormStateChanged,
        child: Builder(
          builder: (context) => KeyForm(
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
                  context.read<KeyEditorCubit>().add(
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

  void _onKeyFormStateChanged(BuildContext context, KeyEditorState state) {
    if (state case KeyEditorLoadOnSuccess(:final metaWithImage)) {
      // The list may have resolved the image before it was moved.
      unawaited(FileImage(metaWithImage.image).evict());
      context.pop();
    }
  }
}
