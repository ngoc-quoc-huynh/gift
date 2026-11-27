import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/resources/sizes.dart';
import 'package:gift_keys/ui/blocs/key_metas_cubit.dart';
import 'package:gift_keys/ui/pages/key_metas/add_button.dart';
import 'package:gift_keys/ui/pages/key_metas/error.dart';
import 'package:gift_keys/ui/pages/key_metas/item/item.dart';
import 'package:gift_keys/ui/pages/key_metas/settings_button.dart';
import 'package:gift_keys/ui/widgets/loading_indicator.dart';
import 'package:material_ui/material_ui.dart';

class KeyMetasPage extends StatelessWidget {
  const KeyMetasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<KeyMetasCubit, KeyMetasState>(
        builder: (context, state) => switch (state) {
          KeyMetasLoadInProgress() => const LoadingIndicator(),
          KeyMetasOperationState(:final metas) => _Body(metas),
          KeyMetasLoadOnFailure() => const KeyMetasErrorView(),
        },
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body(this.metas);

  final List<GiftKeyMeta> metas;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  late final CarouselController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final meta in widget.metas) {
        unawaited(_precacheImage(context, meta.id));
      }
    });
    _controller = CarouselController(
      initialItem: switch (widget.metas.isEmpty) {
        true => 0,
        false => 1,
      },
    );
  }

  @override
  void didUpdateWidget(_Body oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.metas.indexWhere(
      (meta) => !oldWidget.metas.contains(meta),
    );
    if (index >= 0) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onMetaChanged(widget.metas[index], index),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CarouselView(
      controller: _controller,
      itemExtent: double.infinity,
      padding: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(),
      enableSplash: false,
      itemSnapping: true,
      children: [
        const SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.horizontalPadding,
                ),
                child: KeyMetaAddButton(),
              ),
              KeyMetasSettingsButton(),
            ],
          ),
        ),

        ...widget.metas.map((meta) => KeyMetaItem(meta: meta)),
      ],
    );
  }

  /// Shows a key that was added or updated.
  void _onMetaChanged(GiftKeyMeta meta, int index) {
    unawaited(_precacheImage(context, meta.id));
    _controller.animateToItem(
      index + 1,
      duration: Duration(milliseconds: 500 * (index + 1)),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _precacheImage(BuildContext context, int id) {
    final file = Injector.instance<ImageRepository>().loadImage(id);
    return precacheImage(FileImage(file), context);
  }
}
