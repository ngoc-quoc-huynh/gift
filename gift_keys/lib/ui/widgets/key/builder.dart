import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:material_ui/material_ui.dart';

class const KeyPageBuilder({
  required final Widget Function(GiftKeyWithImage) builder,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KeyCubit, KeyState>(
      builder: (context, state) => switch (state) {
        KeyLoadOnSuccess(:final keyWithImage) => builder(keyWithImage),
        _ => throw AssertionError('At this point, the key should be loaded.'),
      },
    );
  }
}
