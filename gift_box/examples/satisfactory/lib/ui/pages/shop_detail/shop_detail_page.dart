import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/coupon_balance/coupon_balance_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/shop_item_purchase/shop_item_purchase_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_detail/shop_item_confirmation_dialog.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/utils/shop_item_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/asset_image.dart';
import 'package:gift_box_satisfactory/ui/widgets/coupon_display.dart';
import 'package:gift_box_satisfactory/ui/widgets/max_width_box.dart';
import 'package:gift_box_satisfactory/ui/widgets/snack_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const ShopDetailPage({required final ShopItem item, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<ShopItemPurchaseCubit>(
      create: (_) => Injector.instance<ShopItemPurchaseCubit>(),
      child: _Body(item),
    );
  }
}

class const _Body(final ShopItem item) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final ShopItem(:price) = item;

    return BlocListener<ShopItemPurchaseCubit, ShopItemPurchaseState>(
      listener: (context, state) => _onPurchaseStateChanged(
        context: context,
        state: state,
        item: item,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(item.name(context.t)),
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
                      maxHeight: item.detailHeight,
                    ),
                    child: CustomAssetImage(
                      asset: item.image,
                      height: item.detailHeight,
                    ),
                  ),
                  Text(
                    item.description(context.t),
                    style: textTheme.bodyLarge,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Text(
                        context.t.pages.shopItem.price,
                        style: textTheme.headlineMedium,
                      ),
                      CouponDisplay.large(amount: price),
                    ],
                  ),
                  SizedBox(
                    width: .infinity,
                    child: FilledButton(
                      onPressed:
                          context.select(
                            (CouponBalanceCubit cubit) => switch (cubit.state) {
                              CouponBalanceLoadOnSuccess(
                                :final balance,
                              ) =>
                                balance.canAfford(price),
                              CouponBalanceLoadInProgress() => false,
                            },
                          )
                          ? () => _onPressed(
                              context: context,
                              item: item,
                              name: item.name(context.t),
                              price: price,
                            )
                          : null,
                      child: Text(context.t.pages.shopItem.checkOut),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onPressed({
    required BuildContext context,
    required ShopItem item,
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

    await context.read<ShopItemPurchaseCubit>().buy(item);
  }

  void _onPurchaseStateChanged({
    required BuildContext context,
    required ShopItemPurchaseState state,
    required ShopItem item,
  }) {
    switch (state) {
      case ShopItemPurchaseInitial() || ShopItemPurchaseInProgress():
        break;
      case ShopItemPurchaseOnSuccess():
        _applyShopItemEffect(context, item);
        context
          ..read<AdaAudioBloc>().add(AdaAudioPlayUnlockEvent(item))
          ..pop();
      case ShopItemPurchaseOnFailure():
        CustomSnackBar.showInfo(context, context.t.general.error);
    }
  }

  void _applyShopItemEffect(BuildContext context, ShopItem item) {
    switch (item) {
      case .darkMode:
        context.read<HydratedThemeModeCubit>().update(.dark);
      case .germanDrive:
        context.read<HydratedLanguageOptionCubit>().update(
          .german,
        );
      case .musicTape:
        context.read<MusicTapeBloc>().add(const MusicTapePlayEvent());
      case .reset:
        context
          ..read<HydratedThemeModeCubit>().update(.light)
          ..read<HydratedLanguageOptionCubit>().update(
            .english,
          )
          ..read<MusicTapeBloc>().add(const MusicTapeStopEvent());
      default:
        break;
    }
  }
}
