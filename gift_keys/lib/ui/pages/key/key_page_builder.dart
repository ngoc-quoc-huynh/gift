import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key/key_back_button.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';

class const KeyPageBuilder({
  required final Widget Function(GiftKeyWithImage) builder,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KeyCubit, KeyState>(
      builder: (context, state) => switch (state) {
        KeyLoadInProgress() => const Scaffold(),
        KeyLoadOnSuccess(:final keyWithImage) ||
        KeyReloadInProgress(:final keyWithImage) => builder(keyWithImage),
        KeyLoadOnFailure() => Scaffold(
          appBar: AppBar(leading: const KeyBackButton()),
          body: Padding(
            padding: const .symmetric(horizontal: Sizes.horizontalPadding),
            child: ErrorText(text: context.t.general.error),
          ),
        ),
      },
    );
  }
}
