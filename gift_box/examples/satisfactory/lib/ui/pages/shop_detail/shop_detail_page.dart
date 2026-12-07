import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item/shop_item_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_metas/shop_item_metas_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_purchase/shop_item_purchase_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/error/error_page.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/shop_item_confirmation_dialog.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/utils/shop_item_id_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/asset_image.dart';
import 'package:gift_box_satisfactory/ui/widgets/coupon_display.dart';
import 'package:gift_box_satisfactory/ui/widgets/max_width_box.dart';
import 'package:gift_box_satisfactory/ui/widgets/snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// ignore_for_file: prefer-single-widget-per-file

class ShopDetailPage extends StatelessWidget {
  const ShopDetailPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;

    return MultiBlocProvider(
      providers: [
        BlocProvider<ShopItemCubit>(
          create: (_) {
            final cubit = Injector.instance<ShopItemCubit>();
            unawaited(cubit.load(id));

            return cubit;
          },
        ),
        BlocProvider<ShopItemPurchaseCubit>(
          create: (_) => Injector.instance<ShopItemPurchaseCubit>(),
        ),
      ],
      child: BlocBuilder<ShopItemCubit, ShopItemState>(
        builder: (context, state) => switch (state) {
          ShopItemLoadInProgress() => Scaffold(
            appBar: AppBar(),
          ),
          ShopItemLoadOnFailure() => ErrorPage(
            url: GoRouterState.of(context).matchedLocation,
          ),
          ShopItemLoadOnSuccess(
            item: ShopItem(
              :final id,
              :final price,
            ),
          ) =>
            BlocListener<ShopItemPurchaseCubit, ShopItemPurchaseState>(
              listener: (context, state) => _onPurchaseStateChanged(
                context: context,
                state: state,
                id: id,
                price: price,
              ),
              child: Scaffold(
                appBar: AppBar(
                  title: Text(ShopItemId.byId(id).name(context.t)),
                ),
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Sizes.horizontalPadding,
                      vertical: Sizes.verticalPadding,
                    ),
                    child: MaxWidthBox(
                      child: Column(
                        spacing: 20,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: ShopItemId.byId(id).detailHeight,
                            ),
                            child: CustomAssetImage(
                              asset: ShopItemId.byId(id).image,
                              height: ShopItemId.byId(id).detailHeight,
                            ),
                          ),
                          Text(
                            ShopItemId.byId(id).description(context.t),
                            style: textTheme.bodyLarge,
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                context.t.pages.shopItem.price,
                                style: textTheme.headlineMedium,
                              ),
                              CouponDisplay.large(amount: price),
                            ],
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed:
                                  context.select(
                                        (HydratedIntCubit cubit) => cubit.state,
                                      ) <
                                      price
                                  ? null
                                  : () => _onPressed(
                                      context: context,
                                      id: id,
                                      name: ShopItemId.byId(id).name(context.t),
                                      price: price,
                                    ),
                              child: Text(context.t.pages.shopItem.checkOut),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        },
      ),
    );
  }

  Future<void> _onPressed({
    required BuildContext context,
    required String id,
    required String name,
    required int price,
  }) async {
    final hasBought = await ShopItemConfirmationDialog.show(
      context: context,
      name: name,
      price: price,
    );

    if (!context.mounted || !hasBought) {
      return;
    }

    await context.read<ShopItemPurchaseCubit>().buy(id);
  }

  void _onPurchaseStateChanged({
    required BuildContext context,
    required ShopItemPurchaseState state,
    required String id,
    required int price,
  }) {
    switch (state) {
      case ShopItemPurchaseInitial():
        break;
      case ShopItemPurchaseOnSuccess():
        final cubit = context.read<HydratedIntCubit>();
        cubit.update(cubit.state - price);
        _applyShopItemEffect(context, id);
        context
          ..read<AdaAudioBloc>().add(AdaAudioPlayUnlockEvent(id))
          ..pop();
      case ShopItemPurchaseOnFailure():
        CustomSnackBar.showInfo(context, context.t.general.error);
    }
  }

  void _applyShopItemEffect(BuildContext context, String id) {
    final shopItemId = ShopItemId.byId(id);
    switch (shopItemId) {
      case ShopItemId.darkMode:
        context.read<HydratedThemeModeCubit>().update(ThemeMode.dark);
      case ShopItemId.germanDrive:
        context.read<HydratedLanguageOptionCubit>().update(
          LanguageOption.german,
        );
      case ShopItemId.musicTape:
        context.read<MusicTapeBloc>().add(const MusicTapePlayEvent());
      case ShopItemId.reset:
        context
          ..read<HydratedThemeModeCubit>().update(ThemeMode.light)
          ..read<HydratedLanguageOptionCubit>().update(
            LanguageOption.english,
          )
          ..read<MusicTapeBloc>().add(const MusicTapeStopEvent())
          ..read<HydratedIntCubit>().update(
            10 -
                getPriceIfPurchased(
                  context,
                  ShopItemId.ada,
                ) -
                getPriceIfPurchased(
                  context,
                  ShopItemId.coffeeCup,
                ),
          );
      default:
        break;
    }
  }

  int getPriceIfPurchased(
    BuildContext context,
    ShopItemId id,
  ) => switch (context.read<ShopItemMetasCubit>().state) {
    ShopItemMetasLoadOnSuccess(:final metas) =>
      metas
              .firstWhereOrNull(
                (meta) => ShopItemId.byId(meta.id) == id && meta.isPurchased,
              )
              ?.price ??
          0,
    ShopItemMetasLoadInProgress() || ShopItemMetasLoadOnFailure() => 0,
  };
}
