import 'dart:async';
import 'dart:math';

import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/pages/key_metas/item/key_metas_item.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_add_button.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_error_view.dart';
import 'package:gift_keys/ui/pages/key_metas/key_metas_settings_button.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class const KeyMetasPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<KeyMetasCubit, KeyMetasState>(
        builder: (context, state) => switch (state) {
          KeyMetasLoadInProgress() => const Center(
            child: CircularProgressIndicator(),
          ),
          KeyMetasLoadOnSuccess(:final metasWithImage) => _Body(
            metasWithImage,
          ),
          KeyMetasLoadOnFailure() => const KeyMetasErrorView(),
        },
      ),
    );
  }
}

class const _Body(final List<GiftKeyMetaWithImage> metasWithImage)
    extends StatefulWidget {
  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState() extends State<_Body> {
  late final CarouselController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CarouselController(
      initialItem: widget.metasWithImage.isEmpty ? 0 : 1,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients) {
        _precacheNeighbors(_controller.leadingItem);
      }
    });
  }

  @override
  void didUpdateWidget(_Body oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.metasWithImage.indexWhere(
      (metaWithImage) => !oldWidget.metasWithImage.contains(metaWithImage),
    );
    if (index >= 0) {
      final metaWithImage = widget.metasWithImage[index];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onMetaChanged(metaWithImage, index);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metasWithImage = widget.metasWithImage;

    return CarouselView.builder(
      controller: _controller,
      onIndexChanged: _precacheNeighbors,
      itemExtent: .infinity,
      padding: .zero,
      shape: const RoundedRectangleBorder(),
      enableSplash: false,
      itemSnapping: true,
      // The add tile comes first, then one item per key.
      itemCount: metasWithImage.length + 1,
      itemBuilder: (_, index) => switch (index) {
        0 => const SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: .symmetric(horizontal: Sizes.horizontalPadding),
                child: KeyMetasAddButton(),
              ),
              KeyMetasSettingsButton(),
            ],
          ),
        ),
        _ => KeyMetasItem(
          meta: metasWithImage[index - 1].meta,
          image: metasWithImage[index - 1].image,
        ),
      },
    );
  }

  void _precacheNeighbors(int item) {
    // Item 0 is the add button, so the visible key has the index item - 1.
    final keys = widget.metasWithImage;
    for (final index in [item - 2, item]) {
      if (index >= 0 && index < keys.length) {
        unawaited(_precacheImage(keys[index].image));
      }
    }
  }

  /// Shows a key that was added or updated.
  void _onMetaChanged(GiftKeyMetaWithImage metaWithImage, int index) {
    unawaited(_precacheImage(metaWithImage.image));
    _controller.animateToItem(
      index + 1,
      // Farther keys scroll longer, capped so many keys stay quick.
      duration: Duration(milliseconds: min(500 * (index + 1), 2000)),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _precacheImage(File image) =>
      precacheImage(FileImage(image), context);
}
