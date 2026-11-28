import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMetaImageBackground({
  required final int id,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: FileImage(context.read<KeyMetasCubit>().image(id)),
          fit: .cover,
          colorFilter: .mode(
            Colors.black.withValues(
              alpha: switch (context.theme.brightness) {
                .light => 0,
                .dark => 0.2,
              },
            ),
            .darken,
          ),
        ),
      ),
      child: child,
    );
  }
}
