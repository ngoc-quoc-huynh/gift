import 'dart:async';

import 'package:file/file.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const ImagePickerAvatar({
  required final File? file,
  required final bool isPicking,
  required final VoidCallback onImagePicked,
  super.key,
}) extends StatefulWidget {
  @override
  State<ImagePickerAvatar> createState() => _ImagePickerAvatarState();
}

class _ImagePickerAvatarState() extends State<ImagePickerAvatar> {
  static const _radius = 50.0;

  ImageProvider? _image;
  int? _imageWidth;

  /// Runs on every dependency change, e.g. the theme, so it rebuilds the image
  /// only when the decode width changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final imageWidth = (_radius * 2 * MediaQuery.devicePixelRatioOf(context))
        .toInt();
    if (imageWidth != _imageWidth) {
      _imageWidth = imageWidth;
      _updateImage();
    }
  }

  @override
  void didUpdateWidget(covariant ImagePickerAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.file?.path != oldWidget.file?.path) _updateImage();
  }

  @override
  void dispose() {
    _evictImage();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: _radius,
      backgroundColor: context.colorScheme.primaryContainer,
      backgroundImage: _image,
      child: Material(
        shape: const CircleBorder(),
        color: Colors.transparent,
        clipBehavior: .hardEdge,
        child: InkWell(
          onTap: widget.onImagePicked,
          child: switch ((widget.isPicking, _image)) {
            (true, _) => const Center(child: CircularProgressIndicator()),
            (false, null) => const Center(child: Icon(Icons.image, size: 40)),
            (false, _?) => null,
          },
        ),
      ),
    );
  }

  /// Decodes at the avatar size and drops the previous image from the cache.
  void _updateImage() {
    _evictImage();
    _image = switch (widget.file) {
      null => null,
      final file => ResizeImage(FileImage(file), width: _imageWidth),
    };
  }

  void _evictImage() {
    if (_image case final image?) unawaited(image.evict());
  }
}
