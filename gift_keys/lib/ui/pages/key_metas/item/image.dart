import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/key_metas_cubit.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class KeyMetaImageBackground extends StatefulWidget {
  const KeyMetaImageBackground({
    required this.id,
    required this.child,
    super.key,
  });

  final int id;
  final Widget child;

  @override
  State<KeyMetaImageBackground> createState() => _KeyMetaImageBackgroundState();
}

class _KeyMetaImageBackgroundState extends State<KeyMetaImageBackground> {
  late final FileImage _fileImage = FileImage(
    context.read<KeyMetasCubit>().image(widget.id),
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: _fileImage,
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(
              alpha: switch (context.theme.brightness) {
                Brightness.light => 0,
                Brightness.dark => 0.2,
              },
            ),
            BlendMode.darken,
          ),
        ),
      ),
      child: widget.child,
    );
  }
}
