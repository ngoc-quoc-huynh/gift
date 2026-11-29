import 'package:file/file.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMetasImageBackground({
  required final File image,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: FileImage(image),
          fit: .cover,
          colorFilter: switch (context.theme.brightness) {
            .light => null,
            .dark => .mode(Colors.black.withValues(alpha: 0.2), .darken),
          },
        ),
      ),
      child: child,
    );
  }
}
