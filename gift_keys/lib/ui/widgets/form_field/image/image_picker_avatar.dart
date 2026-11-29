import 'dart:async';

import 'package:file/file.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

sealed class const ImagePickerAvatar({
  required final VoidCallback onImagePicked,
  super.key,
}) extends StatefulWidget {
  const factory selected({
    required File file,
    required VoidCallback onImagePicked,
    Key? key,
  }) = _Selected;

  const factory empty({
    required VoidCallback onImagePicked,
    Key? key,
  }) = _Empty;

  @protected
  static const radius = 50.0;
}

class const _Selected({
  required final File file,
  required super.onImagePicked,
  super.key,
}) extends ImagePickerAvatar {
  @override
  State<StatefulWidget> createState() => _SelectedState();
}

class _SelectedState() extends State<_Selected> {
  late ImageProvider _imageProvider;
  DateTime? _lastModified;

  @override
  void initState() {
    super.initState();
    final file = widget.file;
    // A key's image can be missing, e.g. after a failed save.
    if (file.existsSync()) {
      _lastModified = file.lastModifiedSync();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _imageProvider = ResizeImage(
      FileImage(widget.file),
      width: _computeImageWidth(context),
    );
  }

  @override
  void didUpdateWidget(covariant _Selected oldWidget) {
    super.didUpdateWidget(oldWidget);
    final file = widget.file;
    if (file.existsSync()) {
      final newLastModified = file.lastModifiedSync();

      if (_lastModified != newLastModified) {
        unawaited(_imageProvider.evict());
        _imageProvider = ResizeImage(
          FileImage(file),
          width: _computeImageWidth(context),
        );
        _lastModified = newLastModified;
      }
    }
  }

  @override
  void dispose() {
    unawaited(_imageProvider.evict());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: ImagePickerAvatar.radius,
      backgroundImage: _imageProvider,
      child: Material(
        shape: const CircleBorder(),
        color: Colors.transparent,
        clipBehavior: .hardEdge,
        child: InkWell(onTap: widget.onImagePicked),
      ),
    );
  }

  int _computeImageWidth(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return (ImagePickerAvatar.radius * 2 * devicePixelRatio).toInt();
  }
}

class const _Empty({required super.onImagePicked, super.key})
    extends ImagePickerAvatar {
  @override
  State<StatefulWidget> createState() => _EmptyState();
}

class _EmptyState() extends State<_Empty> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: ImagePickerAvatar.radius,
          backgroundColor: context.colorScheme.primaryContainer,
          child: const Icon(Icons.image, size: 40),
        ),
        Material(
          shape: const CircleBorder(),
          clipBehavior: .hardEdge,
          color: Colors.transparent,
          child: SizedBox(
            width: ImagePickerAvatar.radius * 2,
            height: ImagePickerAvatar.radius * 2,
            child: InkWell(onTap: widget.onImagePicked),
          ),
        ),
      ],
    );
  }
}
